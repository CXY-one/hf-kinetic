"""Rational parts of the written estimates + interval arithmetic for the dimer roots.
No continuum bound is inferred merely by running this code.
"""
from fractions import Fraction as Q
from pathlib import Path
from math import factorial as fac,comb
import json
ROOT=Path(__file__).resolve().parents[1]
def check(cond):
    if not cond:raise ArithmeticError
def root(T,U,D,r,lo,hi):
    a=lambda s:2*T/(s+U-D)
    b=lambda s:2*T/(s+U+D)
    f=lambda s:T*(a(s)+b(s))-s
    p=1/(1+r*r)
    check(T>0 and r>0 and U>=0 and D>0)
    check(T*(1/r-r)+U*(2*p-1)==D)
    check(lo>0 and lo>D-U and f(lo)>0>f(hi))
    A,B=(a(hi),a(lo)),(b(hi),b(lo))
    n=lambda a,b:2*(a*a+1)/(a*a+b*b+2)
    zmin=A[0]**2+B[0]**2+2;zmax=A[1]**2+B[1]**2+2
    de=(-4*hi/zmin+4*T*r*p,-4*lo/zmax+4*T*r*p)
    ns=n(A[0],B[1]),n(A[1],B[0])
    delta=T*(r+1/r);K=2*U*p*(1-p)
    check(delta-2*K>0)
    # Bisection reference, not used for interval acceptance.
    l,h=lo,hi
    for _ in range(120):
        y=(l+h)/2
        if f(y)>0:l=y
        else:h=y
    s=(l+h)/2
    return dict(t=T,U=U,d=D,ratio=r,s=(lo,hi),a=A,b=B,N=ns,TC=de,HF_N=2*p,Delta=delta,K=K,
                stability=delta-2*K,root_approx=float(s),N_approx=float(n(a(s),b(s))),
                Tc_approx=float(-4*s/(a(s)**2+b(s)**2+2)+4*T*r*p))
def endpoints():
    a=sum(Q((-1)**k,fac(k)) for k in range(12));b=a+Q(1,fac(12))
    check(Q(3678,10000)<a<b<Q(368,1000))
    # Negative numerator: upper endpoints enlarge it and the denominator.
    l,r=Q(3678,10000),Q(368,1000)
    small=-Q(9,8)+(Q(3,4)-Q(3,2)*(1-2*r*r)-Q(3,2)*l)/(1+Q(7,3)*r)
    large=Q(1,2)+Q(1,12)+Q(48,12**4)/Q(1,8)+Q(5,144)
    check(small<-Q(803,500))
    check(large==Q(275,432))
    check((Q(803,500)/large)**25>18**8)
    check(Q(5,2000**2)/(Q(1,2000)-Q(5,2000**2))<Q(1,200))
    return dict(inv_e=(a,b),near_energy_upper=small,far_binding_upper=large,
                power_difference=(Q(803,500)/large)**25-18**8,kinetic_ratio_strict_upper=Q(17,25))
def explicit(d):
    # R > N. The proof supplies envelope estimates and spectral projections.
    N=10**500
    eupper=Q(1,1)/sum(Q((-1)**k,fac(k)) for k in range(12))
    elower=Q(1,1)/(sum(Q((-1)**k,fac(k)) for k in range(12))+Q(1,fac(12)))
    check(elower*d['t']/2>Q(1,3) and eupper*d['t']*(1+Q(1,10**200))/2<Q(1,2))
    check(Q(9,10)*Q(3,2)-1-(Q(3,2)+Q(3,2)**2)/200>0)
    check(sum(comb(6,k)*fac(k) for k in range(7))<2000)
    check(6*Q(2,100)*Q(55,100)*Q(45,100)*Q(1,3)*Q(1,10)>Q(1,10**4))
    check(Q(1,4)*Q(199,200)-Q(33,200)-Q(6,N)>Q(1,10**4))
    check(2*10**8*Q(1,N)<Q(1,10**80))
    check(Q(1,10**4)-4*Q(1,N)>Q(200,3*10**6))
    check(d['K']==Q(125,841)<Q(16,100) and d['Delta']-d['K']>Q(60,100))
    check(d['stability']>Q(45,100))
    check(2*d['t']**2<Q(4,10)**2)
    check(d['TC'][1]/d['t']+Q(1,10**19)<-Q(4,100))
    check(Q(59,100)-Q(161,1000)-Q(1,10)>Q(3,10))
    check(10**9< (Q(4,100)*Q(1,10**5)-Q(1,10**7))*N)
    return dict(log_M_lower='10^500', conclusion='T_exact - T_HF < -1e-7 M R',
                noninteracting_hop_gap=d['Delta']-d['K'],check='scalar comparisons only')
def radial(r):
    R=256
    # 2 sqrt(6) between 4 and 5.
    elo=Q(2718,1000);ehi=Q(2719,1000)
    check(elo<sum(Q(1,fac(j)) for j in range(8)))
    check(sum(Q(1,fac(j)) for j in range(10))+Q(2,fac(10))<ehi)
    check(4/ehi**R>Q(1,10**112) and 5/elo**R<Q(1,10**109))
    check(Q(9,10)**6/2>Q(26,100))
    check(Q(1,80*R**2)-Q(2,10**109)>Q(1,10**7))
    check(Q(5,1)*Q(1,10**9)+Q(33,10**9)<Q(1,10**7))
    check(2*r['U']/(Q(26,100)-2*Q(2,100))<100)
    check(Q(5,6)*(r['d']+100*Q(3,2))<500)
    check(Q(1,200)<r['stability'] and r['K']==Q(1216,841))
    check(r['stability']-Q(3,10000)-Q(1,1000)>Q(6,1000))
    check(Q(4,10**11)>Q(144*10**9,10**109))
    return dict(R=R,tau_interval=['1e-112','1e-109'],high_angular_margin=Q(1,10**7),
                projected_HF_relative_margin=Q(3,40))
def main():
    a=root(Q(635,2436),Q(5,8),Q(1),Q(2,5),Q(618557,10**6),Q(618558,10**6))
    b=root(Q(1),Q(152,25),Q(9429,1450),Q(2,5),Q(170263,10**5),Q(170265,10**5))
    check(a['a'][1]<Q(214056,10**5) and a['b'][1]<Q(23238,10**5))
    check(a['TC'][1] < -Q(13,1000))
    check(b['a'][1]<Q(15627,10**4) and b['b'][0]>Q(14,100))
    check(b['N'][1]<Q(193,125))
    margins={}
    for z,p in [(Q(17,25),Q(3,100)),(Q(1,100),Q(1,10)),(Q(5,21),Q(3,40))]:
        h=b['HF_N']
        q=(h-Q(193,125))*(1-z)-p*(h+(2-h)*z)
        check(q>0);margins[str(z)]={'ratio':p,'slack':q}
    check(margins['5/21']['slack']==Q(131,43500))
    out=dict(status='PASS',two=a,relative=b,endpoint=endpoints(),relative_slack=margins,
             paper_constant_checks=explicit(a),radial=radial(b))
    (ROOT/'results/constants.json').write_text(json.dumps(out,indent=2,default=str)+'\n',encoding='utf8')
    print('Scalar constants and root brackets PASS',a['Tc_approx'],b['N_approx'])
if __name__=='__main__':main()
