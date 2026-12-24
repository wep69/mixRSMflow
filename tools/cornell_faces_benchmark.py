#!/usr/bin/env python3
"""Independent NumPy calculation; does not execute R."""
import itertools as it, numpy as np, json
from pathlib import Path

def geometry(lo,hi,extra=(),rhs=()):
    q=len(lo); A=np.vstack([np.eye(q),-np.eye(q),np.array(extra).reshape(-1,q)])
    b=np.r_[hi,-np.array(lo),rhs]; V={}
    for ids in it.combinations(range(len(b)),q-1):
        M=np.vstack([np.ones(q),A[list(ids)]])
        try: x=np.linalg.solve(M,np.r_[1,b[list(ids)]])
        except np.linalg.LinAlgError: continue
        if np.max(A@x-b)<1e-9: V[tuple(np.round(x,10))]=x
    X=np.array(list(V.values())); n=len(X)
    supports={frozenset(np.flatnonzero(row)) for row in abs(A@X.T-b[:,None])<1e-9}
    faces={frozenset(range(n))}
    # Successive intersections, independent of the R queue implementation.
    for s in supports:
        faces |= {f&s for f in faces if f&s}
    counts={}
    for f in faces:
        x=X[list(f)]; d=int(np.linalg.matrix_rank(x-x[0],tol=1e-8)); counts[d]=counts.get(d,0)+1
    # Cross-check edges through active-normal rank, independent of face sets.
    active = abs(A@X.T-b[:,None]) < 1e-9
    edges = sum(np.linalg.matrix_rank(np.vstack([np.ones(q), A[active[:,i]&active[:,j]]]), tol=1e-8)==q-1 for i,j in it.combinations(range(n),2))
    assert edges == counts.get(1,0), (edges,counts)
    return [counts.get(d,0) for d in range(3)]
A=np.array([[1,1,0,0,0,0,0],[0,0,1,1,0,0,0],[0,0,0,0,1,1,1]])
cases=[]
for name,lo,hi,a,b,expected in [
 ('Cornell_4.65', [.05,.1,0,0,0,.05,0],[.3,.4,.2,.25,.3,.2,.25],np.vstack([A,-A]),[.6,.4,.45,-.15,-.05,-.05],[172,567,685]),
 ('Cornell_p188_example4',[.50,.20,.015,.007,.002,.001,.008,.019],[.748,.4,.045,.021,.006,.002,.012,.025],[],[],[156,555,833]),
 ('tetrahedron',[0]*4,[1]*4,[],[],[4,6,4]),
 ('fixed_component',[.2,0,0],[.2,1,1],[],[],[2,1,0]),
 ('singleton',[.2,.3,.5],[.2,.3,.5],[],[],[1,0,0])]:
    obs=geometry(lo,hi,a,b)
    cases.append(dict(id=name,observed=obs,expected=expected,status="MATCH" if obs==expected else "DISCREPANCY"))
    if not name.startswith("Cornell"): assert obs==expected,(name,obs,expected)
Z=np.array([[.75,.125,.125],[.125,.75,.125],[.125,.125,.75],[.5,.5,0],[.5,0,.5],[0,.5,.5]])
X= np.zeros_like(Z); X[:,:2]=[.1,.2]+Z[:,:2]/.75*np.array([.5,.6]); X[:,2]=1-X[:,:2].sum(1)
valid=(X[:,2]>=-1e-10)&(X[:,2]<=.7+1e-10)
assert valid.tolist()==[True,True,True,False,True,True]
assert np.allclose(X[5],[.1,.6,.3]); assert np.allclose(X[0],[.6,.3,.1]); assert X[3,2]<0
cases.append(dict(id='Cornell_table_4.13',feasible=valid.tolist(),row6=X[5].tolist(),row4='undefined residual ratio; book manually adjusts',printed_row6_sum=.46))
result=dict(status='REVIEW_REQUIRED' if any(c.get('status')=='DISCREPANCY' for c in cases) else 'PASS',engine='Python/NumPy independent calculation',r_runtime='NOT_RUN',cases=cases)
p=Path(__file__).resolve().parents[1]/'inst/metadata/cornell_faces_benchmark.json';p.write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2))
