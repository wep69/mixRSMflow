#!/usr/bin/env python3
"""Independent numerical review; no R execution. Cornell 2002 pp. 188, 501-502.
Monte Carlo coverage uses an independent normal linear-model reference, not mix_bootstrap.
"""
import json
from pathlib import Path
import numpy as np
from scipy.spatial import HalfspaceIntersection
from scipy.stats import t, norm
from scipy.optimize import minimize_scalar
ROOT=Path(__file__).resolve().parents[1]
checks={}
def check(name, condition): checks[name]=bool(condition)
# Qhull halfspace intersections in six independent coordinates. Integer
# coordinates in hundredths permit exact support and inequality comparisons.
G=np.array([[1,1,0,0,0,0,0],[0,0,1,1,0,0,0],[0,0,0,0,1,1,1]])
A=np.vstack([np.eye(7,dtype=int),-np.eye(7,dtype=int),G,-G]); b=np.array([30,40,20,25,30,20,25,-5,-10,0,0,0,-5,0,60,40,45,-15,-5,-5])
M=np.vstack([np.eye(6,dtype=int),-np.ones(6,dtype=int)]); c=np.array([0]*6+[100]); interior=np.array([20,25,10,10,10,10])
H=np.c_[A@M,A@c-b]; check('strict_interior',np.all(H[:,:6]@interior+H[:,6]<0))
q=HalfspaceIntersection(H.astype(float),interior.astype(float)); raw=q.intersections@M.T+c
V=np.unique(np.rint(raw).astype(int),axis=0)
check('integer_vertex_coordinates',np.max(abs(raw-np.rint(raw)))<1e-7)
check('closure_exact',np.all(V.sum(1)==100)); check('feasible_exact',np.all(A@V.T<=b[:,None])); check('vertex_count',len(V)==172)
active=A@V.T==b[:,None]; faces={frozenset(range(len(V)))}
for row in active:
 s=frozenset(np.flatnonzero(row)); faces|={f&s for f in faces if f&s}
fvec=[0]*7
for f in faces:
 W=V[list(f)]; dim=np.linalg.matrix_rank(W-W[0],tol=1e-8); fvec[dim]+=1
check('full_f_vector_euler',sum((-1)**i*n for i,n in enumerate(fvec))==1)
check('geometry_reference',fvec[:3]==[172,550,683]);check('vertex_active_rank',all(np.linalg.matrix_rank(np.vstack([np.ones(7),A[active[:,i]]]))==7 for i in range(len(V))))
# Reuse historical fixture exactly. Refit rounded and reclosed variants separately.
# exec only the definition prefix of the historical in-package benchmark.
source=(ROOT/'tools/publication_biplot_benchmark_09C.py').read_text().split('checks={')[0]
ns={};exec(source,ns); X,Y,Z,B,D2=(ns[k] for k in ('X','Y','Z','B','D2'))
variants={}
for name,x in [('exact_centroid',X),('printed_coordinates',np.round(X,3)),('reclosed_printed',np.round(X,3)/np.round(X,3).sum(1)[:,None])]:
 fit=np.linalg.lstsq(x,Z,rcond=None)[0]; e=D2@fit
 variants[name]={'max_closure_error':float(max(abs(x.sum(1)-1))), 'max_coefficient_error':float(np.max(abs(fit-B))), 'passes_original_tolerance':bool(np.allclose(fit,B,atol=.006)), 'effect_12':float(e[0,1]),'singular_values':np.linalg.svd(e,compute_uv=False).tolist()}
check('original_discrepancy_retained',not variants['exact_centroid']['passes_original_tolerance']); check('printed_passes_original_tolerance',variants['printed_coordinates']['passes_original_tolerance']); check('reclosed_passes_original_tolerance',variants['reclosed_printed']['passes_original_tolerance']);check('negative_effect_all_variants',all(v['effect_12']<0 for v in variants.values()))
# Stable log contrasts avoid overflowing the intermediate quotient.
x=np.array([1.,1e-310]); check('stable_logcontrast_finite',np.isfinite(np.log(x[0])-np.log(x[1])));check('logcontrast_invariant',np.isclose(np.log(.2)-np.log(.8),np.log(20)-np.log(80)))
# Narrow interval, endpoint optimum; singular and nearly singular matrices.
lo,hi=.300001,.300003; f=lambda x:2+8*x-6*x*x
op=minimize_scalar(lambda x:-f(x),bounds=(lo,hi),method='bounded',options={'xatol':1e-12});check('narrow_optimum',abs(op.x-hi)<1e-8)
X0=np.c_[np.ones(6),np.ones(6)];check('singular_rank',np.linalg.matrix_rank(X0)==1)
X1=np.c_[np.ones(6),1+1e-7*np.arange(6)];check('ill_conditioned',np.linalg.cond(X1)>1e6 and np.linalg.matrix_rank(X1)==2)
# Fixed-design Gaussian mean coverage. Conditional bootstrap means have normal
# distribution with plug-in sigma; generate independent bootstrap refit contrasts
# directly using their exact conditional distribution (not R package refits).
rng=np.random.default_rng(1202); N=5000; Bn=999; x=np.repeat(np.linspace(0,1,5),3); X=np.c_[np.ones(len(x)),x,x*x]; z=np.array([1,.4,.16]); df=len(x)-3
beta=np.array([2.,8.,-6.]); true=float(z@beta); Xpinv=np.linalg.pinv(X); Y=X@beta+rng.normal(size=(N,len(x)))*.3; bh=Y@Xpinv.T; est=bh@z; residual=Y-bh@X.T; s=np.sqrt(np.sum(residual**2,axis=1)/df); h=float(z@np.linalg.inv(X.T@X)@z); se=s*np.sqrt(h)
noise=rng.normal(size=(N,Bn)); qlo,qhi=np.quantile(noise,[.025,.975],axis=1); hit=(est+se*qlo<=true)&(true<=est+se*qhi); hit_t=abs(est-true)<=t.ppf(.975,df)*se
coverage={}
for name,hits,target in [('parametric_percentile',hit,float(2*t.cdf(norm.ppf(.975),df)-1)),('student_t',hit_t,.95)]:
 p=float(hits.mean()); mcse=float(np.sqrt(p*(1-p)/N)); coverage[name]={'coverage':p,'mcse':mcse,'hits':int(hits.sum()),'reference_asymptotic_B':target}; check(name+'_simulation_consistent',abs(p-target)<.025)
result={'status':'PASS' if all(checks.values()) else 'FAIL','checks':checks,'passed':sum(checks.values()),'total':len(checks),'R_runtime':'NOT_RUN','geometry':{'printed_first_three':[172,567,685],'Qhull_f_vector_including_polytope':fvec,'exact_integer_supports':True},'biplot':variants,'coverage':{'outer_samples':N,'bootstrap_draws_per_sample':Bn,'df':df,'nominal':.95,'mean_x':.4,'results':coverage,'scope':'Fixed-design Gaussian mean only; independent contrast simulation, not R implementation or optimum/BCa coverage.'},'narrow_optimization':{'bounds':[lo,hi],'numerical':float(op.x),'exact':hi}}
(ROOT/'inst/metadata/numerical_review_12B.json').write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2)); raise SystemExit(not all(checks.values()))
