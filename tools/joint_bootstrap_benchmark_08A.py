"""Independent mathematical reference, not an execution of the R package."""
import json
from pathlib import Path
import numpy as np
rng=np.random.default_rng(8101)
X=np.repeat(np.eye(3), 5, axis=0)
e=np.tile(np.array([-2,-1,0,1,2])*.1,3)
y=X@np.array([2.,5.,3.])+e
Y=np.column_stack((y,2*y+1))
coef=np.linalg.lstsq(X,Y,rcond=None)[0]
F=X@coef; E=Y-F; cov=E.T@E/(len(X)-3)
val,vec=np.linalg.eigh(cov); root=np.diag(np.sqrt(np.maximum(val,0)))@vec.T
pool=E/np.sqrt(1-np.sum(np.linalg.qr(X)[0]**2,axis=1))[:,None]; pool-=pool.mean(axis=0)
G=np.array([(i/4,j/4,(4-i-j)/4) for i in range(5) for j in range(5-i)])
cost=G@np.array([1.,3.,2.]); fixed=np.array([.25,.5,.25]); checks={}
def check(name,value):
    checks[name]=bool(value)
check('residual_covariance_reference',np.allclose(cov,[[.025,.05],[.05,.1]]))
check('root_reproduces_covariance',np.allclose(root.T@root,cov))
check('candidate_sum',np.allclose(G.sum(axis=1),1))
check('pool_centering',np.allclose(pool.mean(axis=0),0))
check('pool_relationship',np.allclose(pool[:,1],2*pool[:,0]))
summary={}
for method in ['parametric','residual','pairs']:
    B=2000; fdraw=[]; pred=[]; opt=[]; no_feasible=0; failed=0; selected=[]
    for _ in range(B):
        ids=np.arange(len(X))
        if method=='parametric': yy=F+rng.normal(size=Y.shape)@root
        elif method=='residual': yy=F+pool[rng.integers(len(X),size=len(X))]
        else: ids=rng.integers(len(X),size=len(X)); yy=Y[ids]
        if np.linalg.matrix_rank(X[ids])<3: failed+=1;continue
        b=np.linalg.lstsq(X[ids],yy,rcond=None)[0]; fdraw.append(fixed@b)
        pp=G@b; pred.append(pp)
        # Reapply hard bounds independently each replicate, not original feasibility mask.
        feasible=np.flatnonzero((pp[:,0]>=3.1)&(pp[:,1]<=10.0))
        if len(feasible)==0: no_feasible+=1;continue
        j=feasible[np.argmin(cost[feasible])]; selected.append(j); opt.append(np.r_[G[j],pp[j],cost[j]])
    fdraw=np.array(fdraw); opt=np.array(opt)
    check(method+'_affine_response',np.allclose(fdraw[:,1],2*fdraw[:,0]+1,atol=1e-7))
    check(method+'_accounting',len(opt)+no_feasible+failed==B)
    check(method+'_bounds',np.all(opt[:,3]>=3.1)&np.all(opt[:,4]<=10))
    check(method+'_compositions',np.allclose(opt[:,:3].sum(axis=1),1))
    check(method+'_cost',np.allclose(opt[:,-1],opt[:,:3]@np.array([1.,3.,2.])))
    check(method+'_minimum_cost',all(np.isclose(cost[j],np.min(cost[np.flatnonzero((p[:,0]>=3.1)&(p[:,1]<=10))])) for j,p in zip(selected,[p for p in pred if np.any((p[:,0]>=3.1)&(p[:,1]<=10))])))
    summary[method]={'attempts':B,'feasible':len(opt),'no_feasible':no_feasible,'rank_failures':failed,'fixed_prediction_correlation':float(np.corrcoef(fdraw.T)[0,1]),'cost_quantiles':np.quantile(opt[:,-1],[.025,.5,.975]).tolist()}
check('unattainable_constraints',not np.any(G@coef[:,0]>=100))
# Correlated normal draws with a nonsingular target covariance.
Sigma=np.array([[1.,.7],[.7,1.]])
Z=rng.multivariate_normal([0,0],Sigma,size=100000)
check('parametric_nonsingular_covariance',np.max(np.abs(np.cov(Z.T)-Sigma))<.025)
result={'scope':'independent Python mathematical reference; R NOT_RUN','checks':checks,'passed':sum(checks.values()),'total':len(checks),'residual_covariance':cov.tolist(),'simulation':summary,'nonsingular_empirical_covariance':np.cov(Z.T).tolist()}
path=Path(__file__).resolve().parents[1]/'inst/metadata/joint_bootstrap_benchmark_08A.json';path.write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2));assert all(checks.values())
