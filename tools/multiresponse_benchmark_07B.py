#!/usr/bin/env python3
"""Independent numerical references, not an execution of the R implementation."""
import json
from pathlib import Path
import numpy as np
from scipy.optimize import minimize_scalar, linprog, minimize
checks={}
def check(k,a,b,tol=1e-7):
    checks[k]=bool(np.allclose(a,b,rtol=0,atol=tol))
def d(y,goal,lo=0.,hi=1.,target=.5,w=1.,wl=1.,wh=1.):
    y=np.asarray(y)
    if goal=='max': return np.clip((y-lo)/(hi-lo),0,1)**w
    if goal=='min': return np.clip((hi-y)/(hi-lo),0,1)**w
    return np.minimum(np.clip((y-lo)/(target-lo),0,1)**wl,np.clip((hi-y)/(hi-target),0,1)**wh)
y=[-1,0,.25,.5,.75,1,2]
check('asymmetric_target',d(y,'target',wl=2,wh=.5),[0,0,.25,1,np.sqrt(.5),0,0])
check('maximize_clip',d(y,'max',w=.5),[0,0,.5,np.sqrt(.5),np.sqrt(.75),1,1])
check('minimize_clip',d(y,'min',w=.5),[1,1,np.sqrt(.75),np.sqrt(.5),.5,0,0])
for weights in [(1,1),(2,1),(1,4),(5,3)]:
    a,b=np.array(weights)/sum(weights)
    fun=lambda x:x**a*(1-x)**b
    op=minimize_scalar(lambda x:-fun(x),bounds=(0,1),method='bounded',options={'xatol':1e-13})
    check(f'location_{weights}',op.x,a,1e-6)
    check(f'objective_{weights}',-op.fun,fun(a),1e-10)
    check(f'zero_veto_{weights}',[fun(0),fun(1)],[0,0])
for T in (1,100):
    lp=linprog(2*np.array([3,2,1])/T,A_ub=[[-1,0,0],[0,-1,0]],b_ub=[-.2*T,-.3*T],A_eq=[[1,1,1]],b_eq=[T],bounds=[(0,T)]*3,method='highs')
    checks[f'lp_success_{T}']=bool(lp.success)
    check(f'lp_composition_{T}',lp.x/T,[.2,.3,.5]);check(f'lp_cost_{T}',lp.fun,3.4)
# Budget-constrained optimum for equal importances; 2A+B<=1.5, A+B<=1.
# With budget=2.0, 2A+B<=1; product maximum at A=.25 B=.5.
res=minimize(lambda x:-x[0]*x[1],[.2,.4],bounds=[(0,1)]*2,constraints=[{'type':'ineq','fun':lambda x:1-x.sum()},{'type':'ineq','fun':lambda x:1-2*x[0]-x[1]}],method='SLSQP',options={'ftol':1e-13})
checks['budget_success']=bool(res.success)
check('budget_composition',res.x,[.25,.5],1e-6);check('budget_desirability',np.sqrt(-res.fun),np.sqrt(.125),1e-8)
X=np.array([[.2,.3,.5],[.1,.5,.4],[.4,.1,.5],[0.,.5,.5]])
pass1=X[:,0]>=.2;pass2=X[:,1]>=.3;feasible=pass1&pass2
check('overlay_intersection',feasible,[True,False,False,False])
check('scale_invariance',d(np.array(y)*10,'target',0,10,5,wl=2,wh=.5),d(y,'target',wl=2,wh=.5))
report={'status':'PASS' if all(checks.values()) else 'FAIL','independent_reference_only':True,'r_execution':'NOT_RUN','checks':checks,'results':{'weighted_optimum':[2/3,1/3,0],'weighted_desirability':(2/3)**(2/3)*(1/3)**(1/3),'cost_optimum':[.2,.3,.5],'cost':3.4,'budget_optimum':[.25,.5,.25],'budget_desirability':float(np.sqrt(.125))}}
path=Path(__file__).resolve().parents[1]/'inst/metadata/multiresponse_benchmark_07B.json'
path.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2));assert all(checks.values())
