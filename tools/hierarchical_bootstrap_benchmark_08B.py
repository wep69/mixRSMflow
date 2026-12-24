#!/usr/bin/env python3
"""Independent NumPy references, not execution or validation of the R module."""
import json
from pathlib import Path
import numpy as np

rng = np.random.default_rng(812026)
checks = {}
def check(name, condition):
    checks[name] = bool(condition)
    if not condition:
        raise AssertionError(name)

# Cornell (2002), Appendix 7A, pp. 435–436: 2 replicates, 4 whole plots
# per replicate, 6 subplots; reported variance estimates 0.368, 0.665, 1.258.
b = np.repeat(np.arange(2),24)
w = np.repeat(np.arange(8),6)
Zb = np.eye(2)[b]; Zw = np.eye(8)[w]
V = .368*(Zb@Zb.T)+.665*(Zw@Zw.T)+1.258*np.eye(48)
check('shape', V.shape==(48,48))
check('diagonal', np.allclose(np.diag(V),2.291))
check('same_plot', np.isclose(V[0,1],1.033))
check('different_plot_same_block', np.isclose(V[0,6],.368))
check('different_block', V[0,24]==0)
check('positive_definite', np.min(np.linalg.eigvalsh(V))>0)
check('kronecker', np.allclose(V,.368*np.kron(np.eye(2),np.ones((24,24)))+.665*np.kron(np.eye(8),np.ones((6,6)))+1.258*np.eye(48)))
# Simulated responses, Gaussian unconditional draws from the stated structure.
B=30000
errors=rng.normal(0,np.sqrt(.368),(B,2))[:,b]+rng.normal(0,np.sqrt(.665),(B,8))[:,w]+rng.normal(0,np.sqrt(1.258),(B,48))
S=np.cov(errors,rowvar=False)
check('simulated_mean', np.max(abs(errors.mean(axis=0)))<.035)
check('simulated_variance', np.max(abs(np.diag(S)-np.diag(V)))<.09)
check('simulated_same_plot', abs(S[0,1]-V[0,1])<.05)
check('simulated_same_block', abs(S[0,6]-V[0,6])<.05)
check('simulated_different_block', abs(S[0,24])<.05)
# Independent known-covariance GLS benchmark; not an REML refit benchmark.
X=np.tile(np.eye(3)[[0,1,2,0,1,2]],(8,1))
ViX=np.linalg.solve(V,X); C=np.linalg.inv(X.T@ViX); H=C@ViX.T
beta=np.array([4.,6.,8.]); bhat=(X@beta+errors)@H.T
check('gls_unbiased', np.max(abs(bhat.mean(axis=0)-beta))<.025)
check('gls_covariance', np.max(abs(np.cov(bhat,rowvar=False)-C))<.025)
check('gls_operator', np.allclose(H@X,np.eye(3)))
# Whole-cluster cases bootstrap with copied outer/nested IDs independently renewed.
outer=np.repeat(np.arange(5),[3,4,6,5,2]); inner=np.array([0,0,1,2,2,3,3,4,4,4,5,5,5,6,6,7,7,7,8,8]); row=np.arange(len(outer))
# Explicitly deterministic duplicate draw, including different cluster sizes.
sel=[2,0,2,4,1]; chunks=[]
for k,g in enumerate(sel):
    ix=row[outer==g]
    chunks.extend((k,(k,int(inner[i])),int(i)) for i in ix)
check('outer_count',len({z[0] for z in chunks})==5)
check('whole_cluster_rows',all([z[2] for z in chunks if z[0]==k]==list(row[outer==g]) for k,g in enumerate(sel)))
check('duplicate_cluster_copy', [z[2] for z in chunks if z[0]==0]==[z[2] for z in chunks if z[0]==2])
check('nested_relabel',not ({z[1] for z in chunks if z[0]==0}&{z[1] for z in chunks if z[0]==2}))
check('variable_size',len(chunks)==sum(np.sum(outer==g) for g in sel))
# Population mean/cost finite-support selection; separate feasible/failed status.
P=np.array([[1,0,0],[0,1,0],[0,0,1],[.5,0,.5],[0,.5,.5]])
y=P@beta; cost=P@np.array([1.,2.,4.])
ids=np.flatnonzero(y>=6)
j=ids[np.argmin(cost[ids])]
check('cost_optimum', j==1 and cost[j]==2 and y[j]==6)
check('maximum',np.argmax(y)==2)
check('target',np.argmin(abs(y-7))==4)
check('no_feasible',not np.any(y>=10))
check('unit_sum', np.allclose(P.sum(axis=1),1))
# Explicitly test distinction between feasibility and successful fitting.
states=['ok','no_feasible_candidate','refit_failed','nonconverged','ok']
check('status_denominators',sum(s=='ok' for s in states)/sum(s in ('ok','no_feasible_candidate') for s in states)==2/3)
report={'status':'PASS','checks':checks,'passed':sum(checks.values()),'total':len(checks),'simulated_vectors':B,'reference':'Cornell 2002 Appendix 7A pp.435–436, reported variance components; independent known-covariance benchmark','covariance_theoretical':{'diagonal':V[0,0],'same_plot':V[0,1],'same_block':V[0,6],'different_block':V[0,24]},'covariance_simulated':{'diagonal':S[0,0],'same_plot':S[0,1],'same_block':S[0,6],'different_block':S[0,24]},'gls_mean':bhat.mean(axis=0).tolist(),'r_runtime':'NOT_RUN'}
path=Path(__file__).resolve().parents[1]/'inst/metadata/hierarchical_bootstrap_benchmark_08B.json'
path.write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
