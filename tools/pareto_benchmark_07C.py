#!/usr/bin/env python3
"""Independent finite-support numerical reference, not execution of R code."""
from pathlib import Path
import json
import numpy as np
rng=np.random.default_rng(1707)
checks={}
def check(name,actual,expected):
    checks[name]=bool(np.allclose(actual,expected,rtol=1e-10,atol=1e-10))
def brute(z):
    return np.where(~np.any(np.all(z[:,None,:]>=z[None,:,:],axis=2)&np.any(z[:,None,:]>z[None,:,:],axis=2),axis=0))[0]
def lex(z):
    ordered=sorted(range(len(z)),key=lambda i: tuple(-z[i]))
    front=[]
    for i in ordered:
        if not any(np.all(z[j]>=z[i]) and np.any(z[j]>z[i]) for j in front): front.append(i)
    return np.array(sorted(front),dtype=int)
for m in range(2,7):
    for k in range(4):
        z=rng.integers(0,5,(40,m)); check(f'front_{m}_{k}',lex(z),brute(z))
z=np.array([[10,-9,-6],[7,-5,-4],[4,-2,-2],[7,-5,-4],[5,-8,-5]])
front=brute(z); check('fixture_front',front,[0,1,2,3]); u=(z-z.min(0))/np.ptp(z,axis=0)
w=np.ones(3)/3; loss=(1-u)@w; dist=np.sqrt((1-u)**2@w); dp=np.linalg.norm((1-u)*w,axis=1); dm=np.linalg.norm(u*w,axis=1); topsis=dm/(dp+dm)
check('loss_midpoint',loss[1],(0.5+3/7+0.5)/3)
check('ideal_midpoint',dist[1],np.sqrt((.25+(3/7)**2+.25)/3))
check('topsis_midpoint',topsis[1],np.sqrt(.25+(4/7)**2+.25)/(np.sqrt(.25+(3/7)**2+.25)+np.sqrt(.25+(4/7)**2+.25)))
check('loss_best',np.where(np.isclose(loss,loss.min()))[0],[2])
check('ideal_best',np.where(np.isclose(dist,dist.min()))[0],[1,3])
check('topsis_best',np.where(np.isclose(topsis,topsis.max()))[0],[2])
ix=np.where(z[:,2]>=-4)[0]; check('epsilon_best',ix[z[ix,0]==max(z[ix,0])],[1,3]); check('epsilon_empty',sum(z[:,0]>=100),0)
for name,ww,expected in [('quality',[.98,.01,.01],0),('cost',[.01,.01,.98],2)]:
    check('sensitivity_'+name,np.argmin((1-u)@ww),expected)
z2=z*np.array([10,2,100])+[4,9,-5]; check('range_unit_invariance',(z2-z2.min(0))/np.ptp(z2,axis=0),u)
check('target_front',brute(np.column_stack((-abs(z[:,0]-7),z[:,1]))),[1,2,3])
report={'status':'PASS' if all(checks.values()) else 'FAIL','checks':checks,'passed':sum(checks.values()),'total':len(checks),'R_runtime':'NOT_RUN','fixture':{'loss':loss.tolist(),'ideal_distance':dist.tolist(),'topsis':topsis.tolist()}}
p=Path(__file__).resolve().parents[1]/'inst/metadata/pareto_benchmark_07C.json'; p.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2)); assert all(checks.values())
