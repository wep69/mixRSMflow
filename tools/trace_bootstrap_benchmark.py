#!/usr/bin/env python3
"""Independent finite-grid algebra and bootstrap reference; does not execute R."""
import itertools, json
from pathlib import Path
import numpy as np
from scipy.stats import norm
rng=np.random.default_rng(601)
checks={}
def check(name,a,b,tol=1e-10):
    checks[name]=bool(np.allclose(a,b,rtol=tol,atol=tol))
    if not checks[name]: raise AssertionError(name)
def basis(x):
    return np.column_stack((x,x[:,0]*x[:,1],x[:,0]*x[:,2],x[:,1]*x[:,2]))
x=np.array([v for v in itertools.product(range(3),repeat=3) if sum(v)==2])/2
x=np.repeat(x,4,axis=0); X=basis(x); beta=np.array([6,8,4,5,0,-2.]); offset=0.4
Y=X@beta+offset+rng.normal(0,.3,len(x)); bh=np.linalg.lstsq(X,Y-offset,rcond=None)[0]; sig=np.sqrt(np.sum((Y-offset-X@bh)**2)/(len(x)-len(bh)))
# Parametric refits with shared coefficients, and a restricted trace family.
B=4000; Ystar=(X@bh+offset)[None,:]+rng.normal(0,sig,(B,len(x))); draws=np.linalg.lstsq(X,(Ystar-offset).T,rcond=None)[0].T
ref=np.array([.3,.4,.3]); lower=np.array([.1,.1,.1]); upper=np.array([.8,.8,.8]); info={}
for name,base in [('cox',ref),('piepel',ref-lower)]:
    paths=[]; zero=[]
    for i in range(3):
        d=-base.copy()/(base.sum()-base[i]);d[i]=1
        lo=max(min((lower[j]-ref[j])/d[j],(upper[j]-ref[j])/d[j]) for j in range(3) if d[j]!=0)
        hi=min(max((lower[j]-ref[j])/d[j],(upper[j]-ref[j])/d[j]) for j in range(3) if d[j]!=0)
        tt=np.sort(np.unique(np.r_[np.linspace(lo,hi,31),0])); pts=ref+tt[:,None]*d
        check(name+f'_sum_{i}',pts.sum(1),1)
        check(name+f'_feasible_{i}',np.all((pts>=lower-1e-12)&(pts<=upper+1e-12)),True)
        zero.extend((tt==0).tolist());paths.extend(pts)
    F=basis(np.array(paths)); C=F-basis(ref[None,:]); zero=np.array(zero); pred=draws@F.T+offset; eff=draws@C.T
    check(name+'_zero_reference',eff[:,zero],0)
    check(name+'_same_draws_contrast',eff,pred-pred[:,zero][:,[0]])
    check(name+'_offset_cancels',C@bh,F@bh+offset-(basis(ref[None,:])@bh+offset))
    check(name+'_reference_means_agree',pred[:,zero],np.repeat(pred[:,zero][:,[0]],3,axis=1))
    info[name]={}
    for kind,M,o in [('mean',F,offset),('effect',C,0.)]:
        est=M@bh+o; ds=draws@M.T+o; se=ds.std(0,ddof=1); active=np.any(M!=0,axis=1)
        z=np.max(np.abs((ds[:,active]-est[active])/se[active]),axis=1)
        critical=np.sort(z)[int(np.ceil(.95*B))-1]
        lo=est-critical*se; hi=est+critical*se
        check(name+'_'+kind+'_empirical_joint',np.mean(np.all((ds[:,active]>=lo[active])&(ds[:,active]<=hi[active]),axis=1)),.95)
        check(name+'_'+kind+'_critical_ge_marginal',critical>=max(np.sort(np.abs((ds[:,active]-est[active])/se[active]),axis=0)[int(np.ceil(.95*B))-1]),True)
        if kind=='effect':check(name+'_zero_band',np.r_[lo[zero],hi[zero]],0)
        info[name][kind]={'points':len(est),'critical':float(critical),'empirical_joint_fraction':float(np.mean(z<=critical))}
# BCa for symmetric fixed illustrative draws and symmetric jackknife: z0=a=0.
b=np.arange(-500,501,dtype=float); jack=np.arange(-5,6,dtype=float); est=0
z0=norm.ppf((np.sum(b<est)+.5*np.sum(b==est))/len(b)); d=jack.mean()-jack; acc=np.sum(d**3)/(6*np.sum(d*d)**1.5)
prob=norm.cdf(z0+(z0+norm.ppf([.025,.975]))/(1-acc*(z0+norm.ppf([.025,.975]))))
check('bca_symmetric_z0',z0,0);check('bca_symmetric_acceleration',acc,0);check('bca_symmetric_percentile_equivalence',np.quantile(b,prob),np.quantile(b,[.025,.975]))
result={'status':'PASS','engine':'independent Python NumPy/SciPy, R NOT_RUN','B':B,'checks':checks,'passed':sum(checks.values()),'bands':info,'note':'Empirical joint fraction calibrates the same bootstrap sample; not a frequentist coverage study.'}
p=Path(__file__).resolve().parents[1]/'inst/metadata/trace_bootstrap_benchmark_06B.json';p.write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
