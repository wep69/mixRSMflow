#!/usr/bin/env python3
"""Independent mathematical reference, not execution of R package."""
import json
from pathlib import Path
import numpy as np
from scipy.optimize import linprog, minimize, minimize_scalar, brentq
results={}; checks={}
def check(name, cond):
    checks[name]=bool(cond)
    assert cond,name
# Cost LP in fraction coordinates, independent of the R chord algorithm.
c=np.array([1.,3.,4.]); b=np.array([4.,10.,7.]); expected=np.array([1/3,2/3,0.])
for total in (1,100):
    z=linprog(2*c/total,A_ub=[-b/total],b_ub=[-8.],A_eq=[np.ones(3)],b_eq=[total],bounds=[(0,total)]*3,method='highs')
    check(f'lp_success_T{total}',z.success)
    check(f'lp_composition_T{total}',np.allclose(z.x/total,expected,atol=1e-9))
    check(f'lp_cost_T{total}',np.isclose(z.fun,14/3))
    check(f'lp_response_T{total}',np.isclose(b@z.x/total,8))
    results[f'cost_T{total}']={'composition':z.x.tolist(),'cost':float(z.fun),'response':float(b@z.x/total)}
# Independent constrained nonlinear solver for the interior maximum.
t=np.array([.27,.31,.42]); w=np.array([1.,2.,3.]); f=lambda x: 10-np.sum(w*(x-t)**2)
grid=np.array([(i/20,j/20,(20-i-j)/20) for i in range(1,19) for j in range(1,20-i) if 1<=20-i-j<=18 and max(i,j)<=18]);
res=minimize(lambda x:-f(x),[.2,.4,.4],method='SLSQP',bounds=[(.05,.9)]*3,constraints=[{'type':'eq','fun':lambda x:sum(x)-1}],options={'ftol':1e-13,'maxiter':100})
check('quadratic_success',res.success); check('quadratic_location',np.allclose(res.x,t,atol=2e-6));check('quadratic_value',np.isclose(-res.fun,10));check('quadratic_improves_grid',-res.fun>=max(map(f,grid)))
results['interior_maximum']={'composition':res.x.tolist(),'response':-float(res.fun),'grid_best':float(max(map(f,grid)))}
# Boundary under additional restriction and fixed-component geometry.
z=linprog(-b,A_ub=[[0,1,0]],b_ub=[.45],A_eq=[[1,1,1],[1,0,0]],b_eq=[1,.2],bounds=[(0,1)]*3,method='highs')
check('fixed_success',z.success);check('fixed_composition',np.allclose(z.x,[.2,.45,.35]));check('fixed_response',np.isclose(b@z.x,7.75))
results['fixed_component']={'composition':z.x.tolist(),'response':float(b@z.x)}
# Feasible chord threshold root and interior optimization, independently computed.
origin=np.array([0.,1.,0.]); d=np.array([1.,-1.,0.]); root=brentq(lambda u:b@(origin+u*d)-8,0,1)
check('chord_root',np.isclose(root,1/3));check('chord_cost',np.isclose(c@(origin+root*d),7/3));check('chord_sum',np.isclose(sum(origin+root*d),1))
# exact target along same chord, minimization on the unconstrained simplex.
target=6.; r=minimize_scalar(lambda u:abs(b@(origin+u*d)-target),bounds=(0,1),method='bounded',options={'xatol':1e-13})
check('target',abs(b@(origin+r.x*d)-target)<1e-6)
check('minimum_at_vertex',np.isclose(min(b),4.))
# Positive amount scaling and monotonic threshold tradeoff.
z2=linprog(c,A_ub=[-b],b_ub=[-9],A_eq=[np.ones(3)],b_eq=[1],bounds=[(0,1)]*3,method='highs')
check('higher_threshold',z2.success and z2.fun>7/3);check('amount_scale',np.isclose(2*(c@expected),14/3))
results['higher_threshold']={'composition':z2.x.tolist(),'cost':float(z2.fun)}
out={'status':'PASS','independent_reference_only':True,'r_execution':'NOT_RUN','checks':checks,'passed':sum(checks.values()),'total':len(checks),'results':results}
path=Path(__file__).resolve().parents[1]/'inst/metadata/optimization_benchmark_07A.json';path.write_text(json.dumps(out,indent=2)+'\n');print(json.dumps(out,indent=2))
