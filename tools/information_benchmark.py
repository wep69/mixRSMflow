"""Independent analytic and numerical checks, not execution of the R package."""
import json
from pathlib import Path
import numpy as np

rng=np.random.default_rng(20261210)
checks=[]
def verify(name, actual, expected, tolerance=1e-10):
    actual=np.asarray(actual); expected=np.asarray(expected)
    err=float(np.max(np.abs(actual-expected)))
    checks.append(dict(name=name, actual=actual.tolist(),expected=expected.tolist(),max_error=err,tolerance=float(tolerance),passed=bool(err<=tolerance)))

def metrics(X,F,G):
    n,p=X.shape
    M=X.T@X/n; inv=np.linalg.inv(M)
    pv=np.einsum('ij,jk,ik->i',F,inv,F)
    gv=np.einsum('ij,jk,ik->i',G,inv,G)
    eig=np.linalg.eigvalsh(M)
    return np.array([np.linalg.det(M)**(1/p),np.trace(inv),pv.mean(),gv.max(),eig.min()])

for q in (2,3,4,5):
    X=np.eye(q); F=np.vstack([X,np.full(q,1/q)])
    m=metrics(X,F,X)
    verify(f'q{q}_discrete_DAIGE',m,[1/q,q*q,(q*q+1)/(q+1),q,1/q])
    verify(f'q{q}_replication',metrics(np.tile(X,(4,1)),F,X),m)
    # E[x_i x_j] for Dirichlet(1,...,1): (1+delta_ij)/(q*(q+1)).
    Q=(np.ones((q,q))+np.eye(q))/(q*(q+1))
    verify(f'q{q}_analytic_I',np.trace(q*np.eye(q)@Q),2*q/(q+1))
    S=rng.dirichlet(np.ones(q),size=100000)
    v=q*np.sum(S*S,axis=1); se=v.std(ddof=1)/np.sqrt(len(v))
    verify(f'q{q}_MC_I',v.mean(),2*q/(q+1),5*se)
    # L-pseudocomponents: affine image of uniform simplex; same linear prediction loss.
    L=np.repeat(.1/q,q); V=L+.9*X; E=L+.9*S
    verify(f'q{q}_restricted_I_G',metrics(V,E,V)[2:4],[v.mean(),q])
    verify(f'q{q}_G_efficiency',q/m[3],1)
    verify(f'q{q}_raw_variance_replication',np.trace(np.linalg.inv((2**.5*X).T@(2**.5*X))),q/2)

result={'scope':'independent NumPy calculations; R package not executed','checks':checks,'passed':sum(x['passed'] for x in checks),'total':len(checks)}
path=Path(__file__).resolve().parents[1]/'inst/metadata/information_benchmark_03A.json'
path.write_text(json.dumps(result,indent=2)+'\n')
print(f"{result['passed']}/{result['total']} independent checks passed")
assert result['passed']==result['total']
