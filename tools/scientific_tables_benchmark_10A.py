#!/usr/bin/env python3
"""Independent reference calculations, not execution of mix_table or R.
Yarn example uses the numerical facts already transcribed in cornell_benchmark.py.
Additional weighted, offset, and Poisson examples are synthetic.
"""
import json
from pathlib import Path
import numpy as np
from scipy.stats import t, f, norm
from scipy.optimize import minimize
ROOT=Path(__file__).resolve().parents[1]
checks={}
def check(name,a,b,atol=1e-9,rtol=1e-9):
    checks[name]=bool(np.allclose(a,b,atol=atol,rtol=rtol))
x0=np.array([[1,0,0],[.5,.5,0],[0,1,0],[0,.5,.5],[0,0,1],[.5,0,.5]])
y0=[[11,12.4],[15,14.8,16.1],[8.8,10],[10,9.7,11.8],[16.8,16],[17.7,16.4,16.6]]
g=np.repeat(np.arange(6),list(map(len,y0))); x=x0[g]; y=np.concatenate(y0)
X=np.c_[x,x[:,0]*x[:,1],x[:,0]*x[:,2],x[:,1]*x[:,2]]
n,p=X.shape; b=np.linalg.lstsq(X,y,rcond=None)[0]; res=y-X@b
sse=res@res; sst=np.sum((y-y.mean())**2); ssr=sst-sse; df=n-p; mse=sse/df
V=np.linalg.inv(X.T@X); H=X@V@X.T; h=H.diagonal(); se=np.sqrt(mse*V.diagonal()); q=t.ppf(.975,df)
F=ssr/(p-1)/mse; pv=f.sf(F,p-1,df); press=np.sum((res/(1-h))**2)
pe=sum(np.sum((v-np.mean(v))**2) for v in map(np.array,y0))
check('coefficients',b,[11.7,9.4,16.4,19,11.4,-9.6]); check('SSE',sse,6.56); check('SST',sst,134.856); check('SSR',ssr,128.296)
check('df_partition',[p-1,df,len(y0)-p,n-len(y0),n-1],[5,9,0,9,14]); check('pure_error',pe,sse); check('lack_of_fit',sse-pe,0)
check('F',F,35.2031707317073); check('p',pv,1.20238253760416e-5); check('R2',1-sse/sst,.9513555199620336); check('adjusted_R2',1-mse/(sst/(n-1)),.92433080882983)
check('hat_trace',sum(h),6); check('hat_idempotent',H@H,H); check('PRESS',press,18.295)
loo=np.array([y[i]-X[i]@np.linalg.lstsq(np.delete(X,i,0),np.delete(y,i),rcond=None)[0] for i in range(n)])
check('PRESS_direct',loo,res/(1-h)); check('CI_midpoint',(b-q*se+b+q*se)/2,b); check('CI_halfwidth',(b+q*se)-(b-q*se),2*q*se)
# weighted offset example with independent whitened least squares
w=np.linspace(.75,2,n); off=np.linspace(-.2,.3,n); yy=y+off
A=X*np.sqrt(w[:,None]); z=(yy-off)*np.sqrt(w); bw=np.linalg.lstsq(A,z,rcond=None)[0]
check('weighted_normal_equations',X.T@(w*(yy-off-X@bw)),np.zeros(p)); check('weighted_offset_invariance',bw,np.linalg.lstsq(A,y*np.sqrt(w),rcond=None)[0]);
_,R=np.linalg.qr(A); check('weighted_covariance_qr',np.linalg.inv(R)@np.linalg.inv(R).T,np.linalg.inv(A.T@A))
# normalized information criteria
M=X.T@X/n; eig=np.linalg.eigvalsh(M); sign,ld=np.linalg.slogdet(M); D=np.exp(ld/p); Ac=np.trace(np.linalg.inv(M)); E=eig.min()
check('D_normalization',D,np.prod(eig)**(1/p)); check('A_normalization',Ac,n*np.trace(V)); check('E_normalization',E,np.linalg.svd(X,compute_uv=False)[-1]**2/n)
# synthetic Poisson GLM via maximum likelihood, no R backend exercised
xp=np.linspace(0,1,8); Z=np.c_[xp,1-xp]; yp=np.array([2,3,4,3,6,7,7,9])
obj=lambda a: np.sum(np.exp(Z@a)-yp*(Z@a)); grad=lambda a: Z.T@(np.exp(Z@a)-yp)
fit=minimize(obj,np.zeros(2),jac=grad,method='BFGS',options={'gtol':1e-10}); bp=fit.x; mu=np.exp(Z@bp); vp=np.linalg.inv(Z.T@(mu[:,None]*Z)); dev=2*np.sum(yp*np.log(yp/mu)-(yp-mu)); sep=np.sqrt(vp.diagonal())
check('poisson_score',grad(bp),np.zeros(2),atol=1e-6); check('poisson_deviance',dev,2*(np.sum(yp*np.log(yp)-yp)-np.sum(yp*np.log(mu)-mu))); check('wald_width',2*norm.ppf(.975)*sep,(bp+norm.ppf(.975)*sep)-(bp-norm.ppf(.975)*sep))
result={'status':'PASS' if all(checks.values()) else 'FAIL','r_runtime':'NOT_RUN','passed':sum(checks.values()),'total':len(checks),'checks':checks,'yarn':{'n':n,'p':p,'df_residual':df,'SSE':sse,'SST':sst,'SSR':ssr,'pure_error':pe,'F':F,'p_value':pv,'R2':1-sse/sst,'R2_adjusted':1-mse/(sst/(n-1)),'PRESS':press,'coefficient_A':b[0],'coefficient_A_se':se[0],'coefficient_A_ci95':[b[0]-q*se[0],b[0]+q*se[0]]},'poisson':{'deviance':dev,'coefficients':bp.tolist(),'se':sep.tolist()}}
(ROOT/'inst/metadata/scientific_tables_benchmark_10A.json').write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2)); raise SystemExit(0 if all(checks.values()) else 1)
