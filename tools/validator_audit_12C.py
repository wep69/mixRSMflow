#!/usr/bin/env python3
"""Static checks of the local validation contract; not execution of R or PS."""
from pathlib import Path
import csv, json, re, sys
ROOT=Path(__file__).resolve().parents[1]
ctx={'__file__':str(ROOT/'tools/static_audit.py')}
s=(ROOT/'tools/static_audit.py').read_text();exec(s[:s.index('# DESCRIPTION parse')],ctx)
read=lambda p:(ROOT/p).read_text(encoding='utf-8')
r=read('inst/scripts/validate_local.R'); h=read('validation/local/validate_stage.R'); ps=read('VALIDATE_WINDOWS.ps1'); guide=read('LOCAL_VALIDATION_12C.md')
stages=re.findall(r"'([^']+)'",re.search(r'stages <- c\(([^\n]+)\)',r)[1]); delegated=re.findall(r"'([^']+)'",re.search(r"for \(id in c\(([^\n]+?)\)\) \{",r)[1])
with (ROOT/'validation/local/manual_review_template.csv').open() as f: manual=list(csv.DictReader(f))
with (ROOT/'inst/metadata/test_file_inventory_12C.csv').open() as f: tests=list(csv.DictReader(f))
checks={
 'r_runner_delimiters':ctx['balanced'](r)[0],
 'r_helper_delimiters':ctx['balanced'](h)[0],
 'stage_contract_14_unique':len(stages)==len(set(stages))==14,
 'delegated_stages_have_handlers':all(f"if(id=='{x}')" in h for x in delegated),
 'source_copy_sha256':all(x in ps for x in ['Get-TreeHashes $src','Copy-Item -LiteralPath','Copy hash mismatch','validated_work_sha256.csv']),
 'dependency_install_opt_in':'if (length(missing) && install)' in r and '[switch]$InstallDependencies' in ps,
 'runtime_gates_fail_closed':all(x in r for x in ["status='NOT_RUN'","'BLOCKED'","all(res$status=='PASS')", "profile=='full'"]),
 'manual_review_pending':len(manual)==10 and all(m['status']=='PENDING' for m in manual),
 'no_automatic_release':'release_authorized=$false' in ps,
 'test_inventory_matches':sum(int(x['test_that_blocks']) for x in tests)==147 and 'nrow(t)<147L' in h,
 'standalone_examples_match':len(list((ROOT/'inst/examples').glob('*.R')))==22 and 'length(scripts)!=22L' in h,
 'vignettes_match':len(list((ROOT/'vignettes').glob('*.Rmd')))==33 and 'length(src)!=33L' in h,
 'promotion_requires_revalidation':'Execute novamente o perfil full' in guide and 'Não reutilize evidência' in guide,
 'wrapper_local_only':'git push' not in ps and 'upload' not in ps.lower(),
 'required_evidence_contract':all(x in r+ps+h for x in ['stage_results.csv','evidence_summary.json','testthat_results.csv','check_messages.txt','manual_review.csv','evidence_index.csv']),
}
report={'status':'PASS' if all(checks.values()) else 'FAIL','checks':checks,'counts':{'stages':len(stages),'manual_gates':len(manual)},'runtime':'NOT_RUN','limitations':['Lexical and file-inventory checks only; R and PowerShell runtime not tested.','No proof of package build, test or release readiness.']}
(ROOT/'STATIC_VALIDATOR_AUDIT_12C.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2));sys.exit(report['status']!='PASS')
