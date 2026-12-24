#!/usr/bin/env python3
"""Text-only documentation inventory. Does not parse or execute R."""
from pathlib import Path
import re,csv,json,sys
ROOT=Path(__file__).resolve().parents[1]
def read(p):return p.read_text(encoding='utf-8')
# use helpers from prior auditor without running it or writing its results
ctx={'__file__':str(ROOT/'tools/static_rd_audit.py')}
exec(read(ROOT/'tools/static_rd_audit.py').split('ns=(ROOT')[0],ctx)
argnames,bal=ctx['argnames'],ctx['bal']
ns=read(ROOT/'NAMESPACE'); exports=sorted(re.findall(r'^export\(([^)]+)\)',ns,re.M))
source={}
for p in sorted((ROOT/'R').glob('*.R')):
 t=read(p)
 for m in re.finditer(r'(?m)^([\w.]+)\s*<-\s*function\s*\(',t):
  if m.group(1) in exports:source.setdefault(m.group(1),[]).append((p,argnames(bal(t,m.end()-1))))
vigs={p.stem:read(p) for p in (ROOT/'vignettes').glob('*.Rmd')}
tests={p.name:read(p) for p in (ROOT/'tests/testthat').glob('*.R')}
site=read(ROOT/'_pkgdown.yml'); issues=[]; rows=[]
for n in exports:
 p=ROOT/'man'/f'{n}.Rd'; t=read(p) if p.exists() else ''
 items={x.strip() for z in re.findall(r'\\item\{([^}]+)\}',t) for x in z.split(',')}
 defs=source.get(n,[]); args=defs[0][1] if defs else []
 missing=sorted(set(args)-items)
 u=re.search(r'\\usage\{',t); m=re.search(re.escape(n)+r'\s*\(',t[u.end():]) if u else None
 usage=argnames(bal(t,u.end()+m.end()-1)) if m else []
 listed=bool(re.search(r'(?<![\w.])'+re.escape(n)+r'(?![\w.])',site))
 has_alias=('\\alias{'+n+'}') in t
 if len(defs)!=1 or not p.exists() or args!=usage or missing or not listed or not has_alias:issues.append({'function':n,'definition_count':len(defs),'missing_arguments':missing,'usage_match':args==usage,'pkgdown':listed,'alias':has_alias})
 pattern=r'(?<![\w.])'+re.escape(n)+r'\s*\('
 rows.append({'function':n,'source':str(defs[0][0].relative_to(ROOT)) if defs else '', 'help':str(p.relative_to(ROOT)),'arguments':';'.join(args),'arguments_documented':not missing,'usage_match':args==usage,'pkgdown_listed':listed,'examples_present':bool(re.search(r'\\examples\{',t)),'vignette_mentions':';'.join(sorted(k for k,v in vigs.items() if re.search(pattern,v))),'test_mentions':';'.join(sorted(k for k,v in tests.items() if re.search(pattern,v))),'runtime':'NOT_RUN'})
with (ROOT/'inst/metadata/public_api_inventory.csv').open('w',newline='',encoding='utf-8') as h:
 w=csv.DictWriter(h,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
D=read(ROOT/'DESCRIPTION'); ver=re.search(r'^Version: (.+)$',D,re.M)[1]
with (ROOT/'inst/metadata/dependency_manifest.csv').open() as f: deps={r['package']:r['role'] for r in csv.DictReader(f)}
declared={}
for k in ['Depends','Imports','Suggests']:
 m=re.search(r'^'+k+r':(.*(?:\n[ \t].*)*)',D,re.M)
 for n in re.findall(r'(?:^|,)\s*([A-Za-z][\w.]*)',m[1].replace('\n','')):declared[n]=k
b=read(ROOT/'references/package_references.bib');r=read(ROOT/'references/package_references.ris')
with (ROOT/'inst/metadata/reference_verification.csv').open() as f: refs=list(csv.DictReader(f))
bib_keys=re.findall(r'^@\w+\{([^,]+),',b,re.M);bd=[x.lower() for x in re.findall(r'doi\s*=\s*\{([^}]+)\}',b)];rd=[x.lower() for x in re.findall(r'^DO  - (.*)$',r,re.M)];cd=[x['DOI'].lower() for x in refs]
article_names=re.findall(r'^  - (v\d\d-\S+)\s*$',site,re.M)
checks={'version_cff':f'version: {ver}' in read(ROOT/'CITATION.cff'),'version_readme':f'**{ver}**' in read(ROOT/'README.md'),'version_news':read(ROOT/'NEWS.md').startswith(f'# mixRSMflow {ver}'),'version_status':read(ROOT/'PROJECT_STATUS.md').startswith(f'# mixRSMflow {ver}'),'dependency_manifest_matches':deps==declared,'bibliography_keys_match':set(bib_keys)=={x['citation_key'] for x in refs} and len(bib_keys)==len(refs),'doi_sets_match':sorted(bd)==sorted(rd)==sorted(cd),'bibliography_counts_match':len(bib_keys)==r.count('TY  - ')==len(refs),'installed_bibliography_matches':all((ROOT/'references'/x).read_bytes()==(ROOT/'inst/references'/x).read_bytes() for x in ['package_references.bib','package_references.ris']),'vignette_index_matches':sorted(article_names)==sorted(vigs),'current_runtime_status_explicit':'NOT_RUN in R for this version' in read(ROOT/'README.md')}
res={'status':'PASS' if all(checks.values()) and not issues else 'FAIL','version':ver,'counts':{'exports':len(rows),'arguments':sum(len(x['arguments'].split(';')) if x['arguments'] else 0 for x in rows),'documented_arguments':sum(x['arguments_documented'] for x in rows),'examples_present':sum(x['examples_present'] for x in rows),'vignette_mentions':sum(bool(x['vignette_mentions']) for x in rows),'test_mentions':sum(bool(x['test_mentions']) for x in rows),'vignettes':len(vigs),'references':len(refs),'declared_dependencies':len(declared)},'checks':checks,'issues':issues,'dependencies_diff':{'missing':sorted(set(declared)-set(deps)),'extra':sorted(set(deps)-set(declared))},'functions_without_vignette_mentions':[x['function'] for x in rows if not x['vignette_mentions']],'functions_without_test_mentions':[x['function'] for x in rows if not x['test_mentions']],'functions_without_examples':[x['function'] for x in rows if not x['examples_present']],'limitations':['Textual check only. A mention is not proof of executed test coverage. Argument names, not all defaults or semantic content, checked. Bibliography DOI equality is not independent verification of every bibliographic field. R runtime NOT_RUN.']}
(ROOT/'STATIC_DOCUMENTATION_AUDIT_12B.json').write_text(json.dumps(res,indent=2,ensure_ascii=False)+'\n',encoding='utf-8'); print(json.dumps(res,indent=2));sys.exit(res['status']!='PASS')
