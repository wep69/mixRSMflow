#!/usr/bin/env python3
"""Independent NumPy/SciPy geometry references; does not run package R code."""
from pathlib import Path
from itertools import combinations
import json
import numpy as np
from scipy.spatial import ConvexHull
ROOT=Path(__file__).resolve().parents[1]
V=np.array([[0,0,0],[1,0,0],[.5,np.sqrt(3)/2,0],[.5,np.sqrt(3)/6,np.sqrt(2/3)]])
checks={}; rows=[]
def check(k,v):
    checks[k]=bool(v)
    assert v,k
def vertices(lo,hi):
    H=np.r_[np.eye(4),-np.eye(4)]; b=np.r_[hi,-np.array(lo)]
    points=[]
    for ids in combinations(range(8),3):
        G=np.r_[np.ones((1,4)),H[list(ids)]]
        if abs(np.linalg.det(G))<1e-12: continue
        x=np.linalg.solve(G,np.r_[1,b[list(ids)]])
        if np.all(H@x<=b+1e-10): points.append(x)
    return np.unique(np.round(points,12),axis=0)
def refine(T):
    a,b,c,d=T; ab=(a+b)/2;ac=(a+c)/2;ad=(a+d)/2;bc=(b+c)/2;bd=(b+d)/2;cd=(c+d)/2
    return np.array([[a,ab,ac,ad],[b,ab,bc,bd],[c,ac,bc,cd],[d,ad,bd,cd],[ab,cd,ac,ad],[ab,cd,ad,bd],[ab,cd,bd,bc],[ab,cd,bc,ac]])
def volumes(t):
    p=t@V
    return abs(np.linalg.det(p[:,1:]-p[:,[0]]))/6
def level_triangles(T,level):
    points=[]; vals=T[:,3]
    for i,j in combinations(range(4),2):
        if (vals[i]-level)*(vals[j]-level)<0:
            points.append(T[i]+(level-vals[i])/(vals[j]-vals[i])*(T[j]-T[i]))
    points.extend(T[vals==level]); P=np.unique(np.round(points,13),axis=0) if len(points) else np.empty((0,4))
    if len(P)<3: return []
    xyz=P@V; u,s,vt=np.linalg.svd(xyz-xyz.mean(0),full_matrices=False)
    if s[1]<1e-12: return []
    ids=ConvexHull((xyz-xyz.mean(0))@vt[:2].T).vertices
    return [P[[ids[0],ids[i],ids[i+1]]] for i in range(1,len(ids)-1)]
check('regular_edges',np.allclose([np.linalg.norm(V[i]-V[j]) for i,j in combinations(range(4),2)],1))
for name,lo,hi,lev in [('simplex',np.zeros(4),np.ones(4),.37),('lower_bounds',np.full(4,.1),np.ones(4),.35),('general_box',np.array([.05,.1,.1,.1]),np.array([.55,.5,.6,.65]),.31)]:
    X=vertices(lo,hi); hull=ConvexHull(X@V); cells=np.array([np.vstack([X.mean(0),X[ids]]) for ids in hull.simplices]); n0=len(cells)
    for depth in range(3):
        if depth: cells=np.concatenate([refine(t) for t in cells])
        vol=volumes(cells)
        check(f'{name}_{depth}_volume',np.isclose(vol.sum(),hull.volume,rtol=1e-10))
        check(f'{name}_{depth}_positive',np.all(vol>0))
        check(f'{name}_{depth}_count',len(cells)==n0*8**depth)
        check(f'{name}_{depth}_feasible',np.allclose(cells.sum(-1),1) and np.all(cells>=lo-1e-10) and np.all(cells<=hi+1e-10))
    triangles=np.array([p for t in cells for p in level_triangles(t,lev)])
    xyz=triangles@V
    area=np.linalg.norm(np.cross(xyz[:,1]-xyz[:,0],xyz[:,2]-xyz[:,0]),axis=1).sum()/2
    check(f'{name}_iso_level',np.allclose(triangles[:,:,3],lev))
    check(f'{name}_iso_feasible',np.allclose(triangles.sum(-1),1) and np.all(triangles>=lo-1e-10) and np.all(triangles<=hi+1e-10))
    if name!='general_box':
        expected=np.sqrt(3)/4*(1-lev-lo[:3].sum())**2
        check(f'{name}_iso_area',np.isclose(area,expected,rtol=1e-9))
    else:
        # Independent planar polygon intersection: enumerate edges of the hull.
        P=[]
        for ids in hull.simplices:
            for i,j in combinations(ids,2):
                a,b=X[i],X[j]
                if (a[3]-lev)*(b[3]-lev)<0: P.append(a+(lev-a[3])/(b[3]-a[3])*(b-a))
        P=np.unique(np.round(P,12),axis=0)@V
        expected=ConvexHull(P[:,:2]).volume
        check(f'{name}_iso_area',np.isclose(area,expected,rtol=1e-9))
    rows.append(dict(region=name,vertices=len(X),tetrahedra_depth2=len(cells),volume=hull.volume,iso_level=lev,iso_area=area,reference_area=expected))
result=dict(status='PASS',checks=checks,results=rows,scope='Independent geometric Python references, not R runtime.')
(ROOT/'inst/metadata/spatial_graphics_benchmark_09B.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
