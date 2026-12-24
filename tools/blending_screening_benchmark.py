#!/usr/bin/env python3
"""Independent references for 06C, not an execution of R package code."""
import json, itertools
from pathlib import Path
import numpy as np
from scipy import stats
R=Path(__file__).resolve().parents[1]
checks={}
def check(name,a,b,atol=1e-10):
    assert np.allclose(a,b,rtol=1e-9,atol=atol), (name,a,b)
    checks[name]=True

def basis(x,cubic=True):
    x=np.atleast_2d(x); a,b,c=x.T
    parts=[a,b,c,a*b,a*c,b*c]
    if cubic: parts.append(a*b*c)
    return np.column_stack(parts)
def contrasts(anchors,cubic=True):
    X=basis(anchors,cubic); rows=[]
    for ids in itertools.combinations(range(3),2):
        idx=list(ids); rows.append(basis(anchors[idx].mean(axis=0),cubic)[0]-X[idx].mean(axis=0))
    c=basis(anchors.mean(axis=0),cubic)[0]-X.mean(axis=0)
    return np.vstack([*rows,c,c-4/9*np.sum(rows,axis=0)])
A=np.eye(3); C=contrasts(A); b=np.array([2,3,5,8,-4,2,27])
check('Cornell fuel example midpoint departure',12-(13+7)/2,2)
check('Cornell fuel quadratic coefficient',4*(12-(13+7)/2),8)
check('pure anchor binary contrasts',C[:3]@b,[2,-1,.5])
check('ternary total',C[3]@b,5/3)
check('ternary additional',C[4]@b,1)
check('linear cancellation',C[:,:3],0)
check('ternary additional removes quadratic',C[4,:6],0)
check('quadratic restricted extra zero',contrasts(.1+.7*A,False)[4],0)
check('restricted binary scale',contrasts(.1+.7*A,False)[0]@np.array([1,2,3,4,0,0]),.49)
check('offset cancellation',np.mean([4,4])-4,0)
for q in (2,3,4,7):
    K=(q*np.eye(q)-np.ones((q,q)))/(q-1)
    check(f'Cornell contrast rank q={q}',np.linalg.matrix_rank(K),q-1)
    check(f'Cornell contrast sum q={q}',K.sum(axis=0),0)
    check(f'Cornell slope q={q}',K@np.arange(q),[i-np.mean(np.delete(np.arange(q),i)) for i in range(q)])
# Covariance and joint hypothesis with exact symmetric linear design.
X=np.repeat(A,4,axis=0); beta=np.array([2.,2.,5.]); V=np.linalg.inv(X.T@X)*.04
K=(3*A-1)/2; E=K@beta
check('linear slope',E,[-1.5,-1.5,3])
check('joint covariance rank',np.linalg.matrix_rank(K@V@K.T),2)
S=K[:2]@V@K[:2].T; F=E[:2]@np.linalg.solve(S,E[:2])/2
check('joint F invariant to independent row selection',F,E[1:]@np.linalg.solve(K[1:]@V@K[1:].T,E[1:])/2)
check('joint F exact reference',F,300)
# aggregation restrictions imply same prediction after redistribution
Cmerge=np.array([[1,-1,0,0,0,0],[0,0,0,1,0,0],[0,0,0,0,1,-1]])
bm=np.array([2.,2.,3.,0.,4.,4.])
check('aggregation rank',np.linalg.matrix_rank(Cmerge),3)
check('aggregation restrictions',Cmerge@bm,0)
check('aggregation invariance',basis([[.1,.6,.3],[.6,.1,.3]],False)@bm,[3.14,3.14])
# Path RMS under linear slope and uniform path: integration exact analytically.
t=np.linspace(-1/3,2/3,10001); rms=np.sqrt(np.trapezoid((t[:,None]*E)**2,t,axis=0)/(t[-1]-t[0]))
check('linear path RMS',rms,np.abs(E)/3,atol=1e-7)
check('relative importance',rms/rms.sum(),[.25,.25,.5])
# Shared coefficient covariance checked by deterministic matrix identity.
rng=np.random.default_rng(606); draws=rng.normal(size=(4000,7)); D=draws@C.T
check('shared contrast covariance',np.cov(D,rowvar=False),C@np.cov(draws,rowvar=False)@C.T)
# TOST, with a prespecified margin: zero effect supported with small SE but not large SE.
def tost(e,se,m,df): return max(stats.t.sf((e+m)/se,df),stats.t.cdf((e-m)/se,df))
assert tost(0,.01,.1,20)<.05; checks['TOST precise zero']=True
assert tost(0,1,.1,20)>.05; checks['TOST imprecise zero']=True
out={'status':'PASS','engine':'Python NumPy SciPy independent reference','n_checks':len(checks),'checks':checks,'examples':{'binary_departures':[2,-1,.5],'ternary_total':5/3,'ternary_additional':1,'linear_joint_F':float(F),'linear_relative_importance':(rms/rms.sum()).tolist()},'R_runtime':'NOT_RUN'}
(R/'inst/metadata/blending_screening_benchmark_06C.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps(out,indent=2))
