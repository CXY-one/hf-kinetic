"""Separate, stdlib-only interval proof of the Hooke polynomial assertions.
The operator is applied to u=r P exp(-r^2/2) on the half-line.
No data or functions from hooke_certificate.py are used.
"""
from fractions import Fraction as F
from pathlib import Path
from math import comb
import json
OUT=Path(__file__).resolve().parents[1]/'results'
Z=F(0)
def require(p):
    if not p: raise ValueError('independent certificate failed')

class Poly:
    # sparse dict of monomial powers (coupling x, w=1/sqrt(pi)) -> Fraction
    def __init__(self,a):
        if isinstance(a,Poly): self.d=a.d
        elif isinstance(a,dict): self.d={k:v for k,v in a.items() if v}
        else: self.d={(0,0):F(a)} if a else {}
    def __mul__(self,other):
        r={}
        for (i,j),c in self.d.items():
            for (h,k),d in Poly(other).d.items():
                key=(i+h,j+k); r[key]=r.get(key,Z)+c*d
        return Poly(r)
    __rmul__=__mul__
    def __add__(self,other):
        r=self.d.copy()
        for k,z in Poly(other).d.items(): r[k]=r.get(k,Z)+z
        return Poly(r)
    __radd__=__add__
    def __neg__(self):return Poly({k:-a for k,a in self.d.items()})
    def __sub__(self,z):return self+(-z)
    def __rsub__(self,z):return -self+z
    def __pow__(self,n):
        if n==0:return Poly(1)
        if n==1:return self
        a=self**(n//2)
        return (a*a)*self if n%2 else a*a

X=Poly({(1,0):F(1)})
W=Poly({(0,1):F(1)})
coeffs={}
def verify(name,P,a,b=None,cancel=0):
    # Check a bivariate power expansion after mapping both variables to [0,1].
    # Convert to Bernstein by the binomial formula, retaining all w dependence.
    # On the unbounded interval use x=a+z and the power basis in z.
    a=F(a);b=F(b) if b is not None else None
    lo=F(56418958354775,10**14);hi=lo+F(1,10**14)
    require(all(i>=cancel for i,j in P.d))
    I=max(i for i,j in P.d)-cancel; J=max(j for i,j in P.d)
    A=[[Z]*(J+1) for i in range(I+1)]
    for (i,j),v in P.d.items():A[i-cancel][j]=v
    def transform(m,c,h):
        n=len(m)-1
        t=[sum((m[k]*comb(k,l)*c**(k-l) for k in range(l,n+1)),Z) for l in range(n+1)]
        if h is None:return t
        t=[v*h**l/comb(n,l) for l,v in enumerate(t)]
        return [sum((v*comb(i,l) for l,v in enumerate(t[:i+1])),Z) for i in range(n+1)]
    B=[transform(row,lo,hi-lo) for row in A]
    C=[transform(col,a,None if b is None else b-a) for col in zip(*B)]
    bound=min(v for row in C for v in row)
    if bound<=0: raise ArithmeticError(name,bound)
    coeffs[name]=dict(x_range=[str(a),str(b) if b is not None else 'unbounded'],x_factor=cancel,
                      degrees=[I,J],positive_count=(I+1)*(J+1),min_bernstein=str(bound))

def oscillator(x,branch):
    if branch=='left':
        u={1:1,2:x*F(23,25)+x**2*F(11,100)-x**3*F(3,100),
           3:-x*F(28,125)+x**2*F(77,500)+x**3*F(7,100),4:F(29,1000)*(x-x*x)}
    else:
        u={1:1,2:x,3:F(1,3)*(x*x-x),4:F(1,15)*(x**3-3*x*x+2*x)}
    # First and second derivatives including the Gaussian; integrals use
    # (2/sqrt(pi)) integral_0^infty dr exp(-r²) r^j.
    def diff(poly):
        d={}
        for n,c in poly.items():
            if n:d[n-1]=d.get(n-1,0)+n*c
            d[n+1]=d.get(n+1,0)-c
        return d
    Hu={n:-F(1,2)*c for n,c in diff(diff(u)).items()}
    for n,c in u.items():
        Hu[n+2]=Hu.get(n+2,0)+F(1,2)*c
        Hu[n-1]=Hu.get(n-1,0)+x*c
    M=[Poly(1),W]
    for i in range(2,16):M.append(F(i-1,2)*M[i-2])
    integral=lambda p,q:sum(M[i+j]*c*d for i,c in p.items() for j,d in q.items())
    norm,first,second=integral(u,u),integral(u,Hu),integral(Hu,Hu)
    gap=F(7,2)+F(9,20)*x
    d=gap*norm-first
    return (first+F(3,2)*norm,norm),(gap*first-second+F(3,2)*d,d)

def gauss(x):
    B=20+x;L=20+F(72,25)*x
    # common denominator t0; d is 2-body contribution g J times t0
    t0=4*B**2*L**2;d=8*W*x*L*B**3;K=3*(B**4+L**4)
    Eh=2*K+d
    # variance from centered r² and the two exact Coulomb moments
    z=2*(L**4-B**4)
    var=F(3,2)*z**2-F(1,2)*z*d+F(64,3)*x*x*B**6*L**2-d**2
    gap=F(7,2)*t0-K-d
    return (Eh,t0),(Eh*gap-2*var,t0*gap),gap

def exactT(tag):
    (u,U),(l,L)=oscillator(X,tag)
    (h,H)=oscillator(F(9,10)*X,tag)[1]
    return l*U*H-15*u*L*H+15*h*U*L,2*L*U*H

def classical(p):
    # Independent direct radial integrals, cleared using one common product
    # for each denominator class.  k=p^2/(2p+1)/I, v=I4/I, j=2 J/I^2.
    def mult(items):
        q=Poly(1)
        for y in items:q=q*y
        return q
    signs=[1,-2,1]; A=[3+i*p for i in range(3)];B=[5+i*p for i in range(5)]
    mA,mB=mult(A),mult(B)
    a=[mult(A[:i]+A[i+1:]) for i in range(3)]
    b=[mult(B[:i]+B[i+1:]) for i in range(5)]
    I=sum(t*x for t,x in zip(signs,a));I4=sum(t*x for t,x in zip(signs,b))
    J=sum(t*s*a[i]*b[i+j] for i,t in enumerate(signs) for j,s in enumerate(signs))
    n=p*(2*p+5);d=2*p+2
    return ((1+F(9,5)*p*p)*(2*p+1)*I**2*mB*n*n*d*d-
        p*p*mA*I*mB*d**4-I4*mA*n**4*(2*p+1)*I-2*p**3*J*mA*d**3*n*(2*p+1))

def main():
    def bounds(q):
        # independent number of terms in Machin's formula
        a=sum(F((-1)**j,(2*j+1)*q**(2*j+1)) for j in range(22))
        return a,a+F(1,45*q**45)
    a,b=bounds(5);c,d=bounds(239)
    require(F(56418958354775,10**14)**2*(16*b-4*c)<1<F(56418958354776,10**14)**2*(16*a-4*d))
    require(F(27,8)*(F(1,8)-F(9,512))>(F(9,20)+F(7,32))**3)
    for tag,l,r in [('left',0,1),('right',F(9,10),F(9,2))]:
        (u,U),(a,A)=oscillator(X,tag)
        verify('norm '+tag,U,l,r);verify('temple '+tag,A,l,r)
    H,L=gauss(X)[0];(k,K),g=gauss(F(13,10)*X)[1:]
    verify('tangent gap',g,0,F(2,3))
    a,A=exactT('left')
    verify('weak',(a-F(1,200)*X**2*A)*L*K-3*H*A*K+F(5,2)*k*A*L,0,F(2,3),2)
    for j,(l,r,(b,B)) in enumerate([(F(2,3),1,(a,A)),(1,F(9,2),exactT('right')),(F(9,2),20,(Poly(1),Poly(1)))]):
        verify('T lower '+str(j),b,l,r)
        # (H/2-b)^2*(H+b) expanded before clearing denominators
        verify('Coulomb '+str(j),F(1458,125)*X**2*(L*B)**3-H**3*B**3+3*H**2*b*L*B**2-4*b**3*L**3,l,r)
    verify('strong',classical(X),3)
    out=dict(result='PASS',engine='Python Fraction, bivariate Bernstein, half-line direct derivatives',
        w=['0.56418958354775','0.56418958354776'],checks=coeffs)
    (OUT/'hooke_independent.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf8')
    print('Independent Hooke tests:',len(coeffs),'positive coefficients',sum(q['positive_count'] for q in coeffs.values()))
if __name__=='__main__': main()
