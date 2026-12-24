"""Independent reference calculations, not execution of the R table API."""
import json
from pathlib import Path
import numpy as np
from scipy.linalg import solve_triangular
from scipy.stats import t, norm
root=Path(__file__).resolve().parents[1]; checks={}
def check(name,a,b,atol=1e-10):
    checks[name]=bool(np.allclose(a,b,atol=atol,rtol=1e-10,equal_nan=True))
# Known covariance GLS and alternative whitened calculation.
x=np.tile([0,.25,.5,.75,1.],3); X=np.c_[x,1-x]; n,p=X.shape
y=X@np.array([3.,5.])+np.tile([.1,-.2,0,.3,-.1],3)+np.repeat([-.3,.1,.2],5)
V=.3*np.eye(n)+.4*np.kron(np.eye(3),np.ones((5,5)))
W=np.linalg.inv(V); L=np.linalg.cholesky(V); Z=solve_triangular(L,X,lower=True); u=solve_triangular(L,y,lower=True)
b=np.linalg.solve(X.T@W@X,X.T@W@y); C=np.linalg.inv(X.T@W@X); se=np.sqrt(np.diag(C)); q=t.ppf(.975,n-p)
check('gls_whitening',b,np.linalg.lstsq(Z,u,rcond=None)[0]); check('gls_covariance',C,np.linalg.inv(Z.T@Z)); check('gls_score',X.T@W@(y-X@b),np.zeros(p)); check('t_midpoint',(b+q*se+b-q*se)/2,b); check('t_width',(b+q*se)-(b-q*se),2*q*se)
check('wald_width',(b+norm.ppf(.975)*se)-(b-norm.ppf(.975)*se),2*norm.ppf(.975)*se)
check('variance_components_total',V.diagonal(),np.full(n,.7)); check('within_cluster_covariance',V[0,1],.4); check('between_cluster_covariance',V[0,5],0)
# attempted vs accepted vs feasible denominators and Monte Carlo precision
B,accepted,feasible=100,85,60; counts=np.array([40,20,0]); rates=counts/B; cond=counts/feasible
check('selection_attempted_sum',rates.sum(),.6); check('selection_conditional_sum',cond.sum(),1); check('feasible_given_refit',feasible/accepted,12/17); check('failed',B-accepted,15); check('mcse',np.sqrt(.6*.4/100),.04898979485566356); check('zero_count',rates[-1],0)
# weighted desirability, cost, finite Pareto ties
D=np.array([.8,.5]); w=np.array([2.,1.])/3; overall=np.exp(w@np.log(D)); check('weighted_desirability',overall,(.8**2*.5)**(1/3)); check('cost',2*np.array([.4,.6])@np.array([1.,3.]),4.4)
U=np.array([[1.,4.],[2.,3.],[2.,3.],[1.,2.],[4.,1.]])
nd=np.array([not np.any(np.all(U>=r,axis=1)&np.any(U>r,axis=1)) for r in U]); check('pareto_ties',nd,[True,True,True,False,True])
# mean vs future Gaussian conformity, explicit conditional interval reference
check('mean_conformity',norm.cdf(2),.9772498680518208); check('future_conformity',norm.cdf(2/np.sqrt(5)),.8144533152386513)
check('marginal_quantiles',np.quantile([0,.25,.5,.75,1],[.025,.975]),[.025,.975])
result={'status':'PASS' if all(checks.values()) else 'FAIL','passed':sum(checks.values()),'total':len(checks),'checks':checks,'r_runtime':'NOT_RUN','gls_known_covariance':{'coefficients':b.tolist(),'std_error':se.tolist(),'df':n-p},'denominators':{'attempted':B,'accepted':accepted,'feasible':feasible},'weighted_desirability':float(overall)}
(root/'inst/metadata/decision_tables_benchmark_10B.json').write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2)); raise SystemExit(0 if all(checks.values()) else 1)
