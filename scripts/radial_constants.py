"""High-precision diagnostics for RADIAL.md. No floating result proves a spectral bound."""
from pathlib import Path
import json,mpmath as m
ROOT=Path(__file__).resolve().parents[1]
def evaluate(precision):
    m.mp.dps=precision;R=m.mpf(256)
    h=m.sech; t=m.tanh
    # exact b0 norm^2: 1 - 2 R /sinh(2R). Stable cumulative via log1p.
    n=1-2*R/m.sinh(2*R)
    def ca(r):return t(r)**3
    def cb(r):
        # hyperbolic product identity with analytic radial primitive
        # ∫ sech(r-R)sech(r+R) dr = log(cosh(r+R)/cosh(r-R))/sinh(2R).
        if not r:return m.mpf('0')
        u=(t(r-R)+t(r+R))/2-m.log(m.cosh(r+R)/m.cosh(r-R))/m.sinh(2*R)
        return u/n
    seq=[0,1,5,20,80,160,220,240,250,254,256,258,262,272,300,400,m.inf]
    def J(a,b):return m.quad(lambda r:a(r)*b(r)/r**2 if r else m.mpf('0'),seq)
    A=J(ca,ca);B=J(cb,cb);C=J(ca,cb)
    tau=2*m.sqrt(6)*m.exp(-R);g=2*m.mpf(152)/25*tau/(A+B-2*C)
    delta=m.mpf(5)/6*(m.mpf(9429)/1450*tau+g*(A-B)/2)
    def xrat(r):
        a=h(r-R);b=h(r+R)
        return -(a-b)/m.sqrt(2*n)*(a*a+b*b)*m.sqrt(3)*h(r)*t(r)/tau
    JX=m.quad(xrat,seq)
    return dict(A=A,B=B,C=C,tau=tau,g=g,delta=delta,off_diagonal_over_tau=JX,
        U=g*((A+B)/2-C)/tau,d=(m.mpf(6)/5*delta-g*(A-B)/2)/tau)
def main():
    lo=evaluate(44);hi=evaluate(76)
    dif={k:abs(lo[k]/hi[k]-1) for k in lo}
    if max(dif.values())>m.mpf('1e-28'):raise ArithmeticError(dif)
    result=dict(method='mpmath quadrature on analytic radial cumulatives at 44 and 76 digits. Diagnostic only.',
            max_relative_change=m.nstr(max(dif.values()),8),values={k:m.nstr(v,40) for k,v in hi.items()})
    print(result)
    (ROOT/'results/radial_constants.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
if __name__=='__main__':main()
