"""Exact rational certificate for HOOKE.md.  No eigensolver, grids or floats."""
from pathlib import Path
from math import comb
from hashlib import sha256
import json
from flint import fmpq as Q, fmpq_mpoly_ctx, fmpq_poly
OUT=Path(__file__).resolve().parents[1]/'results'
ctx=fmpq_mpoly_ctx.get(['x','w'])
x,w=ctx.gens()
one=x**0
data={}
def check(test):
    if not test: raise ArithmeticError('certificate failed')
def atan_bounds(q):
    n=36
    lo=sum(Q((-1)**k,(2*k+1)*q**(2*k+1)) for k in range(n))
    return lo,lo+Q(1,(2*n+1)*q**(2*n+1))
a,b=atan_bounds(5); c,d=atan_bounds(239)
lo_pi,hi_pi=16*a-4*d,16*b-4*c
W0,W1=Q(56418958354775628694,10**20),Q(56418958354775628695,10**20)
check(W0**2*hi_pi<1<W1**2*lo_pi)
data['w_interval']=[str(W0),str(W1)]
data['machin_terms']=36
data['positive']={}
def positive(name,P,l,r,order=0):
    # Substitute w between rational bounds coefficient by coefficient. x>=0.
    # For the interval [l,r], compute (1+z)^n L((l+r z)/(1+z)).
    # r=None means L(l+z). Strict positivity at every finite endpoint too.
    table=P.to_dict()
    deg=int(P.degrees()[0])-order
    co=[Q(0)]*(deg+1)
    for (i,j),c in table.items():
        check(i>=order)
        co[int(i)-order]+=c*(W0 if c>=0 else W1)**int(j)
    z=fmpq_poly([0,1])
    A=Q(l)+(Q(1) if r is None else Q(r))*z
    B=fmpq_poly([1]) if r is None else 1+z
    poly=fmpq_poly([co[-1]])
    q=fmpq_poly([1])
    for y in reversed(co[:-1]):
        q*=B
        poly=A*poly+y*q
    a=poly.coeffs()
    m=min(a)
    if len(a)!=deg+1 or m<=0:
        raise ArithmeticError((name,len(a),deg+1,[i for i,v in enumerate(a) if v<=0][:20]))
    data['positive'][name]=dict(interval=[str(l),'infinity' if r is None else str(r)],
        removed_x_order=order,degree=deg,degree_w=int(P.degrees()[1]),
        coefficients=len(a),minimum=str(m),
        sha256=sha256((','.join(map(str,a))).encode()).hexdigest())

def moment(j):
    if j==-2:return 2*one
    if j==-1:return 2*w
    if j< -2:raise ArithmeticError(j)
    return moment(j-2)*Q(j+1,2)
def dot(p,q):
    return sum(a*b*moment(i+j) for i,a in p.items() for j,b in q.items())
def relative(t,second):
    if not second:
        p={0:one,1:t*(92+11*t-3*t**2)/100,2:t*(t-1)*(224+70*t)/1000,3:29*t*(1-t)/1000}
    else:
        p={0:one,1:t,2:t*(t-1)/3,3:t*(t-1)*(t-2)/15}
    m={i:0*one for i in range(-1,4)}
    for j,c in p.items():
        m[j]+=j*c
        m[j-1]+=t*c
        if j>=1:m[j-2]-=Q(j*(j+1),2)*c
    D,N,S=dot(p,p),dot(p,m),dot(m,m)
    A=2+Q(9,20)*t
    den=A*D-N
    return (3*den+A*N-S,den),(3*D+N,D)
def gaussian(t):
    # b=C/D is the inverse width. mu, variance and RHF total energies
    C=1+t/20;D=1+Q(18,125)*t
    L=C**2*D**2
    V=2*t*w*C**3*D
    mu=Q(3,4)*(C**4+D**4)+V
    U=2*mu-V
    gap=Q(7,2)*L-mu
    var=Q(3,8)*(C**4-D**4)**2+4*t**2*(Q(1,3)-w*w)*C**6*D**2+V*(C**4-D**4)/4
    return (U*gap-2*var,L*gap),(U,L),gap
def lincomb(*args):
    n,d=0*one,one
    for weight,(a,b) in args:
        n,d=n*b+weight*a*d,d*b
    return n,d
def exact_T(second):
    low,up=relative(x,second)
    left,_=relative(Q(9,10)*x,second)
    return lincomb((Q(1,2),low),(-Q(15,2),up),(Q(15,2),left))
def main():
    # The comparison frequency 1-x/16 is positive; cube the remaining slope test.
    check(Q(3,2)**3*(Q(1,8)-Q(9,2)*Q(1,256))>(Q(9,20)+Q(7,32))**3)
    for second,l,r in [(False,0,1),(True,Q(9,10),Q(9,2))]:
        lo,up=relative(x,second)
        tag='II' if second else 'I'
        positive('D_'+tag,up[1],l,r)
        positive('Temple_gap_'+tag,lo[1],l,r)
    hk,_,delta=gaussian(Q(13,10)*x)
    _,h,_=gaussian(x)
    positive('HF_Temple_gap',delta,0,Q(2,3))
    b=exact_T(False)
    small=lincomb((1,b),(-3,h),(Q(5,2),hk),(-Q(1,200),(x*x,one)))
    positive('small_T_gap_minus_x2_over_200',small[0],0,Q(2,3),order=2)
    for tag,l,r,(u,v) in [('I',Q(2,3),1,b),('II',1,Q(9,2),exact_T(True)),('III',Q(9,2),20,(one,one))]:
        U,L=h
        positive('B_'+tag,u,l,r)
        test=Q(729,250)*x*x*(L*v)**3-(U*v/2-u*L)**2*(U*v+u*L)
        positive('moment_'+tag,test,l,r)
    # p=x here denotes g^(1/3); radius=p*(2p+5)/(2p+2).
    p=x
    A=(p+3)*(2*p+3)
    k=(3*A,2*(2*p+1))
    v=(3*A,5*(p+5)*(2*p+5))
    j=(6*A*(12*p*p+89*p+124),5*(p+5)*(2*p+5)*(3*p+5)*(4*p+5))
    C,D=p*(2*p+5),2*(p+1)
    tail=lincomb((1,(1+Q(9,5)*p*p,one)),(-1,(k[0]*D**2,k[1]*C**2)),
           (-1,(v[0]*C**2,v[1]*D**2)),(-1,(p**3*j[0]*D,j[1]*C)))
    positive('strong',tail[0],3,None)
    data['status']='PASS'
    data['arithmetic']='FLINT exact rationals. Hash input is comma-separated transformed coefficients in ascending order.'
    (OUT/'hooke_certificate.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
    for k,v in data['positive'].items():print(k,v['degree'],v['degree_w'],v['interval'])
if __name__=='__main__':main()
