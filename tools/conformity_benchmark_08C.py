"""Independent probability and finite-support reference; does not execute R."""
import json, math
from pathlib import Path
import numpy as np
from scipy.stats import norm
rng = np.random.default_rng(20261211)
N=200000
checks={}
def check(name, cond):
    checks[name]=bool(cond)
# Two means with correlated sampling errors; independent new unit noise.
rho=.7
S=np.array([[1.,rho],[rho,1.]])
V=.25*S
means=rng.multivariate_normal([0,0],V,N)
errors=rng.multivariate_normal([0,0],S,N)
future=means+errors
p_exact=.25+math.asin(rho)/(2*math.pi)
p_ind=.25
p_joint=float(np.mean(np.all(future>=0,axis=1)))
p_mean=float(np.mean(np.all(means>=0,axis=1)))
check('joint_future_matches_orthant',abs(p_joint-p_exact)<.004)
check('joint_mean_matches_orthant',abs(p_mean-p_exact)<.004)
check('dependence_not_product',abs(p_joint-p_ind)>.1)
check('future_marginal_1',abs(np.mean(future[:,0]>=0)-.5)<.004)
check('future_marginal_2',abs(np.mean(future[:,1]>=0)-.5)<.004)
check('joint_not_above_marginals',p_joint<=min(np.mean(future>=0,axis=0)))
check('predictive_variance_1',abs(np.var(future[:,0],ddof=1)-1.25)<.015)
check('predictive_covariance',abs(np.cov(future,rowvar=False)[0,1]-.875)<.015)
check('mean_variance',abs(np.var(means[:,0],ddof=1)-.25)<.005)
# Shifted mean, one-sided spec: predictive dispersion reduces conformity.
mu=1.; threshold=0.
pm=float(np.mean(means[:,0]+mu>=threshold)); pf=float(np.mean(future[:,0]+mu>=threshold))
exact_m=float(norm.cdf(2)); exact_f=float(norm.cdf(1/math.sqrt(1.25)))
check('shifted_mean_probability',abs(pm-exact_m)<.004)
check('shifted_future_probability',abs(pf-exact_f)<.004)
check('mean_future_distinct',pm>pf+.1)
# All successful refits, including no feasible optimum, contribute to denominator.
Y=np.array([[[2.,3.],[3.,2.],[1.,1.]],[[0.,0.],[0.,0.],[0.,0.]],[[2.,2.],[2.,2.],[1.,1.]],[[4.,4.],[3.,2.],[1.,1.]]])
pass_=np.all(Y>=2,axis=2); feasible=pass_.any(axis=1)
counts=pass_.sum(axis=0); costs=np.array([3.,2.,1.]); near=np.zeros(3); fronts=np.zeros(3)
for y, ok in zip(Y,pass_):
    ids=np.flatnonzero(ok)
    if len(ids):
        near[ids[costs[ids]-costs[ids].min()<=1]]+=1
        z=np.c_[y[ids],-costs[ids]]
        for i, v in enumerate(z):
            if not np.any(np.all(z>=v,axis=1)&np.any(z>v,axis=1)):
                fronts[ids[i]]+=1
p=counts/len(Y)
check('includes_no_feasible_refit',np.allclose(p,[.75,.75,0]))
check('near_membership',np.array_equal(near,[3,3,0]))
check('pareto_membership',np.array_equal(fronts,[2,3,0]))
check('conditional_denominator',np.allclose(fronts/feasible.sum(),[2/3,1,0]))
check('risk_choice',np.argmin(np.where(p>=.7,costs,np.inf))==1)
check('no_risk_choice',not np.any(p>=.9))
check('MCSE',math.isclose(math.sqrt(p[0]*(1-p[0])/4),math.sqrt(3)/8))
check('half_run',np.allclose(pass_[:2].mean(axis=0),[.5,.5,0]))
check('stability_subset',np.all(fronts<=counts) and np.all(near<=counts))
# Singular dependence: both outcomes perfectly correlated, not independent.
z=rng.standard_normal(N)
check('singular_dependence',np.array_equal((z>=0),np.all(np.c_[z,2*z]>=0,axis=1)))
result={'checks':checks,'passed':sum(checks.values()),'total':len(checks),'simulated_vectors':N,'rho':rho,'joint_exact':p_exact,'joint_future':p_joint,'joint_mean':p_mean,'independence_product':p_ind,'shifted_mean_exact':exact_m,'shifted_mean_simulated':pm,'shifted_future_exact':exact_f,'shifted_future_simulated':pf,'future_variance':float(np.var(future[:,0],ddof=1)),'future_covariance':float(np.cov(future,rowvar=False)[0,1]),'R_runtime':'NOT_RUN'}
print(json.dumps(result,indent=2))
assert all(checks.values()), [k for k,v in checks.items() if not v]
