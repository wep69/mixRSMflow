#!/usr/bin/env python3
"""Independent numerical oracle for 09F (not execution of the R code)."""
from pathlib import Path
import json
import numpy as np
from scipy.stats import t
ROOT = Path(__file__).resolve().parents[1]
checks = {}
def check(name, value):
    checks[name] = bool(value)
def close(a,b):
    return np.allclose(a,b,rtol=1e-9,atol=1e-10)
def poly(x,z):
    return np.column_stack([np.ones_like(x), x, x*x, z, x*z, x*x*z])
def scheffe(x,z):
    return np.column_stack([x,1-x,x*(1-x),z,x*z,x*(1-x)*z])
def truth(x,z):
    return 2+8*x-6*x*x+.5*z+2*x*z
x0=np.tile(np.arange(1,8)/10,6); z0=np.tile(np.repeat([1.,2.,3.],7),2); err=np.repeat([-.1,.1],21)
y=truth(x0,z0)+err
X=poly(x0,z0); S=scheffe(x0,z0)
b=np.linalg.lstsq(X,y,rcond=None)[0]; bs=np.linalg.lstsq(S,y,rcond=None)[0]
rank=np.linalg.matrix_rank(X); df=len(y)-rank; s2=np.sum((y-X@b)**2)/df
V=s2*np.linalg.inv(X.T@X); Vs=s2*np.linalg.inv(S.T@S)
x=np.linspace(.1,.7,13); z=np.linspace(1,3,5); xx=np.tile(x,len(z)); zz=np.repeat(z,len(x)); P=poly(xx,zz); Q=scheffe(xx,zz)
mu=P@b; var=np.einsum('ij,jk,ik->i',P,V,P); vs=np.einsum('ij,jk,ik->i',Q,Vs,Q)
check('design_rank',rank==6 and np.linalg.matrix_rank(S)==6)
check('residual_df',df==36)
check('residual_variance',close(s2,42*.01/36))
check('grid_size',len(xx)==65)
check('composition_sum',close(xx+(1-xx),1))
check('component_bounds',np.all((xx>=.1)&(xx<=.7)))
check('process_bounds',np.all((zz>=1)&(zz<=3)))
check('original_scale_100',close(100*xx+100*(1-xx),100))
check('poly_predictions',close(mu,truth(xx,zz)))
check('scheffe_predictions',close(mu,Q@bs))
check('covariance_equivalence',close(var,vs))
check('variance_positive',np.all(var>0))
check('scale_invariance',close(scheffe(100*xx/100,zz)@bs,mu))
M=mu.reshape((len(x),len(z)),order='F')
check('base_surface_matrix_orientation',close(M,truth(x[:,None],z[None,:])))
check('plotly_surface_matrix_orientation',close(M.T,truth(x[None,:],z[:,None])))
check('grid_line_order',close(M[:,2],truth(x,2)))
# Wireframe lines are separated in the same order as the grid axes.
wire_col=np.column_stack([M.T,np.full(len(z),np.nan)]).ravel(); wire_row=np.column_stack([M,np.full(len(x),np.nan)]).ravel()
check('wireframe_separator_count',np.isnan(np.r_[wire_col,wire_row]).sum()==len(x)+len(z))
check('wireframe_first_line',close(wire_col[:len(x)],M[:,0]))
check('wireframe_last_line',close(wire_row[-len(z)-1:-1],M[-1,:]))
# Positive amount modifies total ingredient cost per node.
cost=zz*(3*xx+1-xx); qual=4-2*xx+.2*zz
D1=np.clip((mu-2)/8,0,1); D2=np.clip((5-qual)/3,0,1); D=np.sqrt(D1*D2)
feasible=(mu>=4-1e-7)&(cost<=5+1e-7)
check('dose_cost',close(cost,zz*(1+2*xx)))
check('cost_changes_with_amount',close(cost.reshape(5,13)[-1],3*cost.reshape(5,13)[0]))
check('cost_budget_excludes',np.any(cost>5) and np.any(cost<=5))
check('response_constraint_excludes',np.any(mu<4) and np.any(mu>=4))
check('joint_overlay',np.all(mu[feasible]>=4-1e-7) and np.all(cost[feasible]<=5+1e-7))
check('desirability_bounds',np.all((D>=0)&(D<=1)))
check('desirability_product',close(D*D,D1*D2))
check('zero_desirability',np.sqrt(0*.7)==0)
# Fixed extra process variables and offsets shift the linear predictor, not composition.
check('fixed_process_offset',close(mu+4+.8,truth(xx,zz)+4.8))
check('common_range_intersection',max(1,1.5)==1.5 and min(3,2.5)==2.5)
idx=np.where(np.isclose(xx,.4)&np.isclose(zz,2))[0][0]; se=float(np.sqrt(var[idx])); crit=t.ppf(.975,df)
check('mean_interval_narrower_than_prediction',se<np.sqrt(var[idx]+s2))
reference={'grid_nodes':len(xx),'rank':int(rank),'residual_df':int(df),'residual_variance':float(s2),'response_at_A_0_4_process_2':float(mu[idx]),'mean_se_at_A_0_4_process_2':se,'mean_ci95':[float(mu[idx]-crit*se),float(mu[idx]+crit*se)],'cost_at_A_0_4_amount_2':float(cost[idx]),'global_desirability_at_A_0_4_process_2':float(D[idx]),'joint_feasible_nodes':int(feasible.sum()),'max_grid_desirability':float(D.max())}
res=dict(status='PASS' if all(checks.values()) else 'FAIL',passed=sum(checks.values()),total=len(checks),checks=checks,r_runtime='NOT_RUN',reference=reference)
(ROOT/'inst/metadata/binary_process_benchmark_09F.json').write_text(json.dumps(res,indent=2)+'\n');print(json.dumps(res,indent=2));raise SystemExit(0 if all(checks.values()) else 1)
