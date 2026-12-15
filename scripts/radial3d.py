"""Three-dimensional L=0 singlet total CI for a radial well + shell.
All Coulomb multipoles through 2*lmax. Real radial orbitals use dr weights.
"""
import os
for key in ['OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','MKL_NUM_THREADS']:os.environ[key]='1'
import numpy as np, math, json
from pathlib import Path
from scipy.linalg import eigh,eigh_tridiagonal
from scipy.optimize import minimize,root
from scipy.special import roots_legendre,eval_legendre
ROOT=Path(__file__).resolve().parents[1]
def solve(R=8.,delta=.0097,g=.015,n=383,L=18.,m=32,lmax=5,cw=1.,order=2):
    h=L/(n+1);r=h*np.arange(1,n+1)
    f=lambda y:4*np.exp(-2*abs(y))/(1+np.exp(-2*abs(y)))**2
    V=-(cw+1)*(cw+2)/(2*cw**2)*(1+delta)*f(r/cw)-f(r-R)-f(r+R)
    C=[];eps=[];T=[]
    for l in range(lmax+1):
        if order==2:
            a=1/h**2+V+.5*l*(l+1)/r**2;off=np.full(n-1,-.5/h**2)
            e,y=eigh_tridiagonal(a,off,select='i',select_range=(0,m-1))
        else:
            # Parity extension u(-r)=(-1)^(l+1)u(r) at zero.
            # Outer boundary is Dirichlet with odd extension.
            from scipy.linalg import eig_banded
            q=np.zeros((3,n));q[0]=1.25/h**2+V+.5*l*(l+1)/r**2
            q[1,:-1]=-2/(3*h**2);q[2,:-2]=1/(24*h**2)
            q[0,0]+=(-1)**(l+1)/(24*h**2);q[0,-1]-=1/(24*h**2)
            e,y=eig_banded(q,lower=True,select='i',select_range=(0,m-1))
        if l==0:shift=e[0]
        T.append(np.diag(e)-y.T@(V[:,None]*y))
        C.append(y);eps.append(e-shift)
    C=np.array(C);eps=np.array(eps);T=np.array(T)
    H=np.diag(eps[0]);I=np.eye(m);U=C[0]
    W0=g/np.maximum.outer(r,r); ratio=np.minimum.outer(r,r)/np.maximum.outer(r,r)
    def J(a):return U.T@((W0@a**2)[:,None]*U)
    def K(a):return (a[:,None]*U).T@W0@(a[:,None]*U)
    def en(a,b):return a@H@a+b@H@b+((U@a)**2)@W0@((U@b)**2)
    def rhf(a):
        v=H+J(U@a)
        return 2*a@H@a+(U@a)**2@W0@(U@a)**2,4*v@a
    def gradR(y):
        u=y/np.linalg.norm(y);E,b=rhf(u);return E,(b-u*(b@u))/np.linalg.norm(y)
    def fun(y):
        u=y[:-1];mu=y[-1];a=U@u
        f=H+J(a)
        return np.r_[f@u-mu*u,(1-u@u)/2],np.block([[f-mu*I+2*K(a),-u[:,None]],[-u[None,:],np.zeros((1,1))]])
    def solution(y):
        z=y/np.linalg.norm(y)
        out=root(fun,np.r_[z,z@(H+J(U@z))@z],jac=True,tol=1e-11)
        return out.x[:-1]/np.linalg.norm(out.x[:-1])
    b=minimize(gradR,I[0],jac=True,method='BFGS',tol=1e-10)
    a=solution(b.x)
    f=U@a
    F=H+J(f);muf=a@F@a;evals,vec=eigh(F)
    rerr=np.linalg.norm(F@a-a*muf);dual=2*(muf-evals[0]);tr=2*a@T[0]@a
    er=en(a,a)
    assert dual<1e-9 and rerr<1e-8
    # full angular spin stability, diagonal in l and independent of m_l.
    fp=W0@f**2
    spin=[];other=[];bound=[];exchange=[]
    for l in range(lmax+1):
        E=C[l].T@(fp[:,None]*C[l])+np.diag(eps[l])-muf*I
        q=vec[:,1:] if l==0 else I
        Z=C[l]*f[:,None]
        X=Z.T@(W0*ratio**l)@Z/(2*l+1)
        exchange.append(eigh(q.T@X@q,eigvals_only=True)[-1])
        spin.append(eigh(q.T@(E-2*X)@q,eigvals_only=True)[0])
        bound.append(eigh(q.T@E@q,eigvals_only=True)[0])
        if l>0:other.append(min(eps[l]))
    # UHF alternate updates in the radial channel; the separate global test
    # below also bounds nonradial products, not only infinitesimal rotations.
    eu=er;tu=tr;over=1.
    for t in [-2.,-.5,.5,2.]:
        b=a+t*vec[:,1];b/=np.linalg.norm(b)
        for j in range(180):
            c=eigh(H+J(U@b),subset_by_index=[0,0])[1][:,0]
            nb=eigh(H+J(U@c),subset_by_index=[0,0])[1][:,0]
            change=1-abs(nb@b);b=nb
            if j>3 and change<1e-15:break
        v=en(b,c)
        if v<eu-1e-11:
            eu=v;tu=b@T[0]@b+c@T[0]@c; over=abs(b@c)
    # Angular Coulomb action: Legendre basis with normalized measure du/2.
    theta,w=roots_legendre(2*lmax+1)
    A=np.array([math.sqrt(2*l+1)*eval_legendre(l,theta) for l in range(lmax+1)])
    B=np.array([eval_legendre(l,theta) for l in range(2*lmax+1)])
    gaunt=np.einsum('ia,ja,ka,a->ijk',A,A,B,w*.5)
    W=np.empty((lmax+1,lmax+1,n,n))
    for i in range(lmax+1):
        for j in range(i+1):
            z=np.zeros_like(W0)
            for k in range(abs(i-j),i+j+1,2):
                z+=gaunt[i,j,k]*ratio**k
            W[i,j]=W[j,i]=W0*z
    assert np.max(abs(W[0,0]-W0))<1e-11
    for l in range(lmax+1):assert np.max(abs(W[0,l]-W0*ratio**l/np.sqrt(2*l+1)))<1e-10
    D=eps[:,:,None]+eps[:,None,:]
    def action(B):
        p=(C@B)@C.transpose(0,2,1)
        v=np.einsum('ijuv,juv->iuv',W,p)
        X=D*B+(C.transpose(0,2,1)@v)@C
        return (X+X.transpose(0,2,1))/2
    Q=[]
    for v in (np.outer(a,a),np.outer(vec[:,1],vec[:,1]),
              (np.outer(a,vec[:,1])+np.outer(vec[:,1],a))/np.sqrt(2)):
        z=np.zeros_like(D);z[0]=v; Q.append(z)
    HQ=list(map(action,Q))
    assert abs((Q[0]*HQ[0]).sum()-er)<1e-10
    for j in range(180):
        q=np.array(Q).reshape(len(Q),-1);aq=np.array(HQ).reshape(len(HQ),-1)
        e,z=eigh(q@aq.T,subset_by_index=[0,0])
        y=(z[:,0]@q).reshape(D.shape);Hy=(z[:,0]@aq).reshape(D.shape)
        ee=e[0];p=Hy-ee*y
        res=np.linalg.norm(p)
        if res<2e-11:break
        if len(Q)>22:Q=[y];HQ=[Hy];q=y.reshape(1,-1)
        t=(p/np.maximum(.01,D-ee)).ravel()
        for _ in range(2): t-=q.T@(q@t)
        v=(t/np.linalg.norm(t)).reshape(D.shape)
        Q.append(v);HQ.append(action(v))
    te=2*np.sum((T@y)*y)
    assert res<1e-8 and ee<=eu+1e-9 and abs(np.linalg.norm(y)-1)<1e-9
    # q=orthogonal complement of the occupied; subtract exchange on the
    # single-excitation sector. The remaining total L>0 sector is treated
    # using the noninteracting energy and a norm bound (see NUMERICS.md).
    Project=I-np.outer(a,a);Xq=Project@K(f)@Project
    def complement(A):
        p=(C@A)@C.transpose(0,2,1)
        v=np.einsum('ijuv,juv->iuv',W,p)
        B=(D-er)*A+(C.transpose(0,2,1)@v)@C
        B[0]-=np.outer(Xq@(A[0]@a),a)+np.outer(a,Xq@(A[0].T@a))
        B[0]-=(a@B[0]@a)*np.outer(a,a)
        return B
    def solve_complement(sign):
        def shape(v):
            B=(v+sign*v.transpose(0,2,1))/2
            B[0]-=(a@B[0]@a)*np.outer(a,a)
            return B
        seed=np.zeros_like(D)
        seed[0]=np.outer(a,vec[:,1])
        seed=shape(seed);seed/=np.linalg.norm(seed)
        starts=[seed]
        if sign==1:
            sec=np.zeros_like(D);sec[0]=np.outer(vec[:,1],vec[:,1]);starts.append(sec)
        actions=[shape(complement(v)) for v in starts]
        for _ in range(96):
            q=np.array(starts).reshape(len(starts),-1)
            hq=np.array(actions).reshape(len(starts),-1)
            ev,cv=eigh(q@hq.T,subset_by_index=[0,0])
            vv=(cv[:,0]@q).reshape(D.shape)
            aa=(cv[:,0]@hq).reshape(D.shape)
            res=aa-ev[0]*vv
            norm=np.linalg.norm(res)
            if norm<3e-10:return ev[0],norm
            if len(starts)>22:
                starts=[vv];actions=[aa];q=vv.reshape(1,-1)
            zz=shape(res/np.maximum(.01,D-er-ev[0])).ravel()
            for _ in range(2):zz-=q.T@(q@zz)
            zz=shape(zz.reshape(D.shape))
            zz/=np.linalg.norm(zz)
            starts.append(zz);actions.append(shape(complement(zz)))
        raise RuntimeError(('angular complement',norm))
    comp=[solve_complement(s) for s in [-1,1]]

    l1gap=min(other) if other else None
    # Matrix test for every complex spinor determinant: write H=(h1+h2)+W.
    # h on f-perp, one-body coupling to f, exact singles block and the cost of doubles.
    v=vec[:,1:]
    G=v.T@H@v
    hg=eigh(G,eigvals_only=True)[0]
    if other:hg=min(hg,l1gap)
    rot=np.linalg.norm(v.T@H@a)
    # double sector >= 2 hg-er; without a W cross bound this is only a diagnostic.
    return dict(R=R,delta=delta,g=g,cw=cw,n=n,L=L,h=h,m=m,lmax=lmax,order=order,
        E0=shift,orbital_gap=eps[0,1],E_CI=ee+2*shift,E_RHF=er+2*shift,E_UHF_s_best=eu+2*shift,
        T_CI=te,T_RHF=tr,T_UHF_s_best=tu,Tc_RHF=te-tr,Tc_UHF_s_best=te-tu,
        Tc_RHF_physical=(te-tr)/g**2,Tc_UHF_s_physical=(te-tu)/g**2,CI_residual=res,
        UHF_s_overlap=over,RHF_dual_gap_fp=max(dual,-2*min(bound)),RHF_residual=rerr,SCF_spin_min_by_l=spin,
        SCF_gap_by_l=bound,partial_norms=[float((Y*Y).sum()) for Y in y],
        GHF_L0_exchange_subtracted=comp,GHF_other_L_lower=None if l1gap is None else l1gap-er-max(exchange),exchange_spectral_norms=exchange,onebody_angular_min=l1gap,angular_excitation_lower_minus_CI=None if l1gap is None else l1gap-ee,
        h_double_shift_lb=2*hg-er,h_occupied_virtual=rot,trial_angular_HF_exclusion=None if l1gap is None else l1gap-er)

def main():
    rows=[]
    for R,d,g in [(8.,.0097,.015),(7.,.0252,.04)]:
        for n,L,m,l,order in [(191,18.,16,0,2),(191,18.,16,2,2),(383,18.,32,4,2),
               (383,18.,32,4,4),(511,18.,48,6,4),(575,20.25,56,8,4)]:
            a=solve(R,d,g,n,L,m,l,order=order);rows.append(a)
            print(R,n,l,order,a['Tc_RHF'],a['Tc_UHF_s_best'],min(a['SCF_spin_min_by_l']),a['angular_excitation_lower_minus_CI'],flush=True)
            (ROOT/'results/radial3d.json').write_text(json.dumps(dict(status='floating-point coupled partial waves',rows=rows),indent=2,allow_nan=False)+'\n',encoding='utf8')
if __name__=='__main__':main()
