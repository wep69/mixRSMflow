#!/usr/bin/env python3
"""Independent analytical and numerical reference cases, not R execution."""
from pathlib import Path
import json
import numpy as np
from scipy.optimize import brentq, minimize_scalar
ROOT=Path(__file__).resolve().parents[1]
checks={}
def check(name, ok): checks[name]=bool(ok)
x=np.linspace(.1,.7,61); X=np.column_stack((x,1-x))
y=2+8*x-6*x*x; z=1+3*x; cost=2*X@np.array([3,1]); ok=y>=3
check('sum',np.allclose(X.sum(1),1)); check('bounds',np.all((x>=.1)&(x<=.7)))
check('cost_formula',np.allclose(cost,2+4*x)); check('cost_percent',np.allclose(cost,2*(100*X)@np.array([3,1])/100))
root=(8-np.sqrt(40))/12; numeric=brentq(lambda t:2+8*t-6*t*t-3,.1,.7)
check('threshold_root',np.isclose(root,numeric)); check('economic_optimum',np.isclose(2+4*root,2+4*numeric))
mx=minimize_scalar(lambda t:-(2+8*t-6*t*t),bounds=(.1,.7),method='bounded').x
check('quadratic_optimum',np.isclose(mx,2/3)); check('grid_feasibility',np.array_equal(ok,x>=root))
# Joint restrictions on response, budget and desirability.
d1=np.clip((y-2)/3,0,1); d2=np.clip((4-z)/3,0,1); D=np.sqrt(d1*d2)
check('desirability_range',np.all((D>=0)&(D<=1))); check('geomean',np.allclose(D**2,d1*d2))
passmat=np.column_stack((ok,z<=2.8,cost<=4,D>=.3)); joint=passmat.all(1)
check('joint_overlay',np.array_equal(joint,ok&(z<=2.8)&(cost<=4)&(D>=.3)))
check('joint_implies_individual',np.all(passmat[joint])); check('some_pass_some_fail',joint.any() and (~joint).any())
# Finite dominance in all objectives. Reference via pairwise comparisons.
ids=np.flatnonzero(ok); Z=np.column_stack((y[ids],-z[ids],-cost[ids]))
front=np.array([not np.any(np.all(Z>=v,axis=1)&np.any(Z>v,axis=1)) for v in Z]);
# Because cost and z increase monotonically with A, only points beyond the maximum y are dominated.
ref=ids[x[ids]<=x[np.argmax(y)]+1e-12]
check('pareto_reference',np.array_equal(ids[front],ref)); check('pareto_feasible',np.all(ok[ids[front]]))
check('cost_addition_redundant',np.array_equal(front,np.array([not np.any(np.all(Z[:,:2]>=v[:2],axis=1)&np.any(Z[:,:2]>v[:2],axis=1)) for v in Z])))
# Original row identifiers must survive sorting and marginal join.
rng=np.random.default_rng(91); perm=rng.permutation(len(x)); ids0=np.arange(len(x)); joined=y[perm][np.argsort(x[perm])]
check('row_alignment',np.array_equal(joined,y)); p=rng.permutation(len(x)); lookup=dict(zip(ids0[p],D[p])); check('marginal_id_join',np.allclose([lookup[i] for i in ids0],D))
# Discrete optimum draws: retain atoms and denominator for unsuccessful attempts.
draws=np.array([.1,.7,.7,.4,np.nan,.1,np.nan,.5]); v=draws[np.isfinite(draws)]
check('finite_draws',len(v)==6); check('boundary_count',np.sum(np.isclose(v,.1)|np.isclose(v,.7))==4)
check('ecdf_lower_atom',np.mean(v<=.1)==2/6); check('ecdf_upper_atom',np.mean(v<=.7)==1)
check('attempted_selection',np.isclose(len(v)/len(draws),.75)); check('conditional_selection',np.isclose(np.sum(v==.7)/len(v),1/3))
# Mean and future probability are different estimands. Common seed used only for reference.
from scipy.stats import norm
pm=norm.sf((3-3.4)/.2); pf=norm.sf((3-3.4)/np.sqrt(.2**2+.5**2)); check('mean_future_distinct',pm>pf)
check('probability_range',0<=pf<=pm<=1)
res=dict(status='PASS' if all(checks.values()) else 'FAIL',passed=sum(checks.values()),total=len(checks),checks=checks,r_runtime='NOT_RUN',reference=dict(minimum_cost_composition_A=root,minimum_cost=2+4*root,quadratic_maximum_A=2/3,quadratic_maximum_response=2+8*(2/3)-6*(2/3)**2,grid_candidates=len(x),joint_feasible=int(joint.sum()),pareto_candidates=int(front.sum()),finite_optima=len(v),boundary_optima=4,attempted_optima=len(draws),mean_probability=float(pm),future_probability=float(pf)))
(ROOT/'inst/metadata/binary_decision_benchmark_09E.json').write_text(json.dumps(res,indent=2)+'\n'); print(json.dumps(res,indent=2)); raise SystemExit(0 if all(checks.values()) else 1)
