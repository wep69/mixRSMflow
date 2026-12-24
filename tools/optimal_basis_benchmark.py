"""Independent finite-support and canonical-polynomial reference computations.
Does not execute R source. Python 3 + NumPy; writes evidence JSON."""
import itertools as it, math, json
from pathlib import Path
import numpy as np
root=Path(__file__).resolve().parents[1]
def lattice(q,m):
    return np.array([v for v in it.product(range(m+1),repeat=q) if sum(v)==m],float)/m
def basis(x, model):
    q=x.shape[1]; ps=list(it.combinations(range(q),2)); ts=list(it.combinations(range(q),3)); cols=list(x.T)
    if model=='linear':return np.column_stack(cols)
    cols += [x[:,i]*x[:,j] for i,j in ps]
    if model=='quadratic':return np.column_stack(cols)
    if model in ('cubic','quartic'):cols += [x[:,i]*x[:,j]*(x[:,i]-x[:,j]) for i,j in ps]
    if model in ('cubic','special_cubic'):cols += [np.prod(x[:,t],axis=1) for t in ts]
    if model=='quartic':cols += [x[:,i]*x[:,j]*(x[:,i]-x[:,j])**2 for i,j in ps]
    if model in ('quartic','special_quartic'):cols += [np.prod(x[:,t],axis=1)*x[:,i] for t in ts for i in t]
    if model=='quartic':cols += [np.prod(x[:,t],axis=1) for t in it.combinations(range(q),4)]
    return np.column_stack(cols)
checks=[]
def check(name, ok, **values):
    checks.append(dict(name=name,passed=bool(ok),**values)); assert ok,name
x=np.vstack([np.eye(3),[[.5,.5,0],[.5,0,.5],[0,.5,.5]]]); w=np.array([1,2,3,4,5,6])/21

def scores(idx):
    z=x[list(idx)]; M=z.T@z/len(z)
    if np.linalg.matrix_rank(M)<3:return None
    inv=np.linalg.inv(M); pv=np.einsum('ij,jk,ik->i',x,inv,x)
    return np.array([np.linalg.det(M)**(1/3),np.trace(inv),pv.mean(),pv.max(),np.linalg.eigvalsh(M)[0],w@pv])
refs={}
for rep in (False,True):
    combos=list((it.combinations_with_replacement if rep else it.combinations)(range(6),4)); vals=np.array([v for c in combos if (v:=scores(c)) is not None]); signs=np.array([-1,1,1,1,-1,1]); best=np.min(vals*signs,axis=0)*signs
    refs[str(rep)]={'evaluated':len(combos),'full_rank':len(vals),'best':dict(zip(['D','A','I','G','E','I_weighted'],best.tolist()))}
    check('enumeration_count_'+str(rep),len(combos)==math.comb(9 if rep else 6,4),count=len(combos))
    # independently re-enumerate ordered designs; feasible support optimum must match
    ordered=it.product(range(6),repeat=4) if rep else it.permutations(range(6),4)
    vv=np.array([v for c in ordered if (v:=scores(c)) is not None]); ob=np.min(vv*signs,axis=0)*signs
    for k, nm in enumerate(['D','A','I','G','E','I_weighted']):check(f'{nm}_ordered_vs_unordered_{rep}',np.isclose(best[k],ob[k]),value=float(best[k]))
for q in range(2,6):
    xx=lattice(q,4)
    for model,p in [('linear',q),('quadratic',math.comb(q+1,2)),('special_cubic',q+math.comb(q,2)+math.comb(q,3)),('cubic',math.comb(q+2,3)),('special_quartic',q+math.comb(q,2)+3*math.comb(q,3)),('quartic',math.comb(q+3,4))]:
        a=basis(xx,model); check(f'{q}_{model}_rank',a.shape[1]==p and np.linalg.matrix_rank(a)==p,terms=p)
# Eq 2.13 contrast from supplied book; synthetic responses, not source data.
x0=np.vstack([np.eye(3),[[.5,.5,0],[.5,0,.5],[0,.5,.5]]]); y=np.array([5,7,9,8,9,10]); b=np.linalg.solve(basis(x0,'quadratic'),y); contrast=np.r_[y[:3],[4*y[3+k]-2*(y[i]+y[j]) for k,(i,j) in enumerate(it.combinations(range(3),2))]]
check('Cornell_eq_2_13_synthetic',np.allclose(b,contrast),coefficients=b.tolist())
# Eq 2.63 with three components: ten-point augmented centroid, rank 9.
a=np.vstack([x0,[1/3]*3,[[2/3,1/6,1/6],[1/6,2/3,1/6],[1/6,1/6,2/3]]]); check('Cornell_eq_2_63_rank',np.linalg.matrix_rank(basis(a,'special_quartic'))==9,rank=9)
# Linear/quadratic canonical and slack basis are equivalent subspaces.
z=lattice(3,4); slack=np.column_stack([np.ones(len(z)),z[:,:2],z[:,:2]**2,z[:,0]*z[:,1]]); can=basis(z,'quadratic'); check('slack_equivalence',np.linalg.matrix_rank(np.column_stack([can,slack]))==6)
out={'scope':'Independent Python reference, not R execution','checks':checks,'passed':sum(c['passed'] for c in checks),'references':refs,'R_status':'NOT_RUN'}
(root/'inst/metadata/optimal_basis_benchmark_03B_04A.json').write_text(json.dumps(out,indent=2)+'\n');print(json.dumps({'passed':out['passed'],'references':refs},indent=2))
