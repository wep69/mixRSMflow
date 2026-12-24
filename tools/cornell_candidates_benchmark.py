#!/usr/bin/env python3
"""Independent integer-grid incidence benchmark, not R execution."""
import itertools as it, json
from pathlib import Path
import numpy as np
from fractions import Fraction

def rank(rows):
    a=[list(map(Fraction,r)) for r in rows]; k=0
    for j in range(len(a[0])):
        piv=next((i for i in range(k,len(a)) if a[i][j]),None)
        if piv is None: continue
        a[k],a[piv]=a[piv],a[k]; p=a[k][j]; a[k]=[v/p for v in a[k]]
        for i in range(k+1,len(a)):
            c=a[i][j]
            if c: a[i]=[x-c*y for x,y in zip(a[i],a[k])]
        k+=1
        if k==len(a): break
    return k

def incidence(lo,hi,groups):
    # Individual bounds, disjoint group sums and overall sum form a laminar
    # network constraint system; scaling by 20 gives integral vertices.
    q=len(lo); V=[]; S=[]; cache={}
    G=np.array([[int(i in g) for i in range(q)] for g,l,h in groups])
    A=np.vstack([np.eye(q,dtype=int),-np.eye(q,dtype=int),G,-G])
    b=np.r_[hi,-np.array(lo),[h for g,l,h in groups],[-l for g,l,h in groups]]
    for prefix in it.product(*(range(l,h+1) for l,h in zip(lo[:-1],hi[:-1]))):
        x=np.array((*prefix,20-sum(prefix)))
        if x[-1]<lo[-1] or x[-1]>hi[-1]: continue
        ax=A@x
        if np.any(ax>b): continue
        active=tuple(np.flatnonzero(ax==b))
        if active not in cache: cache[active]=rank([[1]*q]+A[list(active)].tolist())
        if cache[active]==q: V.append(x);S.append(active)
    supports=[frozenset(i for i,s in enumerate(S) if j in s) for j in range(len(b))]
    faces={frozenset(range(len(V)))}
    for s in supports: faces|={f&s for f in faces if f&s}
    counts={}
    for f in faces:
        X=np.array([V[i] for i in f]); d=rank((X-X[0]).tolist()); counts[d]=counts.get(d,0)+1
    return [counts.get(i,0) for i in range(q)]

cases=[]
for name,lo,hi,groups,expected in [
    ('Cornell_4.64',[1,3,4,2,1],[10,4,8,6,7],[((0,1),4,13),((3,4),3,10)],[23,47,34,10,1]),
    ('Cornell_4.65',[1,2,0,0,0,1,0],[6,8,4,5,6,4,5],[((0,1),3,12),((2,3),1,8),((4,5,6),1,9)],[172,567,685])]:
    obs=incidence(lo,hi,groups);cases.append(dict(id=name,counts=obs,book_counts=expected,match=obs[:len(expected)]==expected,euler=sum((-1)**i*v for i,v in enumerate(obs))))
    assert cases[-1]['euler']==1
assert cases[1]['counts'][:3]==[172,550,683]
rng=np.random.default_rng(23); B=rng.uniform(0,.763,10000); X=np.column_stack((np.full(len(B),.237),B,.763-B))
assert np.max(np.abs(X.sum(1)-1))<1e-12 and np.min(X)>=0
M=np.column_stack((X,X[:,0]*X[:,1],X[:,0]*X[:,2],X[:,1]*X[:,2])); r=np.linalg.matrix_rank(M)
assert r==3
out=dict(engine='Python exact rational rank, integer incidence; NumPy segment example',r_runtime='NOT_RUN',cases=cases,segment=dict(n=len(X),rank=int(r),p=6,mean_B=float(B.mean()),expected_mean_B=.763/2))
p=Path(__file__).resolve().parents[1]/'inst/metadata/cornell_candidates_benchmark.json';p.write_text(json.dumps(out,indent=2)+'\n');print(json.dumps(out,indent=2))
