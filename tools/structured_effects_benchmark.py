#!/usr/bin/env python3
"""Independent algebra/geometry references, not execution of R package."""
import itertools, json
from pathlib import Path
import numpy as np
from scipy.linalg import block_diag
checks={}
def check(name, actual, expected, tol=1e-9):
    ok=bool(np.allclose(actual,expected,atol=tol,rtol=tol)); checks[name]=ok
    if not ok: raise AssertionError(name)
# Cornell 7.9 eq 7.56: tensor of mixture basis and amount polynomial.
x=np.array([a for a in itertools.product(range(3),repeat=3) if sum(a)==2])/2
F=np.column_stack([x,x[:,0]*x[:,1],x[:,0]*x[:,2],x[:,1]*x[:,2]])
A=np.repeat([1.,2.,3.],len(x)); F=np.tile(F,(3,1)); X=np.column_stack([F,F*A[:,None],F*A[:,None]**2]); check('amount_tensor_rank',np.linalg.matrix_rank(X),18)
W=np.column_stack([F,A,A**2,F[:,:2]*A[:,None],F[:,3:]*A[:,None],F[:,:2]*A[:,None]**2,F[:,3:]*A[:,None]**2]); check('amount_equivalence_rank',np.linalg.matrix_rank(W),18); check('amount_same_span',np.linalg.matrix_rank(np.column_stack([W,X])),18)
xx=np.tile(x,(3,1)); check('amount_mass_balance',(xx*A[:,None]).sum(1),A)
y=xx@np.array([1,2,3])+xx[:,0]*xx[:,1]+A*xx[:,0]+A*A*xx[:,2]; b=np.linalg.lstsq(X,y,rcond=None)[0]; check('amount_exact_fit',X@b,y)
# Categorized mixtures: fixed first internal composition; rank deficit is intrinsic.
g=np.array([[.7*t,.3*t,(1-t)*p,(1-t)*(1-p)] for t in [.2,.5,.8] for p in [.2,.7]])
check('fixed_profile_ratio',g[:,0]/(g[:,0]+g[:,1]),.7); check('fixed_profile_sum',g.sum(1),1); check('fixed_profile_rank',np.linalg.matrix_rank(g),3)
# Cornell 5.9.2 example direction at (0.25,.70,.05), lower (.1,.5,0)
r=np.array([.25,.7,.05]); L=np.array([.1,.5,0]); beta=np.array([1.,2.,4.]); V=np.diag([.04,.09,.16]); results={}
for name,z in [('cox',r),('piepel',r-L)]:
    d=np.r_[1.,-z[1:]/z[1:].sum()]; check(name+'_sum',d.sum(),0);check(name+'_focal',d[0],1)
    check(name+'_ratio',(r[1:] if name=='cox' else (r-L)[1:])+0.02*d[1:],(z[1:].sum()-.02)*z[1:]/z[1:].sum())
    h=1e-4; check(name+'_slope',((r+h*d)@beta-(r-h*d)@beta)/(2*h),d@beta)
    c=.02*d; check(name+'_contrast_variance',c@V@c,.02**2*(d@V@d)); results[name]={'direction':d.tolist(),'slope':float(d@beta)}
# Independent split-plot layout and covariance matrix: 3 blocks, 2 hard levels,
# 2 independent whole plots per setting, 14 subplot units each.
blocks=np.repeat(np.arange(3),56); wp=np.repeat(np.arange(12),14); hard=np.repeat(np.tile(np.repeat([0,1],2),3),14)
check('split_plot_count',len(wp),168);check('whole_plot_count',len(np.unique(wp)),12)
check('whole_plot_sizes',np.bincount(wp),14);check('hard_level_constant',[len(np.unique(hard[wp==i])) for i in range(12)],1)
S=.25*(blocks[:,None]==blocks)+.64*(wp[:,None]==wp)+.16*np.eye(len(wp)); check('covariance_same_plot',S[0,1],.89);check('covariance_same_block',S[0,14],.25);check('covariance_other_block',S[0,56],0);check('covariance_diagonal',np.diag(S),1.05)
result={'status':'PASS','engine':'Python NumPy independent reference; R not executed','checks':checks,'passed':sum(checks.values()),'direction_example':results}
path=Path(__file__).resolve().parents[1]/'inst/metadata/structured_effects_benchmark_05B_06A.json';path.write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
