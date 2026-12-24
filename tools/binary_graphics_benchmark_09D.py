#!/usr/bin/env python3
"""Independent 09D numerical references, not execution of the R implementation."""
import json
from pathlib import Path
import numpy as np
from scipy.optimize import linprog
from scipy.stats import t
ROOT=Path(__file__).resolve().parents[1]
checks={}
def check(name, test):
    checks[name]=bool(test)
    assert test,name
# Independent feasible interval via LP, not active-set enumeration.
A=np.array([[1.,-1.]])
b=np.array([.4]); bounds=[(.1,.8),(.2,.9)]
def extrema(q,A,b,bounds,eq=None,rhs=None):
    c=np.eye(q)[0]; E=np.ones((1,q)); f=np.ones(1)
    if eq is not None: E=np.vstack([E,eq]); f=np.r_[f,rhs]
    r=[linprog(s*c,A_ub=A,b_ub=b,bounds=bounds,A_eq=E,b_eq=f,method='highs') for s in (1,-1)]
    assert all(v.success for v in r)
    return np.vstack([v.x for v in r])
V=extrema(2,A,b,bounds)
check('minimum_component_A',np.allclose(V[0],[.1,.9]))
check('maximum_component_A',np.allclose(V[1],[.7,.3]))
w=np.linspace(0,1,101); P=np.outer(1-w,V[0])+np.outer(w,V[1]); x=P[:,0]
check('closure',np.allclose(P.sum(1),1))
check('inequality',np.all(A@P.T<=b[:,None]+1e-12))
check('bounds',np.all(P>=np.array(bounds)[:,0]-1e-12) and np.all(P<=np.array(bounds)[:,1]+1e-12))
check('complement',np.allclose(P[:,1],1-x))
check('monotone',np.all(np.diff(x)>0))
# Compare canonical basis to ordinary polynomial fit, separate parameterizations.
z=np.repeat(np.linspace(.1,.7,7),2); y=2+8*z-6*z*z+np.tile([-.1,.1],7)
X=np.c_[z,1-z,z*(1-z)]; Z=np.c_[np.ones(len(z)),z,z*z]
G=np.c_[x,1-x,x*(1-x)]; H=np.c_[np.ones(len(x)),x,x*x]
def fit(M):
    beta=np.linalg.lstsq(M,y,rcond=None)[0]; e=y-M@beta; s2=e@e/(len(y)-M.shape[1]); return beta,s2,s2*np.linalg.inv(M.T@M)
beta,s2,C=fit(X); gamma,s22,W=fit(Z)
mu=G@beta; vm=np.einsum('ij,jk,ik->i',G,C,G); vm2=np.einsum('ij,jk,ik->i',H,W,H)
check('canonical_coefficients',np.allclose(beta,[4,2,6]))
check('polynomial_coefficients',np.allclose(gamma,[2,8,-6]))
check('predictions',np.allclose(mu,H@gamma))
check('analytic_curve',np.allclose(mu,2+8*x-6*x*x))
check('residual_variance',np.isclose(s2, .14/11) and np.isclose(s2,s22))
check('mean_variance',np.allclose(vm,vm2))
crit=t.ppf(.975,len(y)-3); ci=crit*np.sqrt(vm); pi=crit*np.sqrt(vm+s2)
check('mean_ci',np.allclose(ci,crit*np.sqrt(vm2)))
check('prediction_pi',np.allclose(pi,crit*np.sqrt(vm2+s22)))
check('prediction_wider',np.all(pi>ci))
# Contrast uncertainty computed in both bases, including correlated predictions.
D=G-np.outer(1-w,G[0])-np.outer(w,G[-1]); E=H-np.outer(1-w,H[0])-np.outer(w,H[-1]); dep=D@beta
vdep=np.einsum('ij,jk,ik->i',D,C,D)
check('additive_departure',np.allclose(dep,6*(x-.1)*(.7-x)))
check('additive_endpoints',np.allclose(dep[[0,-1]],0))
check('endpoint_variance_zero',np.allclose(vdep[[0,-1]],0))
check('contrast_covariance',np.allclose(vdep,np.einsum('ij,jk,ik->i',E,W,E)))
R=G-G[50]; er=R@beta; vr=np.einsum('ij,jk,ik->i',R,C,R)
check('reference_midpoint',np.isclose(x[50],.4) and np.isclose(er[50],0) and np.isclose(vr[50],0))
check('reference_analytic',np.allclose(er,mu-mu[50]))
# Rescaled original coordinates and refit, not just rescaled prediction axis.
X100=X*np.array([100,100,10000]); G100=G*np.array([100,100,10000]); b100,s100,C100=fit(X100)
check('percent_prediction',np.allclose(G100@b100,mu))
check('percent_variance',np.allclose(np.einsum('ij,jk,ik->i',G100,C100,G100),vm))
# Fixed third component; equality with three varying components; singleton.
V3=extrema(3,None,None,[(.1,.8),(.1,.8),(.2,.2)])
P3=np.outer(1-w,V3[0])+np.outer(w,V3[1]);
check('fixed_component',np.allclose(P3[:,2],.2))
check('remaining_total',np.allclose(P3[:,:2].sum(1),.8))
check('fixed_endpoints',np.allclose(V3,[[.1,.7,.2],[.7,.1,.2]]))
Veq=extrema(3,None,None,[(0,1)]*3,eq=[[1,-1,0]],rhs=[0]); Peq=np.outer(1-w,Veq[0])+np.outer(w,Veq[1])
check('general_line_equality',np.allclose(Peq[:,0],Peq[:,1]) and np.allclose(Peq.sum(1),1))
check('three_varying',np.all(np.ptp(Peq,axis=0)>0))
Vs=extrema(2,None,None,[(.4,.4),(.6,.6)])
check('singleton',np.allclose(Vs[0],Vs[1]))
# Test constant offset cancellation and observed matching mask.
check('offset_cancels',np.allclose((mu+.3)-((1-w)*(mu[0]+.3)+w*(mu[-1]+.3)),dep))
process=np.tile([10,20],7); offset=np.tile([0,.1],7)
check('matched_observations',np.sum((process==10)&(offset==0))==7)
result=dict(status='PASS',passed=sum(checks.values()),total=len(checks),checks=checks,r_runtime='NOT_RUN',reference=dict(lower_A=float(V[0,0]),upper_A=float(V[1,0]),midpoint_A=float(x[50]),midpoint_prediction=float(mu[50]),midpoint_mean_se=float(np.sqrt(vm[50])),midpoint_confidence=list(map(float,[mu[50]-ci[50],mu[50]+ci[50]])),midpoint_prediction_interval=list(map(float,[mu[50]-pi[50],mu[50]+pi[50]])),midpoint_additive_departure=float(dep[50]),midpoint_departure_se=float(np.sqrt(vdep[50])),residual_variance=float(s2),fixed_free_total=.8))
(ROOT/'inst/metadata/binary_graphics_benchmark_09D.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
