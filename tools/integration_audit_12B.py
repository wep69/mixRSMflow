#!/usr/bin/env python3
"""Conservative, offline inventory of test call sites and execution gates."""
from pathlib import Path
import csv, json, re, sys
ROOT=Path(__file__).resolve().parents[1]
# Load lexical helper only, without running earlier audits.
ctx={'__file__':str(ROOT/'tools/static_audit.py')}
src=(ROOT/'tools/static_audit.py').read_text(encoding='utf-8')
exec(src[:src.index('def balanced(')],ctx)
strip=ctx['strip_r_strings_comments']
def read(p): return p.read_text(encoding='utf-8')
def write_csv(path, rows):
    with path.open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
exports=sorted(re.findall(r'^export\(([^)]+)\)',read(ROOT/'NAMESPACE'),re.M))
files=sorted((ROOT/'tests/testthat').glob('test-*.R'))
code={p.name:strip(read(p)) for p in files}
file_rows=[]
for p in files:
    t=read(p); c=code[p.name]
    optional=sorted(set(re.findall(r'(?:skip_if_not_installed|requireNamespace)\s*\(\s*["\']([^"\']+)',t)))
    flags=sorted(set(re.findall(r'Sys.getenv\s*\(\s*["\'](MIXRSMFLOW_[A-Z_]+)',t)))
    file_rows.append({'test_file':p.name,'test_that_blocks':len(re.findall(r'\btest_that\s*\(',c)),
        'optional_package_checks':';'.join(optional),'environment_flags':';'.join(flags),
        'runtime_status':'NOT_RUN'})
rows=[]
with (ROOT/'inst/metadata/public_api_inventory.csv').open(encoding='utf-8') as f:
    api={r['function']:r for r in csv.DictReader(f)}
for name in exports:
    pattern=r'(?<![\w.])'+re.escape(name)+r'\s*\('
    hits={k:len(re.findall(pattern,v)) for k,v in code.items()}; hits={k:v for k,v in hits.items() if v}
    rows.append({'function':name,'source':api[name]['source'],'test_files':';'.join(hits),
      'direct_call_sites':sum(hits.values()),'integration_12A_calls':hits.get('test-integration-12A.R',0),
      'runtime_status':'NOT_RUN'})
meta=ROOT/'inst/metadata'
write_csv(meta/'test_coverage_12B.csv',rows); write_csv(meta/'test_file_inventory_12B.csv',file_rows)
missing=[r['function'] for r in rows if not r['direct_call_sites']]
checks={'api_inventory_matches':set(exports)==set(api),'all_exports_have_direct_call_site':not missing,
        'all_test_files_have_test_blocks':all(r['test_that_blocks']>0 for r in file_rows),
        'integration_tests_present':sum(r['test_that_blocks'] for r in file_rows if r['test_file']=='test-integration-12A.R')==4,
        'all_runtime_status_not_run':all(r['runtime_status']=='NOT_RUN' for r in rows+file_rows)}
report={'status':'PASS' if all(checks.values()) else 'FAIL','runtime':'NOT_RUN',
 'counts':{'exports':len(exports),'test_files':len(files),'test_that_blocks':sum(r['test_that_blocks'] for r in file_rows),
 'exports_with_direct_calls':len(exports)-len(missing),'direct_call_sites':sum(r['direct_call_sites'] for r in rows),
 'exports_in_new_integration_test':sum(r['integration_12A_calls']>0 for r in rows),
 'files_with_optional_package_checks':sum(bool(r['optional_package_checks']) for r in file_rows),
 'files_with_env_flags':sum(bool(r['environment_flags']) for r in file_rows)},'checks':checks,'missing':missing,
 'limitations':['Direct call sites are counted after stripping comments and string literals, including calls in helper definitions. Not executed coverage, assertion coverage, or proof of correctness.','Optional dependencies and flags are lexical file-level indicators, not a complete dependency graph.','No R runtime is available; all test results are NOT_RUN.']}
(ROOT/'STATIC_INTEGRATION_AUDIT_12B.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8'); print(json.dumps(report,indent=2));sys.exit(report['status']!='PASS')
