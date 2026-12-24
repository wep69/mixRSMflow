#!/usr/bin/env python3
"""Replay the 26 historical Python benchmark scripts in an isolated copy.
Usage: python tools/replay_benchmarks_12B.py /path/to/new/evidence-directory
Does not modify the source or certify the R package.
"""
from pathlib import Path
import subprocess, sys, json, time, tempfile, shutil, hashlib, os
ROOT=Path(__file__).resolve().parents[1]
if len(sys.argv)!=2: raise SystemExit(__doc__)
out=Path(sys.argv[1]).resolve(); out.mkdir(parents=True,exist_ok=False)
rows=[]
with tempfile.TemporaryDirectory(prefix='mixrsm-replay-') as tmp:
    p=Path(tmp)/'mixRSMflow'; shutil.copytree(ROOT,p)
    names=[x['script'] for x in json.loads((ROOT/'inst/metadata/benchmark_replay_12B.json').read_text())['scripts']]
    for name in names:
        start=time.monotonic()
        try:
            r=subprocess.run([sys.executable,str(p/'tools'/name)],cwd=p,capture_output=True,text=True,timeout=180,env=dict(os.environ,OPENBLAS_NUM_THREADS='1')); rc=r.returncode; log=r.stdout+'\n'+r.stderr
        except subprocess.TimeoutExpired as e: rc=124; log=str(e)
        (out/(Path(name).stem+'.log')).write_text(log,encoding='utf-8')
        rows.append(dict(script=name,exit_code=rc,seconds=round(time.monotonic()-start,3),log_sha256=hashlib.sha256(log.encode()).hexdigest()))
    shutil.copytree(p/'inst/metadata',out/'metadata')
(out/'replay.json').write_text(json.dumps(rows,indent=2)+'\n')
print('Historical script exit codes:',[(r['script'],r['exit_code']) for r in rows]); print('Inspect scientific statuses as well as exit codes; zero is not proof of scientific agreement.')
raise SystemExit(any(r['exit_code']!=0 for r in rows))
