"""3D two-electron FCI using PySCF AO integrals and a pair-space Davidson solver.
No orbital freezing. Every reported kinetic difference is exact (within basis) minus HF.
"""
import os, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
(ROOT/'work').mkdir(exist_ok=True)
sys.path.insert(0,str(ROOT/'work/py'))
for var in ['OMP_NUM_THREADS','OPENBLAS_NUM_THREADS','MKL_NUM_THREADS','BLIS_NUM_THREADS']:
    os.environ[var]=os.getenv('HF_THREADS','1')
os.environ['TMPDIR']=os.environ['TEMP']=os.environ['TMP']=str(ROOT/'work')
import json, math
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import minimize
import pyscf
from pyscf import gto, scf, lib
from pyscf.lib.exceptions import LinearDependencyError
UHF_TOL=5e-11
tstar=635/2436
def radius(M,c=None):
    return math.log(M)+math.log(math.log(M))+(math.log(2/math.e/tstar) if c is None else c)

def atom_basis(scheme):
    if not scheme.startswith('et'):return scheme
    # Even-tempered primitives in the scaled coordinates, identical on both nuclei.
    grid={'et0':[(9,.05,100),(2,.16,1.2)],'et1':[(14,.03125,500),(4,.073,3.5),(1,.5,.5)],
          'et2':[(19,.020,3000),(6,.048,7.5),(3,.12,2.5),(1,.5,.5)],
          'et3':[(24,.015,18000),(8,.032,14.),(4,.08,3.4),(2,.22,1.3)],
          'et4':[(27,.012,90000),(9,.025,22.),(5,.06,7.),(3,.14,2.5),(1,.6,.6)],
          's20':[(20,.018,10000)],'s27':[(27,.012,90000)]}
    return [[l,[float(a),1.0]] for l,(n,L,R) in enumerate(grid[scheme]) for a in np.geomspace(L,R,n)]

def low_davidson(apply,diag,starts,*,sector,seeds,lower,tol=2e-10,steps=150):
    """Return one Ritz pair with diagnostics. Convergence does not imply minimality."""
    assert len(starts)==len(seeds)
    count=0
    def op(vec):
        nonlocal count
        count+=len(vec)
        return [apply(x) for x in vec]
    def pc(x,e,*_):
        return x/np.maximum(np.abs(diag-e),.05)
    for lin,tau in [(1e-25,tol),(1e-30,tol*6),(1e-35,tol*30)]:
        try:
            conv,energies,vec=lib.davidson1(op,starts,pc,tol=1e-13,tol_residual=tau,
                max_cycle=steps,max_space=32,lindep=lin,verbose=0)
            break
        except LinearDependencyError:
            if lin==1e-35:raise
    a=vec[0]/np.linalg.norm(vec[0])
    ha=apply(a)
    E=a@ha
    res=float(np.linalg.norm(ha-E*a))
    info=dict(conv=bool(np.asarray(conv).reshape(-1)[0]),sector=sector,starts=seeds,
              lower_bound_fp=float(lower),ritz=float(E),residual=res,matvecs=count,
              requested_residual=float(tau),lindep=lin)
    assert E>=lower-1e-7,(sector,E,lower)
    return E,a,res,count,info

def solve(label,atoms,charges,scale,basis,ghf=True,debug=False,startnum=5,keep=None):
    mol=gto.M(atom=atoms,unit='Bohr',spin=0,charge=sum(gto.charge(z) for z,_ in atoms)-2,
              basis=atom_basis(basis),cart=False,verbose=0,max_memory=5500)
    S=mol.intor_symmetric('int1e_ovlp')
    k=mol.intor_symmetric('int1e_kin')
    nuc=[]
    for _,xyz in atoms:
        with mol.with_rinv_origin(xyz):
            nuc.append(-mol.intor_symmetric('int1e_rinv'))
    h=k+sum(z/scale*v for z,v in zip(charges,nuc))
    sig=eigh(S,eigvals_only=True)
    if sig[0]<1e-10:raise RuntimeError(('ill-conditioned overlap',sig[0]))
    # One-body eigenbasis, shift away the large common binding energy and
    # measure residuals in units of 1/scale.
    eo,C=eigh(h,S)
    n=C.shape[1]
    offset=eo[0]
    hs=(eo-offset)*scale
    T=C.T@k@C; I=np.eye(n)
    eri=mol.intor('int2e_sph',aosym='s8')
    def jk(D,j=True,k=False,hermi=1):
        ao=C@D@C.T
        J,K=scf.hf.dot_eri_dm(eri,ao,hermi=hermi,with_j=j,with_k=k)
        return (C.T@J@C if j else None,C.T@K@C if k else None)
    def J(orb):return jk(np.outer(orb,orb))[0]
    def K(D):return jk(D,False,True,1)[1]
    def normalize(a):
        z=a/np.linalg.norm(a)
        return -z if z[0]<0 else z
    # Solve RHF through the ground eigenvector condition and its Newton derivative.
    f=I[0].copy()
    for it in range(40):
        V,X=jk(np.outer(f,f),True,True)
        F=np.diag(hs)+V
        mu=f@F@f
        res=F@f-mu*f
        if np.linalg.norm(res)<3e-11:break
        H=F-mu*I+2*X
        H=H+np.outer(f,f)
        B=np.block([[H,f[:,None]],[f[None,:],np.zeros((1,1))]])
        y=np.linalg.solve(B,np.r_[-res,0.])[:n]
        if np.linalg.norm(y)>1:y/=np.linalg.norm(y)
        fn=normalize(f+y)
        if fn@(np.diag(hs)+V)@fn>mu+1e-8 and it<5:
            fn=normalize(f+.6*y)
        f=fn
    V,X=jk(np.outer(f,f),True,True)
    F=np.diag(hs)+V
    lam,U=eigh(F)
    er=2*(f@(hs*f))+f@V@f
    residual=np.linalg.norm(F@f-(f@F@f)*f)
    dual_gap=2*(f@F@f-lam[0])
    if residual>5e-7 or dual_gap>1e-8:raise ArithmeticError((label,basis,'RHF',residual,dual_gap))
    v=U[:,1:]
    spin=eigh(v.T@(F-(f@F@f)*I-2*X)@v,eigvals_only=True)[0]
    tr=2*f@T@f
    # UHF: unpolarized seed + different initial spin localizations + tangent rotations.
    def prod(x):
        a,b=x[:n],x[n:]
        i,j=np.linalg.norm(a),np.linalg.norm(b)
        a,b=a/i,b/j
        P,Q=J(a),J(b)
        g,h=hs*a+Q@a,hs*b+P@b
        E=a@g+b@(hs*b)
        return E,np.r_[2*(g-(a@g)*a)/i,2*(h-(b@h)*b)/j]
    eu,tu,ov=er,tr,1.
    selected=0
    candidates=[]
    rng=np.random.default_rng(290518)
    for i in range(startnum):
        if i==0:a,b=f,f
        else:
            if i<=3:
                m=[0.,.3,.9,1.6][i];a,b=f+m*v[:,0],f-m*v[:,0]
            else:
                r=min(5,n)
                a=normalize(f+I[:r].T@rng.normal(size=r));b=normalize(f+I[:r].T@rng.normal(size=r))
            # Alternate global one-spin solves, then accelerate any slow convergence.
            a,b=normalize(a),normalize(b)
            for itU in range(50):
                an=eigh(np.diag(hs)+J(b),subset_by_index=[0,0])[1][:,0]
                bn=eigh(np.diag(hs)+J(an),subset_by_index=[0,0])[1][:,0]
                ch=max(np.linalg.norm(a-normalize(an)),np.linalg.norm(b-normalize(bn)))
                a,b=normalize(an),normalize(bn)
                if ch<2e-10:break
            if ch>1e-8:
                ans=minimize(prod,np.r_[a,b],method='BFGS',jac=True,options={'gtol':1e-9,'maxiter':80})
                a,b=normalize(ans.x[:n]),normalize(ans.x[n:])
        value,gr=prod(np.r_[a,b])
        orbs_overlap=abs(a@b)
        kin=a@T@a+b@T@b
        candidates.append([float(value-er),float((kin-tr)*scale**2),float(orbs_overlap),float(np.linalg.norm(gr))])
        if value<eu-UHF_TOL:
            selected=i
            eu,tu,ov=value,kin,orbs_overlap
    # Singlet FCI in symmetric ordered-pair coordinates.
    D=hs[:,None]+hs[None,:]
    def action(CI):
        return D*CI+K(CI)
    def symop(y):
        A=y.reshape(n,n);A=(A+A.T)*.5
        b=action(A)
        return (.5*(b+b.T)).ravel()
    fs=np.outer(f,f)
    vs=np.outer(v[:,0],v[:,0])
    starts=[fs.ravel(),vs.ravel(),((np.outer(f,v[:,0])+np.outer(v[:,0],f))/np.sqrt(2)).ravel()]
    ee,y,err,nit,si=low_davidson(symop,D.ravel(),starts,sector="symmetric",
        seeds=["f*f","v*v","(f*v+v*f)/sqrt(2)"],lower=2*hs[0])
    diagnostics={"singlet":si}
    Y=y.reshape(n,n)
    Y=.5*(Y+Y.T);Y/=np.linalg.norm(Y)
    if f@Y@f<0:Y=-Y
    te=2*np.sum((T@Y)*Y)
    diff=2*np.sum((T@(Y-fs))*(Y+fs))*scale**2
    # Trace-RDM and action consistency including single-determinant expectation.
    assert abs(np.sum(fs*action(fs))-er)<1e-8
    assert abs(2*np.trace((Y@Y.T)@T)-te)<1e-8
    assert abs(2*np.sum(Y*Y)-2)<1e-9
    assert ee<=eu+2e-7 and eu<=er+1e-8 and err<2e-7,(label,ee,eu,er,err)
    # Triplet sector; the rigorous noninteracting lower bound hs[1] already
    # excludes it in many geometries. Solve the antisymmetric problem otherwise.
    trip_lb=hs[1]
    rt=None; et=None
    def anti(vv):
        m=vv.reshape(n,n);m=.5*(m-m.T)
        q=D*m+jk(m,False,True,2)[1]
        return (.5*(q-q.T)).ravel()
    if trip_lb<=ee+1e-6 or debug:
        ab=(np.outer(I[0],I[1])-np.outer(I[1],I[0]))/np.sqrt(2)
        et,_,rt,_,diagnostics["triplet"]=low_davidson(anti,D.ravel(),[ab.ravel()],
            sector="antisymmetric",seeds=["(e0*e1-e1*e0)/sqrt(2)"],lower=trip_lb)
        assert rt<2e-7 and et>ee-2e-7,(label,et,ee,rt)
    stabil=None
    if ghf:
        # Complement of f^2: subtract the PSD exchange matrix on all single
        # excitations, as justified by the Pluecker identity (NUMERICS.md).
        Q=I-np.outer(f,f); Xq=Q@X@Q
        def testop(z):
            a=z.reshape(n,n)
            parallel=np.sum(a*fs)
            a=a-fs*parallel
            b=D*a+jk(a,False,True,0)[1]-er*a
            b-=np.outer(Xq@(a@f),f)+np.outer(f,Xq@(a.T@f))
            return (b-fs*np.sum(b*fs)+(10+abs(er)+hs[1])*fs*parallel).ravel()
        start=[np.outer(f,v[:,0]).ravel(),np.outer(v[:,0],f).ravel(),vs.ravel()]
        # The two swap symmetries are invariant. Separate them to avoid
        # roundoff-driven collapse of nearly dependent trial subspaces.
        # The two exchange corrections have orthogonal single-excitation supports.
        shift=er+max(0.,float(eigh(Xq,eigvals_only=True)[-1]))
        va,_c,ra,_,diagnostics["complement_triplet"]=low_davidson(
            testop,(D-er).ravel(),[(start[0]-start[1])/np.sqrt(2)],tol=3e-8,
            sector="antisymmetric",seeds=["(f*v-v*f)/sqrt(2)"],lower=trip_lb-shift)
        vb,_c,rb,_,diagnostics["complement_singlet"]=low_davidson(
            testop,(D-er).ravel(),[(start[0]+start[1])/np.sqrt(2),vs.ravel()],tol=3e-8,
            sector="symmetric",seeds=["(f*v+v*f)/sqrt(2)","v*v"],lower=2*hs[0]-shift)
        val,eerr=min(va,vb),max(ra,rb)
        if eerr>5e-6:raise ArithmeticError(('complement residual',eerr))
        stabil={'estimated_bottom':val,'residual':eerr,'singlet':vb,'triplet':va}
    # Low symmetric one-body splitting and kinetic matrix from actual integrals.
    tau=beta=R=None
    if len(atoms)==2 and charges[0]-charges[1] in (0,1):
        eo2,U0=eigh(k+nuc[0]+nuc[1],S,subset_by_index=[0,1])
        tau=float((eo2[1]-eo2[0])/2)
        tk=np.diag(U0.T@k@U0)
        beta=float((tk[1]-tk[0])/2)
        R=np.linalg.norm(np.subtract(atoms[1][1],atoms[0][1]))
    full=lambda E:float((2*offset+E/scale)*scale**2)
    row=dict(label=label,charges=charges,scaled_nuclear_positions=atoms,scale=scale,basis=basis,
        n=n,singlet_dimension=n*(n+1)//2,S_min=sig[0],E_singlet=full(ee),E_RHF=full(er),E_UHF_best=full(eu),
        T_singlet=te*scale**2,T_RHF=tr*scale**2,T_UHF_best=tu*scale**2,Tc_RHF=diff,
        Tc_UHF_best=diff+(tr-tu)*scale**2,spin_overlap=ov,energy_gap_scaled=er-ee,
        RHF_residual=residual,RHF_dual_gap_fp=dual_gap,UHF_selected_gradient=candidates[selected][3],triplet_lower_minus_singlet=trip_lb-ee,
        triplet_minus_singlet=None if et is None else et-ee,triplet_residual=rt,
        singlet_residual=err,FCI_matvecs=nit,spin_Hessian_quadratic_min=spin,
        UHF_selection_tol=UHF_TOL,UHF_selected_start=selected,Davidson=diagnostics,
        triplet_lower_bound_fp=trip_lb,triplet_solved=et is not None,
        GHF_complement=stabil,UHF_starts=candidates,symmetric_half_splitting=tau,symmetric_kinetic_half_difference=beta)
    if R is not None and scale>1:
        row.update(R=R,physical_R=R/scale,normalized_Tc=diff/(scale*np.log(scale)),tau_ratio=tau/(2/math.e*R*math.exp(-R)),
            beta_ratio=beta/(2/math.e*R*R*math.exp(-R)), effective_t=tau*scale)
    if debug and n<=48:
        # Independent direct construction from AO tensor, using np.kron.
        eri4=mol.intor('int2e_sph')
        M=np.kron(C,C)
        HV=eri4.transpose(0,2,1,3).reshape(n*n,n*n)
        direct=M.T@HV@M+np.diag(D.ravel())
        egs,P=eigh(direct,subset_by_index=[0,1])
        di=P[:,0].reshape(n,n)
        check=2*np.sum((T@di)*di)
        row['direct_E_error']=float(egs[0]-ee)
        row['direct_T_error']=float((check-te)*scale**2)
        row['direct_first_gap']=float(egs[1]-egs[0])
        assert abs(egs[0]-ee)<5e-8 and abs(check-te)<2e-7
        if ghf:
            # independent complement without using the matrix-vector code
            V=np.kron(U,U)[:,1:]
            comp=V.T@(direct-er*np.eye(n*n)-np.kron(Xq,fs)-np.kron(fs,Xq))@V
            eig=eigh(comp,eigvals_only=True,subset_by_index=[0,0])[0]
            row['GHF_complement']['dense_bottom']=eig
            assert abs(eig-val)<1e-6,(eig,val)
    if keep is not None: np.savez_compressed(keep,h=hs,T=T,f=f,Y=Y)
    print(f"{label:16} {basis:13} n={n:3d} Tc={float(diff):+.8g} U={row['Tc_UHF_best']:+.8g} FCI res={err:.1g} spin={spin:.5g} gap={str(stabil and round(stabil['estimated_bottom'],7))} prod={ov:.5g}",flush=True)
    return row

def diat(M,basis,c=None,**kwargs):
    R=radius(M,c)
    return solve(f'M={M}'+('' if c is None else f',c={c:.2f}'),[('H',(0.,0.,0.)),('H',(R,0.,0.))],[M+1,M],M,basis,**kwargs)
def hydrogen(R,basis,**kwargs):
    return solve(f'H2 R={R:g}',[('H',(0.,0.,0.)),('H',(R,0.,0.))],[1,1],1,basis,**kwargs)
def hehh(basis,**kwargs):
    return solve('HeHH Yang',[('He',(0.,0.,0.)),('H',(4.,1.05,0.)),('H',(4.,-1.05,0.))],[2,1,1],1,basis,**kwargs)
def save(rows,name):
    out=dict(status='numerical only; electronic energies omit nuclear repulsion; distances in bohr',pyscf=pyscf.__version__,
           numpy=np.__version__,units='E and T in physical hartree. shift-subtracted E residuals and complement eigenvalues in Hartree/scale.',rows=rows)
    (ROOT/'results'/name).write_text(json.dumps(out,indent=2,allow_nan=False,default=lambda x:x.item())+'\n',encoding='utf8')
def main(suite):
    rows=[]
    for f,args,kw in cases(suite):
        rows.append(f(*args,**kw));save(rows,'coulomb3d_'+suite+'.json')
def cases(suite):
    if suite=='check':
        yield hydrogen,(1.4,'cc-pvdz'),dict(debug=True)
        yield hydrogen,(6.,'cc-pvdz'),dict(debug=True)
        yield hehh,('cc-pvdz',),dict(debug=True)
        yield diat,(20,'et0'),dict(debug=True)
        yield diat,(100,'et0'),dict(debug=True)
    elif suite=='scout':
        for M in (2,3,4,5,6,8,10,12,15,20,25,30,40,50,60,80,100,150,200,300,500,1000,2000,5000,10000):
            yield diat,(M,'et0'),dict(ghf=False,startnum=3)
    elif suite=='series':
        for M in (3,5,8,10,15,20,30,50,80,100,200,500,1000,2000,5000,10000):
            yield diat,(M,'et1'),dict(ghf=True,startnum=4)
    elif suite=='refine':
        for M in (5,10,20,50,100,200,500,1000,5000):
            for basis in ['et2','et3']:
                yield diat,(M,basis),dict(ghf=True,startnum=5)
    elif suite=='second_basis':
        for M,R in [(3,4.),(4,4.25),(5,4.5),(6,4.75),(10,5.25),(50,radius(50)),(100,radius(100))]:
            for basis in ['unc-cc-pvtz','unc-cc-pvqz','unc-cc-pv5z','unc-aug-cc-pv5z']:
                yield diat,(M,basis,float(R-radius(M,0))),dict(ghf=True,startnum=4)
    elif suite=='lowZ':
        for M,R in [(3,3.75),(3,4.),(4,4.25),(5,4.5),(6,4.75),(8,5.),(10,5.25),(20,6.)]:
            for basis in ['et1','et2','et3']:
                yield diat,(M,basis,float(R-radius(M,0))),dict(ghf=True,startnum=6)
    elif suite=='highL':
        for M,R in [(3,4.),(4,4.25),(5,4.5),(6,4.75),(10,5.25),(50,radius(50)),(100,radius(100)),(1000,radius(1000)),(5000,radius(5000))]:
            yield diat,(M,'et4',float(R-radius(M,0))),dict(ghf=True,startnum=4)
    elif suite=='tune':
        for M in (2,3,4,5,6,7,8,9,10,12,15,20,25,30,50,80):
            for R in np.arange(4.,11.01,.25):
                yield diat,(M,'et0',float(R-radius(M,0))),dict(ghf=False,startnum=2)
    elif suite=='controls':
        for R in (1.4,3.,5.,7.,9.):
            for basis in ['cc-pvdz','cc-pvtz','cc-pvqz','aug-cc-pvqz']:
                yield hydrogen,(R,basis),dict(ghf=True,startnum=5)
        for basis in ['cc-pvdz','cc-pvtz','aug-cc-pvtz','cc-pvqz']:
            yield hehh,(basis,),dict(ghf=True,startnum=6)
    else:raise ValueError(suite)
if __name__=='__main__':
    for suite in (sys.argv[1:] or ['check']):main(suite)
