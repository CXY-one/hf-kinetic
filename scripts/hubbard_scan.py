"""Validated conventions. Diagonalization, constrained products and four-site probes."""
from pathlib import Path
import json
import numpy as np
from scipy.optimize import brentq, minimize
from scipy.linalg import eigh

OUT=Path(__file__).resolve().parents[1]/'results'

def dimer(t,u,d):
    r=brentq(lambda r:t*(1-r*r)+r*(u*(1-r*r)/(1+r*r)-d),0,1,xtol=8e-16)
    p=1/(1+r*r)
    one=-4*t*r*p-d*(2*p-1)
    er=one+u*(p*p+(1-p)**2)
    hr=-4*t*r*p
    H=np.diag([u-d,0.,u+d]);H[1,::2]=H[::2,1]=-2**.5*t
    w,Q=np.linalg.eigh(H)
    a,b,c=Q[:,0]
    he=-2*np.sqrt(2)*t*b*(a+c)
    n=2*a*a+b*b
    assert abs(w[0]-(he-d*(n-1)+u*(a*a+c*c))) < 1e-10
    assert w[0]<=er+1e-11 and abs(np.linalg.norm(Q[:,0])-1)<1e-12
    # Exact global UHF reduction in spin angles (see DISCRETE.md).
    # With A=cos(theta_up+theta_down), B=cos(theta_up-theta_down),
    # E=-2t sqrt(1-A^2) B-dAB+U/2*(A^2+B^2), |A|<=B<=1.
    # over fixed direction the unconstrained B minimizer is (2t sqrt(1-A^2)+dA)/U.
    # Alternatively the broken interior satisfies a unique quadratic-form eigenvector.
    cand=[(er,hr,0.)]
    if u>0:
        # U A = B [d - 2t A/sqrt(1-A^2)], U B = d A + 2t sqrt(1-A^2).
        # Set h (larger eigenvalue) for the matrix (d,2t)^T(d,2t)-diag(U^2,0).
        l,D=np.linalg.eigh(np.array([[d*d-u*u,2*t*d],[2*t*d,4*t*t]]))
        A,sine=abs(D[0,1]),abs(D[1,1])
        B=(d*A+2*t*sine)/u
        if A<=B<=1.0:
            cand.append((u*(A*A+B*B)/2-(2*t*sine+d*A)*B,-2*t*sine*B,1.))
    eu,hu,broken=min(cand)
    assert w[0]<=eu+1e-10 and eu<=er+1e-11
    return dict(t=float(t),U=float(u),bias=float(d),E_exact=float(w[0]),E_RHF=er,E_UHF=eu,
        T_exact=he,T_RHF=hr,T_UHF=hu,Tc_RHF=he-hr,Tc_UHF=he-hu,N_A_exact=n,N_A_RHF=2*p,
        C=er-w[0],rho=r,broken=bool(broken),KS_gap=he+2*t*np.sqrt(max(0,n*(2-n))),
        spin_margin=t*(r+1/r)-4*u*p*(1-p),global_margin=t*(r+1/r)-2*u*r*p)

def chain(t,u,V):
    # Four-site, two-electron open chain, no orbital truncation.
    n=len(V);T=np.diag([-t]*(n-1),1);T=T+T.T
    h=T+np.diag(V);I=np.eye(n)
    W=np.diag(np.full(n,u))
    H=np.kron(h,I)+np.kron(I,h)+np.diag(W.ravel())
    E,Z=eigh(H); x=Z[:,0].reshape(n,n)
    Te=2*np.sum(x*(T@x))
    def func(c,restr):
        a,b=(c,c) if restr else np.split(c,2)
        i,j=np.linalg.norm(a),np.linalg.norm(b)
        a,b=a/i,b/j
        fa=h@a+a*(W@(b*b));fb=h@b+b*(W@(a*a))
        z=a@h@a+b@fb
        ga=2*(fa-a*(a@fa))/i;gb=2*(fb-b*(b@fb))/j
        return z,(ga+gb if restr else np.r_[ga,gb])
    def opt(z,res):
        o=minimize(func,z,args=(res,),method='BFGS',jac=True,tol=1e-10)
        a,b=(o.x,o.x) if res else np.split(o.x,2)
        a,b=a/np.linalg.norm(a),b/np.linalg.norm(b)
        return float(o.fun),float(a@T@a+b@T@b),float(np.linalg.norm(o.jac)),a
    R=opt(np.ones(n),True)
    U=min([opt(np.r_[R[3],R[3]],False)]+[opt(np.r_[I[i],I[j]],False) for i in range(n) for j in range(i)],key=lambda z:z[0])
    f=h+np.diag(W@(R[3]**2))
    rhf_error=2*(R[3]@f@R[3]-eigh(f,eigvals_only=True)[0])
    assert E[0]<=U[0]+1e-9 and U[0]<=R[0]+1e-9 and rhf_error<1e-8
    return dict(t=t,U=u,v=V,E_exact=E[0],E_RHF=R[0],E_UHF_best=U[0],T_exact=Te,T_RHF=R[1],T_UHF_best=U[1],
        Tc_RHF=Te-R[1],Tc_UHF_best=Te-U[1],RHF_suboptimality_bound_fp=rhf_error,UHF_gradient=U[2])
def main():
    rows=[dimer(1.,float(u),float(d)) for u in np.linspace(.1,12,120) for d in np.linspace(0,18,181)]
    assert min(r['KS_gap'] for r in rows)>-1e-10
    assert all(r['Tc_RHF']>0 for r in rows if not r['bias'])
    assert all(not r['broken'] for r in rows if r['global_margin']>1e-10)
    assert all(r['broken']==(r['spin_margin']<0) for r in rows if abs(r['spin_margin'])>1e-7)
    # Independent check: eliminate beta spin by a 2 x 2 eigenvalue, then minimize alpha.
    from scipy.optimize import minimize_scalar
    for r in rows[::103]:
        d,u,t=r['bias'],r['U'],r['t']
        def partial(x):
            return -2*t*np.sqrt(x*(1-x))-d*(x-.5)+u/2-np.hypot(t,(u*(2*x-1)-d)/2)
        test=min(minimize_scalar(partial,bounds=(i/12,(i+1)/12),method='bounded',options={'xatol':1e-14}).fun for i in range(12))
        assert abs(test-r['E_UHF'])<1e-9,(r,test)
    neg=lambda field:[r for r in rows if r[field]<-1e-9]
    samples=[dimer(1.,5887/2040,2849/680),dimer(1.,91/120,9/8)]
    assert abs(samples[0]['Tc_RHF']+66032/990089)<1e-12 and abs(samples[1]['N_A_exact']-samples[1]['N_A_RHF']+101/5941)<1e-12
    chain_rows=[chain(1.,u,V) for u in [1.,2.,3.,4.,6.,8.] for b in [1.,2.,3.,4.,5.,6.,8.,10.] for V in [[-b,0.,0.,0.],[-b,0.,3.,4.],[0.,-b,1.,2.]]]
    data=dict(convention='Exact minus HF. Hopping only. d = vB-vA at t=1.',grid='U=0.1:0.1:12, d=0:0.1:18',count=len(rows),
        tolerance=1e-9,negative_RHF=len(neg('Tc_RHF')),negative_UHF=len(neg('Tc_UHF')),broken=sum(r['broken'] for r in rows),
        negative_and_unbroken=sum(not r['broken'] for r in neg('Tc_RHF')),min_RHF=min(rows,key=lambda r:r['Tc_RHF']),
        min_UHF=min(rows,key=lambda r:r['Tc_UHF']),min_KS_gap=min(r['KS_gap'] for r in rows),certified_examples_fp=samples,
        two_nuclear_limit=[dimer(float(t),.625,1.) for t in [.001,.01,.05,.125,3/16,.25,635/2436,5/12,.5,.7,1.,2.,5.]],
        four_site=dict(count=len(chain_rows),negative_RHF=sum(x['Tc_RHF']<-1e-9 for x in chain_rows),
          negative_UHF_multistart=sum(x['Tc_UHF_best']<-1e-9 for x in chain_rows),rows=chain_rows))
    (OUT/'hubbard_scan.json').write_text(json.dumps(data,indent=2,default=lambda k:k.item(),allow_nan=False)+'\n',encoding='utf8')
    print('two sites, all/RHF-/UHF-/unbroken negative:',len(rows),data['negative_RHF'],data['negative_UHF'],data['negative_and_unbroken'])
    print('four sites:',len(chain_rows),data['four_site']['negative_RHF'],data['four_site']['negative_UHF_multistart'])
if __name__=='__main__': main()
