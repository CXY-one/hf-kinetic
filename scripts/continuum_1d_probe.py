"""Soft-Coulomb, Gaussian and contact interaction on a 1D Dirichlet grid.
Compare full grid CI and restricted / unrestricted products, and check RHF duality.
"""
import os
for key in ('OPENBLAS_NUM_THREADS','MKL_NUM_THREADS','OMP_NUM_THREADS'):
    os.environ[key]='1'
import sys,json
from pathlib import Path
import numpy as np
from scipy.linalg import eigh, eigh_tridiagonal
from scipy.optimize import root, minimize
from scipy.special import logsumexp
from scipy.sparse.linalg import LinearOperator,eigsh
ROOT=Path(__file__).resolve().parents[1]
def potential(x,p):
    kind,W,w,d,bias,bar=p
    if kind in ('pair','triple'):
        wells=[.5*W**2*(x+d)**2-W/2-bias/2,.5*w**2*(x-d)**2-w/2+bias/2]
        if kind=='triple':wells.append(1.5*(x-3*d)**2+.2)
        return -logsumexp(-5*np.array(wells),axis=0)/5+bar*np.exp(-(x/.48)**2)
    if kind=='gaussian':
        return -W*np.exp(-(x+d)**2/(2*.5**2))-w*np.exp(-(x-d)**2/(2*bias**2))+bar*np.exp(-(x/.48)**2)
    if kind=='molecule':
        return -W/np.sqrt((x+d)**2+bias**2)-w/np.sqrt((x-d)**2+bias**2)+bar*np.exp(-(x/.48)**2)
    raise ValueError(kind)
def solve(p,g,kind='soft',n=111,L=7.,m=None,a=.65,search=False,independent=False):
    dx=2*L/(n+1);x=np.linspace(-L,L,n+2)[1:-1]
    v=potential(x,p); diag=1/dx**2+v;off=np.full(n-1,-.5/dx**2)
    X=x[:,None]-x[None,:]
    W={'soft':lambda:g/np.sqrt(X*X+a*a),'contact':lambda:g/dx*np.eye(n),
       'gaussian':lambda:g*np.exp(-.5*X*X/a**2)}[kind]()
    if not m:m=n
    e,C=eigh_tridiagonal(diag,off,select='i',select_range=(0,m-1))
    V=C.T@(v[:,None]*C)
    T=np.diag(e)-V
    hd=e-e[0];H=np.diag(hd);I=np.eye(m)
    # Multiplication in position representation, all low excitations included.
    def J(a):
        q=C@a
        return C.T@((W@(q*q))[:,None]*C)
    def K(a):
        F=(C@a)[:,None]*C
        return F.T@(W@F)
    def en(a,b):
        return a@H@a+b@H@b+((C@a)**2)@W@((C@b)**2)
    def fun(y):
        u=y[:-1];mu=y[-1]
        f=H+J(u)
        return np.r_[f@u-mu*u,(1-u@u)/2],np.block([[f-mu*I+2*K(u),-u[:,None]],[-u[None,:],np.zeros((1,1))]])
    def normalized(y):return y/np.linalg.norm(y)
    def attempt(u):
        ans=root(fun,np.r_[u,u@(H+J(u))@u],method='hybr',jac=True,tol=1e-11)
        a=normalized(ans.x[:-1]);f=H+J(a)
        lam=eigh(f,subset_by_index=[0,0],eigvals_only=True)[0]
        return a,2*(a@f@a-lam),np.linalg.norm(f@a-(a@f@a)*a)
    a0=I[0];r,gap,res=attempt(a0)
    if gap>1e-9 or res>1e-8:
        def restricted(u):
            c=normalized(u);fc=(H+J(c))@c
            return en(c,c),4*(fc-c*(c@fc))/np.linalg.norm(u)
        rr=minimize(restricted,normalized(C.T@np.abs(C@(I[0]+.33*I[1]))),jac=True,method='BFGS',
                    options={'maxiter':300,'gtol':1e-10})
        r,gap,res=attempt(normalized(rr.x))
    assert gap<1e-8 and res<2e-8,(p,gap,res)
    F=H+J(r);lam,O=eigh(F)
    spingap=eigh(O[:,1:].T@(F-lam[0]*I-2*K(r))@O[:,1:],eigvals_only=True)[0]
    er=en(r,r); tr=2*r@T@r
    # Alternating exact one-spin updates starting from polarized and delocalized seeds.
    def first(b):
        return eigh(H+J(b),subset_by_index=[0,0])[1][:,0]
    eu,tu,ov,ru=er,tr,1.,res
    trials=[]
    for j in range(1 if search else 4):
        b=normalized([r+O[:,1],r-O[:,1],I[0]+I[1],r+.25*O[:,2]][j])
        for it in range(240):
            aa=first(b)
            nb=first(aa)
            if np.linalg.norm(nb-b*np.sign(nb@b))<2e-10:
                b=nb;break
            b=nb
        f=H+J(b);f2=H+J(aa)
        ur=max(np.linalg.norm(f@aa-aa*(aa@f@aa)),np.linalg.norm(f2@b-b*(b@f2@b)))
        val=en(aa,b)
        trials.append([val-er,abs(aa@b),ur])
        if val<eu-1e-10:
            eu=val;tu=aa@T@aa+b@T@b;ov=abs(aa@b);ru=ur
    # Full coefficient matrix incl. antisymmetric sector. Block Davidson with two
    # leading orbitals in both spin orderings, Ritz reorthogonalization.
    D=hd[:,None]+hd[None,:]
    def action(A):
        return D*A+C.T@(W*(C@A@C.T))@C
    inds=np.argsort(D.ravel())[:min(6,m*m)]
    starts=[]
    for i in inds:
        z=np.zeros((m,m));z.ravel()[i]=1;starts.append(z)
    Q=starts;AQ=[action(i) for i in Q]
    for it in range(160):
        q=np.array(Q).reshape(len(Q),-1);aq=np.array(AQ).reshape(len(AQ),-1)
        y,c=eigh(q@aq.T,subset_by_index=[0,0])
        X=(c[:,0]@q).reshape(m,m);AX=(c[:,0]@aq).reshape(m,m)
        ee=y[0]
        P=AX-ee*X
        cr=np.linalg.norm(P)
        if cr<(1e-9 if search else 2e-10):break
        if len(Q)>=26:
            Q=[X];AQ=[AX];q=X.reshape(1,-1)
        yy=(P/np.maximum(.45,D-ee)).ravel()
        for _ in range(2):yy-=q.T@(q@yy)
        A=normalized(yy).reshape(m,m)
        Q.append(A);AQ.append(action(A))
    assert cr<2e-8 and ee<eu+1e-9 and abs(np.linalg.norm(X)-1)<1e-9
    assert np.linalg.norm(X-X.T)<1e-6,(p,cr)
    te=2*np.sum(X*(T@X))
    assert abs(ee+2*e[0]-te-2*np.sum(X*(V@X))-np.sum(W*(C@X@C.T)**2))<1e-7
    row=dict(p=p,kind=kind,g=g,softness=a,points=n,orbitals=m,box_L=L,dx=dx,
        E_CI=ee+2*e[0],E_RHF=er+2*e[0],E_UHF_best=eu+2*e[0],
        T_CI=te,T_RHF=tr,T_UHF_best=tu,Tc_RHF=te-tr,Tc_UHF_best=te-tu,
        RHF_dual_gap_fp=gap,RHF_residual=res,spin_quadratic_min=spingap,
        UHF_overlap=ov,UHF_residual=ru,CI_residual=cr,CI_iterations=it+1,
        N_left_CI=2*np.sum(((C@X)[x<0,:])**2),N_left_RHF=2*np.sum((C@r)[x<0]**2))
    if not search:row['starts_energy_offset_overlap_residual']=trials
    if independent:
        assert m==n
        import scipy.sparse as sp
        h=sp.diags((off,diag,off),(-1,0,1),format='csr');Id=sp.eye(n)
        A=sp.kron(h,Id)+sp.kron(Id,h)+sp.diags(W.ravel())
        ee2,vv=eigsh(A,which='SA',tol=2e-11,k=1,v0=np.ones(n*n))
        Z=vv[:,0].reshape(n,n)
        t2=2*np.sum(Z*((h-sp.diags(v))@Z))
        row['independent_dE']=ee2[0]-row['E_CI'];row['independent_dT']=t2-te
        assert abs(t2-te)<1e-7 and abs(row['independent_dE'])<1e-8
    return row

def save(rows,name):
    (ROOT/'results'/name).write_text(json.dumps(dict(status='floating point only; CI includes full Dirichlet mesh iff points=orbitals',runs=rows),
                indent=2,allow_nan=False,default=lambda x:x.item())+'\n',encoding='utf8')

def searchset():
    rows=[]
    for kernel in ['soft','gaussian','contact']:
        for d in [.8,1.,1.2,1.4,1.6,1.8]:
            for g in [.1,.25,.5,1.,1.5]:
                for bias in [.15,.3,.55,.8,1.1,1.5,1.9]:
                    rows.append(solve(('pair',4.,1.,d,bias,0.),g,kernel,n=119,m=28,search=True))
        unbroken=[r for r in rows if r['kind']==kernel and r['spin_quadratic_min']>0 and r['UHF_overlap']>.9999999]
        print(kernel, min(unbroken,key=lambda r:r['Tc_RHF']),flush=True)
        save(rows,'continuum_1d_scan.json')

def full():
    rows=[]
    for p,g,k in [(('pair',4.,1.,1.2,.8,0.),1.,'soft'),
        (('pair',4.,1.,1.2,1.1,0.),1.5,'gaussian'),
        (('pair',4.,1.,1.6,.15,0.),.25,'contact'),
        (('pair',4.,1.,1.3,.55,1.0),.65,'soft'),
        (('triple',4.,1.,1.2,.8,.0),1.,'soft'),
        (('gaussian',8.,5.,2.,1.2,.0),2.,'soft'),
        (('molecule',1.,1.,3.,.7,0.),1.,'soft'),
        (('molecule',1.8,1.,1.8,.65,0.),1.,'soft')]:
        mesh=[(111,7.),(223,7.),(335,7.),(431,9.),(575,9.)]
        if p[0]=='molecule':mesh=[(191,12.),(383,12.),(479,15.)]
        for n,L in mesh:
            row=solve(p,g,k,n,L,independent=n in (111,191))
            rows.append(row)
            print(p,g,k,n,row['Tc_RHF'],row['Tc_UHF_best'],row['spin_quadratic_min'],row['CI_iterations'],flush=True)
            save(rows,'continuum_1d_probe.json')
if __name__=='__main__':
    if 'scan' in sys.argv:searchset()
    else:full()
