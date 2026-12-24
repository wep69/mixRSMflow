#!/usr/bin/env python3
"""Independent Python geometry check, not execution of the R package."""
from itertools import combinations, product
from math import comb
from pathlib import Path
import numpy as np
import json

def geometry(lo, hi, extra=(), rhs=()):
    lo,hi=np.array(lo),np.array(hi); q=len(lo)
    A=np.vstack([np.eye(q),-np.eye(q),np.array(extra).reshape(-1,q)])
    b=np.r_[hi,-lo,rhs]; V=[]
    for ids in combinations(range(len(b)),q-1):
        M=np.vstack([np.ones(q),A[list(ids)]])
        if np.linalg.matrix_rank(M)<q: continue
        x=np.linalg.solve(M,np.r_[1,b[list(ids)]])
        if np.all(A@x<=b+1e-9) and not any(np.max(abs(x-v))<1e-9 for v in V): V.append(x)
    V=np.array(V); active=np.abs(A@V.T-b[:,None])<1e-9
    edges=[(i,j) for i,j in combinations(range(len(V)),2) if np.linalg.matrix_rank(np.vstack([np.ones(q),A[active[:,i]&active[:,j]]]))==q-1]
    return V,edges

cases=[]
for q in range(3,7):
    for m in range(1,5):
        n=sum(sum(z)==m for z in product(range(m+1),repeat=q)); assert n==comb(q+m-1,m)
        cases.append(dict(id=f'lattice_{q}_{m}',observed=n,expected=comb(q+m-1,m)))
for name,lo,hi,A,b,expected in [
    ('Cornell_4.10',np.array([.8,.3,.1,.2])/2.4,np.array([1.6,.7,.5,.6])/2.4,[],[],(12,18)),
    ('fixed_component',[.2,0,0],[.2,1,1],[],[],(2,1)),
    ('Cornell_4.11_A',[.2,.1,.1,.15],[1,1,.2,.35],[],[],(8,12)),
    ('Cornell_4.11_B',[.2,.1,.1,.15],[1,1,.2,.35],[[0,0,1,1],[0,0,-1,-1]],[.45,-.25],(8,12))]:
    V,E=geometry(lo,hi,A,b); observed=(len(V),len(E)); assert observed==expected,(name,observed,expected)
    cases.append(dict(id=name,observed=observed,expected=expected))
result=dict(status='PASS',engine='Python/NumPy independent reference',r_runtime='NOT_RUN',cases=cases)
path=Path(__file__).resolve().parents[1]/'inst/metadata/cornell_geometry_benchmark.json'
path.write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2))
