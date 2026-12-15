"""Independent floating-point diagnostics for harmonic confinement.
The displaced Gaussian branch is only a restricted UHF trial class.
No value in this file enters the polynomial certificates.
"""
import os
for key in ['OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','MKL_NUM_THREADS']:os.environ[key]='1'
from pathlib import Path
import numpy as np
from scipy.linalg import eigh_tridiagonal
from scipy.optimize import minimize
from scipy.special import roots_legendre
from math import sqrt,pi
import json
ROOT=Path(__file__).resolve().parents[1]
def radial(g,N):
    L=10+g**(1/3)*1.6
    h=L/(N+1);r=h*np.arange(1,N+1);V=r*r/2;dk=1/h**2;off=np.full(N-1,-dk/2)
    def first(v):
        E,M=eigh_tridiagonal(dk+v,off,select='i',select_range=(0,0))
        return E[0],M[:,0]
    def J(rho):return np.cumsum(rho)/r+np.cumsum((rho/r)[::-1])[::-1]-rho/r
    def energy(f):return np.sum(np.diff(np.r_[0,f,0])**2)*dk/2
    E,u=first(V+g/sqrt(2)/r)
    te=.75+energy(u)
    erel=E+1.5
    virial=2*te-2*(.75+u**2@V)+g/sqrt(2)*(u**2@(1/r))
    f=first(V)[1]
    for i in range(12000):
        mu,v=first(V+g*J(f**2))
        if np.linalg.norm(f-v)<2e-8:break
        f+=(v-f)*min(.85,2/(2+g**.75),5/max(g,.1));f/=np.linalg.norm(f)
    if i>=11999:raise ArithmeticError(g)
    th=2*energy(f)
    wr=g*(f**2@J(f**2));F=th+2*(V@f**2)+wr
    dual=F-(2*mu-wr)
    assert abs(dual)<2e-7 and erel<=F+1e-6 and te>th
    return dict(g=g,omega=1/g**2,N=N,L=L,h=h,scaled_E_exact=erel,scaled_E_RHF=F,scaled_T_exact=te,
                scaled_T_RHF=th,scaled_Tc_RHF=te-th,physical_Tc_RHF=(te-th)/g**2,
                radial_dual_gap_fp=dual,scf_error=float(np.linalg.norm(f-v)),iterations=i+1,
                exact_virial_residual=virial,rhf_virial_residual=2*th-4*(V@f**2)+wr)
def gaussian(g):
    x,w=roots_legendre(384);u=(x+1)/2;s=u/(1-u);w=w/2/(1-u)**2
    d0=(2*g)**(1/3)
    def trial(z):
        a,b,d=z
        T=(a+2*b)/2
        V=(1/a+2/b)/2+d*d/4
        X=1+2*s*s/a;Y=1+2*s*s/b
        W=2/sqrt(pi)*np.dot(w,np.exp(-s*s*d*d/X)/np.sqrt(X)/Y)
        return T+V+g*W,T,V,W
    opts=[]
    for start in [[sqrt(2),1/sqrt(2),d0],[.9,.9,0]]:
        m=minimize(lambda z:trial(z)[0]-.75*d0*d0,start,method='Nelder-Mead',
                 bounds=[(.002,3),(.002,3),(0,2*d0)],
                 options={'xatol':2e-7,'fatol':1e-10,'maxiter':800})
        opts.append(m)
    m=min(opts,key=lambda o:o.fun)
    return dict(g=g,trial_E_minus_classical=m.fun,trial_T=trial(m.x)[1],parameters=list(m.x),success=bool(m.success))
def main():
    rows=[radial(float(g),N) for g in [.05,.1,.2,.5,1.,sqrt(2),2.,3.,4.,5.,7.,10.,16.,27.,40.,80.,150.,300.,600.]
          for N in [639,1279,2559]]
    G=[gaussian(g) for g in [1.,2.,3.,4.,6.,8.,10.,16.,30.,50.,100.,300.,1000.,3000.,10000.,1e5,1e6]]
    assert all(q['success'] for q in G)
    # exactly solvable omega=1/2 at g=sqrt(2) has E/omega=4
    taut=next(q for q in rows if q['g']==sqrt(2) and q['N']==2559)
    assert abs(taut['scaled_E_exact']-4)<2e-5
    out=dict(status='floating point radial continuum diagnostics and Gaussian UHF subclass only',
        scaled='all energies and kinetic values divided by omega except physical_Tc_RHF',
        reference_limits=dict(exact=(3+sqrt(3))/4,rhf=0,uhf=sqrt(2)),
        radial=rows,Gaussian_UHF_trials=G)
    (ROOT/'results'/'hooke_probe.json').write_text(json.dumps(out,indent=2,allow_nan=False)+'\n',encoding='utf8')
    print('Hooke radial',len(rows),'Gaussian trials',len(G),'Taut E/omega',taut['scaled_E_exact'])
if __name__=='__main__':main()
