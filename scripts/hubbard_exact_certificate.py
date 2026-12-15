"""Exact rational eigenstate, ordering and observables. No numerical root finding."""
from fractions import Fraction as F
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[1]

def pair(r, a, b, u, d):
    # h=((-d/2,-1),(-1,d/2)), ordered opposite-spin coordinates AA,AB,BA,BB.
    p = 1 / (1 + r*r)
    assert d == 1/r - r + u*(2*p-1)
    s, z = a+b, a*a+2+b*b
    assert (u-d+s)*a == 2 and (u+d+s)*b == 2
    assert a>0 and b>0 and s>0 and r>0
    H = [[u-d,-1,-1,0],[-1,0,0,-1],[-1,0,0,-1],[0,-1,-1,u+d]]
    v, w = [a,1,1,b], [1,r,r,r*r]
    assert [sum(c*y for c,y in zip(row,v)) for row in H] == [-s*x for x in v]
    def expec(x, A):
        return sum(x[i]*A[i][j]*x[j] for i in range(4) for j in range(4))/sum(y*y for y in x)
    Ht = [[c if i!=j else 0 for j,c in enumerate(row)] for i,row in enumerate(H)]
    Te, Th = expec(v,Ht), expec(w,Ht)
    assert Te == -4*s/z and Th == -4*r*p
    assert expec(v,H) < expec(w,H)
    margin = r+1/r-u
    assert margin>0 # global HF via the two-site determinant estimate
    assert 2*(a*a+1)/z < 2*p
    return dict(r=r, a=a,b=b,U=u,d=d, Fock_gap=r+1/r, global_margin=margin,
        norm_sq=z, E_exact=-s, E_HF=expec(w,H), T_exact=Te, T_HF=Th, T_C=Te-Th,
        N_A_exact=2*(a*a+1)/z,N_A_HF=2*p, N_A_difference=2*(a*a+1)/z-2*p)

def diatomic():
    r, t, d, u, q = F(1,2), F(5,12), F(1), F(5,8), F(1,16)
    p=1/(1+r*r)
    assert t*(1/r-r)+u*(2*p-1)==d
    f=-4*t*r*p-d*(2*p-1)+u*(p*p+(1-p)**2)
    b=4*t*r*p+d*(2*p-1)+u*(p*p+(1-p)**2)
    k=2*u*p*(1-p)
    improvement=(2*q*k-(b-f)*q*q)/(1+q*q)
    assert improvement == F(58,3855)>F(3,200)
    return dict(t=t,u=u,d=d,r=r,q=q,E_HF=f,E_virtual=b,W_double=k,
                lower_bound_C=improvement)

def main():
    h=pair(F(2,5),F(68,33),F(40,187),F(5887,2040),F(2849,680))
    a=pair(F(2,3),F(4,3),F(8,15),F(91,120),F(9,8))
    assert h['T_C']==F(-66032,990089) and a['T_C']>0
    out=dict(convention="T_C=T_exact-T_HF. One-body diagonal is (-d/2,d/2).", hopping=h, population=a, two_nuclei=diatomic())
    (ROOT/'results/hubbard_exact_certificate.json').write_text(json.dumps(out,indent=2,default=str)+'\n',encoding='utf-8')
    print('rational certificates:', h['T_C'],a['N_A_difference'],out['two_nuclei']['lower_bound_C'])
if __name__=='__main__': main()
