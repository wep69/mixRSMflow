"""Independent Cornell 8.12 reference and GH algebra; not execution of R."""
from pathlib import Path
import json
import numpy as np
D=np.array([[.2,-.1,-.1],[-.1286,.1385,-.0099],[-.1286,-.0099,.1385]])
B=np.array([[-.24,-.53,-.28,-.49,.27],[4.52,5.59,4.69,5.44,-4.48],[-1.38,1.35,-1.10,.95,1.03]])
E=D@B
u,s,v=np.linalg.svd(E,full_matrices=False)
G=u[:,:2]; H=v[:2,:].T*s[:2]
# Full observed example, exact centroid of the constrained simplex.
X=np.array([[1,0,0],[.9,.1,0],[.9,0,.1],[13/15,1/15,1/15],[13/15,1/15,1/15],[.8,.2,0],[.8,.1,.1],[.8,0,.2]])
Y=np.array([[100,100,100,100,100],[177,264,171,216,194],[86,141,100,124,83],[139,264,145,199,106],[137,248,141,176,111],[217,521,211,421,372],[148,366,153,286,161],[79,213,86,163,67]],float)
Z=(Y-Y.mean(axis=0))/np.linalg.norm(Y-Y.mean(axis=0),axis=0); Z[:,-1]*=-1
fit=np.linalg.lstsq(X,Z,rcond=None)[0]
ref=np.array([13/15,1/15,1/15]); lo=np.array([.8,0,0]); hi=np.array([1,.2,.2]); rows=[]; endpoints=[]
for i in range(3):
 d=-ref/(1-ref[i]);d[i]=1
 low=max(min((lo[j]-ref[j])/d[j],(hi[j]-ref[j])/d[j]) for j in range(3)); high=min(max((lo[j]-ref[j])/d[j],(hi[j]-ref[j])/d[j]) for j in range(3))
 rows.append((high-low)*d); endpoints.extend([ref+low*d,ref+high*d])
D2=np.array(rows); E2=D2@fit; s2=np.linalg.svd(E2,compute_uv=False)
checks={
 'D_rows_sum_zero':np.allclose(D.sum(1),0), 'D_rank_two':np.linalg.matrix_rank(D)==2,
 'rounded_GH_reconstruction':np.allclose(G@H.T,E),'G_orthonormal':np.allclose(G.T@G,np.eye(2)),
 'H_crossproduct':np.allclose(H@H.T,E.T@E),'rounded_singular_values_match':np.allclose(s[:2],[2.0751,.4577],atol=.002),
 'printed_sign_discrepancy':E[0,1]<0,'observed_centering':np.allclose(Z.sum(0),0), 'observed_unit_norm':np.allclose(np.linalg.norm(Z,axis=0),1),
 'composition_closure':np.allclose(X.sum(1),1),'endpoint_closure':np.allclose(np.array(endpoints).sum(1),1),
 'endpoint_bounds':np.all(np.array(endpoints)>=lo-1e-12) and np.all(np.array(endpoints)<=hi+1e-12),
 'D2_matches_rounded':np.allclose(D2,D,atol=.0001),'coefficients_match_rounded':np.allclose(fit,B,atol=.006),
 'full_singular_values_match':np.allclose(s2[:2],[2.0751,.4577],atol=.002), 'full_effect_rank':np.linalg.matrix_rank(E2)==2,
 'full_retained_norm':np.isclose(sum(s2[:2]**2)/sum(s2**2),1), 'negative_warp_direction':fit[1,-1]<0,
 'unit_change_invariance':np.allclose((Y*10-(Y*10).mean(0))/np.linalg.norm(Y*10-(Y*10).mean(0),axis=0),np.abs(1)*(Y-Y.mean(0))/np.linalg.norm(Y-Y.mean(0),axis=0))}
res={'checks':{k:bool(v) for k,v in checks.items()},'passed':sum(map(bool,checks.values())),'total':len(checks),'rounded_singular_values':s.tolist(),'full_singular_values':s2.tolist(),'recomputed_coefficients':fit.tolist(),'effects':E2.tolist(),'printed_sign_discrepancy':{'printed':.8008,'recomputed_rounded':float(E[0,1]),'recomputed_full':float(E2[0,1])},'R_runtime':'NOT_RUN'}
print(json.dumps(res,indent=2)); (Path(__file__).resolve().parents[1]/'inst/metadata/publication_biplot_benchmark_09C.json').write_text(json.dumps(res,indent=2)+'\n'); assert all(checks.values())
