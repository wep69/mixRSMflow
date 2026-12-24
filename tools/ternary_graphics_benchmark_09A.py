#!/usr/bin/env python3
"""Independent geometric references for 09A; not execution of R code."""
import json, itertools
from pathlib import Path
import numpy as np
from scipy.spatial import ConvexHull
from shapely.geometry import Polygon
from shapely.ops import unary_union
ROOT=Path(__file__).resolve().parents[1]
checks={}; details=[]
def check(name, ok):
    checks[name]=bool(ok)
    assert ok, name

def nodes_faces(V,n):
    # independent construction using integer triplets and triangle adjacency
    p=[]; f=[]; ctr=V.mean(axis=0)
    for a,b in zip(V,np.roll(V,-1,axis=0)):
        ids={}
        for i in range(n+1):
            for j in range(n-i+1):
                ids[i,j]=len(p); p.append((ctr*(n-i-j)+i*a+j*b)/n)
        for i,j in ids:
            if (i+1,j) in ids and (i,j+1) in ids:
                f.append([ids[i,j],ids[i+1,j],ids[i,j+1]])
                if (i+1,j+1) in ids:
                    f.append([ids[i+1,j],ids[i+1,j+1],ids[i,j+1]])
    return np.array(p),np.array(f)

def vertices(lo,hi,A,b):
    H=np.vstack([np.eye(3),-np.eye(3),A]); rhs=np.r_[hi,-np.array(lo),b]
    V=[]
    for ii in itertools.combinations(range(len(rhs)),2):
        G=np.vstack([np.ones(3),H[list(ii)]])
        if abs(np.linalg.det(G))<1e-10: continue
        x=np.linalg.solve(G,np.r_[1,rhs[list(ii)]])
        if np.all(H@x<=rhs+1e-10): V.append(x)
    V=np.unique(np.round(V,12),axis=0)
    return V[ConvexHull(xy(V)).vertices],H,rhs

def xy(X): return X[:,[1,2]]@np.array([[1,0],[.5,np.sqrt(3)/2]])
for name,lo,hi,A,b in [('full',[0,0,0],[1,1,1],np.empty((0,3)),[]),('restricted',[.12,.1,.2],[.65,.6,.7],[[1,-1,0]],[.25]),('narrow',[.21,.31,.46],[.23,.33,.48],np.empty((0,3)),[])]:
    V,H,rhs=vertices(lo,hi,A,b)
    boundary=Polygon(xy(V)); n=5; P,F=nodes_faces(V,n); Q=xy(P)
    cells=[Polygon(Q[f]) for f in F]
    check(name+'_count',len(F)==len(V)*n*n)
    check(name+'_sum',np.allclose(P.sum(axis=1),1,atol=1e-12))
    check(name+'_feasible',np.all(H@P.T<=rhs[:,None]+1e-10))
    check(name+'_positive_areas',min(c.area for c in cells)>0)
    check(name+'_area',abs(sum(c.area for c in cells)-boundary.area)<1e-12)
    check(name+'_union',unary_union(cells).symmetric_difference(boundary).area<1e-12)
    # affine field z=2+x-y; reference band areas via independent geometric clipping
    z=2+Q[:,0]-Q[:,1]; cuts=np.linspace(z.min(),z.max(),7)
    from shapely.geometry import LineString
    from shapely.ops import split
    def strip(lo,hi):
        # polygon in coordinates u=x-y, v=x+y, inverse affine map
        uv=np.array([[lo-2,-10],[hi-2,-10],[hi-2,10],[lo-2,10]])
        return Polygon(np.c_[(uv[:,0]+uv[:,1])/2,(uv[:,1]-uv[:,0])/2])
    band_areas=[sum(c.intersection(strip(a,b)).area for c in cells) for a,b in zip(cuts[:-1],cuts[1:])]
    check(name+'_band_partition',abs(sum(band_areas)-boundary.area)<1e-12)
    check(name+'_band_reference',np.allclose(band_areas,[boundary.intersection(strip(a,b)).area for a,b in zip(cuts[:-1],cuts[1:])],atol=1e-12))
    details.append(dict(region=name,vertices=len(V),triangles=len(F),area=boundary.area,band_areas=band_areas))
result=dict(status='PASS',passed=sum(checks.values()),total=len(checks),checks=checks,regions=details,r_runtime='NOT_RUN')
(ROOT/'inst/metadata/ternary_graphics_benchmark_09A.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
