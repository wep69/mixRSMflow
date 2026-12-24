#!/usr/bin/env python3
"""Audit rendered material, offline links, API completeness and original evidence hashes. No R runtime."""
from pathlib import Path
import csv,hashlib,json,re,sys
from html.parser import HTMLParser
import fitz
root=Path(__file__).resolve().parents[1]; folder=root/'cheatsheet'
class Links(HTMLParser):
    def __init__(self):super().__init__();self.links=[]
    def handle_starttag(self,tag,attrs):
        if tag=='a':self.links.extend(v for k,v in attrs if k=='href')
reader=Links();reader.feed((folder/'index.html').read_text());
records=list(csv.DictReader((folder/'benchmark_catalog_11C.csv').open()));api=list(csv.DictReader((root/'inst/metadata/public_api_inventory.csv').open()));
individual=sorted(folder.glob('[0-9]*.pdf')); texts={};counts={};boundary_issues=[]
for p in individual:
    with fitz.open(p) as d:
        counts[p.name]=len(d);texts[p.name]='\n'.join(pg.get_text() for pg in d)
        for i,pg in enumerate(d):
            for b in pg.get_text('blocks'):
                if b[0]<0 or b[1]<0 or b[2]>pg.rect.width+.5 or b[3]>pg.rect.height+.5:boundary_issues.append([p.name,i+1,list(b[:4])])
with fitz.open(folder/'material_didatico_completo.pdf') as doc:combined=len(doc)
# Exact text from HTML source for all exported function identifiers; verify PDF as well.
api_html=(folder/'10-guia-api.html').read_text();api_pdf=texts['10-guia-api.pdf']
expected_jsons={p.name for p in (root/'inst/metadata').glob('*.json') if 'benchmark' in p.name or p.name=='bootstrap_diagnostics_08BR1.json'}
checks={'eleven_pdf_html_pairs':len(individual)==11 and all(p.with_suffix('.html').exists() for p in individual),'six_one_page_sheets_and_three_diagrams':all(counts[p.name]==1 for p in individual[:9]),'combined_page_count':combined==sum(counts.values()),'all_links_local_and_present':all(':' not in x and (folder/x).is_file() for x in reader.links),'all_api_in_html_and_pdf':all(r['function'] in api_html and r['function'] in api_pdf for r in api),'catalog_complete':{r['record'] for r in records}==expected_jsons and len(records)==len(expected_jsons),'historical_hashes_match':all(hashlib.sha256((root/'inst/metadata'/r['record']).read_bytes()).hexdigest()==r['sha256'] for r in records),'known_discrepancies_retained':any(r['record']=='publication_biplot_benchmark_09C.json' and r['passed']=='18' and r['total']=='19' for r in records) and all(any(r['record']==name and r['status'] in ('DISCREPANCIA','REVIEW_REQUIRED') for r in records) for name in ['cornell_faces_benchmark.json','cornell_candidates_benchmark.json']),'pdf_text_within_page':not boundary_issues,'runtime_explicit':all('NOT_RUN' in t for t in texts.values())}
res={'status':'PASS' if all(checks.values()) else 'FAIL','checks':checks,'pages':counts,'combined_pages':combined,'api_entries':len(api),'historical_records':len(records),'boundary_issues':boundary_issues,'limitations':['PDF bounding-box and text checks supplement visual review, not R execution.','Historical references were not rerun.']}
(root/'STATIC_TEACHING_AUDIT_11C.json').write_text(json.dumps(res,indent=2,ensure_ascii=False)+'\n');print(json.dumps(res,indent=2));sys.exit(res['status']!='PASS')
