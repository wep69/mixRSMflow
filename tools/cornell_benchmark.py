#!/usr/bin/env python3
"""Independent numerical reference; requires NumPy and SciPy, not R.
Cornell (2002), pp. 38, 40, 45-46, Tables 2.4, 2.7, 2.8.
"""
import json
from pathlib import Path
import numpy as np
from scipy.stats import f, t
x0=np.array([[1,0,0],[.5,.5,0],[0,1,0],[0,.5,.5],[0,0,1],[.5,0,.5]])
y0=[[11,12.4],[15,14.8,16.1],[8.8,10],[10,9.7,11.8],[16.8,16],[17.7,16.4,16.6]]
x=np.repeat(x0,[len(a) for a in y0],axis=0); y=np.concatenate(y0)
X=np.c_[x,x[:,0]*x[:,1],x[:,0]*x[:,2],x[:,1]*x[:,2]]
b=np.linalg.lstsq(X,y,rcond=None)[0]; e=y-X@b
n,p=X.shape; sse=e@e; sst=((y-y.mean())**2).sum(); ssr=sst-sse
V=np.linalg.inv(X.T@X); H=X@V@X.T; cov=sse/(n-p)*V
z=np.array([2/3,1/3,0,2/9,0,0]); pred=z@b; se=np.sqrt(z@cov@z)
F=ssr/(p-1)/(sse/(n-p)); press=np.sum((e/(1-H.diagonal()))**2)
assert np.allclose(b,[11.7,9.4,16.4,19,11.4,-9.6],atol=1e-10)
assert np.allclose([sse,sst,ssr],[6.56,134.856,128.296],atol=1e-10)
assert np.allclose(H@H,H) and np.isclose(H.trace(),p)
assert np.allclose(H.diagonal(),1/np.repeat([len(a) for a in y0],[len(a) for a in y0]))
result=dict(status='PASS_INDEPENDENT_PYTHON',r_package_status='NOT_RUN',source='Cornell (2002), 3rd ed., pp. 38, 40, 45-46',n=n,p=p,coefficients=b.tolist(),standard_errors=np.sqrt(cov.diagonal()).tolist(),SSE=sse,SST=sst,SSR=ssr,F=F,p_value=f.sf(F,p-1,n-p),R2=1-sse/sst,R2_adjusted=1-(sse/(n-p))/(sst/(n-1)),PRESS=press,hat_trace=H.trace(),prediction=pred,prediction_se=se,mean_ci_95=(pred+np.array([-1,1])*t.ppf(.975,n-p)*se).tolist())
path=Path(__file__).resolve().parents[1]/'inst/metadata/cornell_benchmark.json'
path.write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2))
