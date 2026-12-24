"""Independent analytic/numerical identities; does not execute R package."""
import itertools as it, json
from pathlib import Path
import numpy as np
out=[]
def check(name,actual,expected,atol=1e-9):
    ok=bool(np.allclose(actual,expected,atol=atol,rtol=1e-9));out.append({'check':name,'pass':ok,'max_error':float(np.max(np.abs(np.asarray(actual)-np.asarray(expected))))});assert ok,name
rng=np.random.default_rng(52)
for q in (3,4,5):
    x=rng.dirichlet(np.ones(q),size=80); x=np.vstack([x,np.eye(q)])
    for typ in (1,2,3):
        def basis(x):
            cols=[x]
            for k in range(2,q+1):
                for ids in it.combinations(range(q),k):
                    z=x[:,ids]; den=z.sum(1)
                    if typ==1: v=z.min(1)
                    elif typ==2: v=np.divide(z.prod(1),den**(k-1),out=np.zeros(len(z)),where=den>0)
                    else: v=z.prod(1)**(1/k)
                    cols.append(v[:,None])
            return np.column_stack(cols)
        check(f'H{typ} q{q} columns',basis(x).shape[1],2**q-1)
        check(f'H{typ} q{q} homogeneity',basis(x*2.7),2.7*basis(x))
    s=rng.dirichlet(np.ones(q)); A=np.column_stack([np.eye(q-1),-s[:-1]/s[-1]])
    b=rng.normal(size=q-1); Q=rng.normal(size=(q-1,q-1)); Q=(Q+Q.T)/2
    B=A.T@Q@A; lin=A.T@b; z=x@A.T
    check(f'Cox linear constraint q{q}',s@lin,0)
    check(f'Cox quadratic constraint q{q}',B@s,np.zeros(q))
    check(f'Cox predictions q{q}',x@lin+np.einsum('ij,jk,ik->i',x,B,x),z@b+np.einsum('ij,jk,ik->i',z,Q,z))
x=rng.dirichlet(np.ones(3),size=100); X=np.column_stack([x,x[:,0]*x[:,1],x[:,0]*x[:,2],x[:,1]*x[:,2]])
y=X@np.arange(6)+rng.normal(size=100); b=np.linalg.lstsq(X,y,rcond=None)[0]; v=np.sum((y-X@b)**2)/(len(y)-6); V=v*np.linalg.inv(X.T@X); C=np.eye(6)[[4,5]]; L=V@C.T@np.linalg.inv(C@V@C.T); br=b-L@(C@b); Vr=V-L@C@V; br2=np.linalg.lstsq(X[:,:4],y,rcond=None)[0]
check('restricted fit',br[:4],br2); check('restricted zeros',C@br,[0,0]);check('joint F',(C@b)@np.linalg.solve(C@V@C.T,C@b)/2,(np.sum((y-X[:,:4]@br2)**2)-np.sum((y-X@b)**2))/(2*v));check('restricted covariance',Vr[:4,:4],v*np.linalg.inv(X[:,:4].T@X[:,:4]))
# complete factorial two-level process with 3 variables and 6-dimensional mixture basis
mix=np.array([[1,0,0],[0,1,0],[0,0,1],[.5,.5,0],[.5,0,.5],[0,.5,.5]])
F=np.column_stack([mix,mix[:,0]*mix[:,1],mix[:,0]*mix[:,2],mix[:,1]*mix[:,2]])
z=np.array(list(it.product([-1,1],repeat=3))); P=np.column_stack([np.ones(8)]+[z[:,ids].prod(1) for k in range(1,4) for ids in it.combinations(range(3),k)])
K=np.kron(P,F);check('full crossed rank',np.linalg.matrix_rank(K),48)
XX=np.tile(F,(8,1)); PP=np.repeat(P[:,1:],6,axis=0); keep=[0,1,3,4,5]; KK=np.column_stack([XX,PP]+[XX[:,i,None]*PP for i in keep]);check('reparameterized crossed rank',np.linalg.matrix_rank(KK),48);check('crossed column-space equivalence',np.linalg.matrix_rank(np.column_stack([K,KK])),48)
p=Path(__file__).resolve().parents[1]/'inst/metadata/cornell_models_benchmark_04B_05A.json'; p.write_text(json.dumps({'status':'PASS','count':len(out),'checks':out,'R_runtime':'NOT_RUN'},indent=2)+'\n'); print(f'{len(out)}/{len(out)} independent checks passed')
