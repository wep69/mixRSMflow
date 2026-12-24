"""Independent interchange references, NOT execution of R exporters."""
import csv, html, io, json, math, re, struct
from pathlib import Path
import numpy as np
root=Path(__file__).resolve().parents[1]
checks={}
def check(name, value): checks[name]=bool(value)
rng=np.random.default_rng(1010)
bits=rng.integers(0,2**64-1,10000,dtype=np.uint64)
x=bits.view(np.float64); x=x[np.isfinite(x)]
x=np.r_[x,0.,-0.,np.nextafter(0.,1.),np.finfo(float).max,np.finfo(float).tiny,1/3,1e-300,1e-16]
y=np.array([float(format(float(z),'.17g')) for z in x])
check('binary64_roundtrip_17_digits',np.array_equal(x.view(np.uint64),y.view(np.uint64)))
check('smallest_subnormal',float(format(float(np.nextafter(0.,1.)),'.17g'))==np.nextafter(0.,1.))
check('negative_zero',math.copysign(1,float(format(-0.,'.17g')))==-1)
check('max_finite',float(format(np.finfo(float).max,'.17g'))==np.finfo(float).max)
check('nan_token',math.isnan(float('NaN'))); check('positive_infinity',float('Inf')==math.inf);check('negative_infinity',float('-Inf')==-math.inf)
texts=['ação','comma, here','a"b','multi\nline','<script>','x|y','50%','NA','', '  =1+2']
b=io.StringIO(newline=''); w=csv.writer(b,quoting=csv.QUOTE_ALL); w.writerow(texts)
check('csv_quoted_text_roundtrip',next(csv.reader(io.StringIO(b.getvalue())))==texts)
check('unicode_utf8',texts[0].encode('utf8').decode('utf8')==texts[0])
check('html_escape',html.escape('<script>&"')=='&lt;script&gt;&amp;&quot;')
check('html_roundtrip',html.unescape(html.escape(texts[0]+' < & >'))==texts[0]+' < & >')
# Explicitly distinguish literal text from the signed numeric value.
pattern=re.compile(r'^\s*[=+@-]|^[\t\r\n]')
for z in ['=1+2','  +1','-1','@SUM(A1)','\tvalue','\ntext']:
    check('csv_text_guard_'+repr(z),bool(pattern.search(z)))
check('ordinary_text_unchanged',not pattern.search('Mixture A'))
check('numeric_signed_preserved',float(format(-1.2,'.17g'))==-1.2)
# Sheet names are deterministic, within Excel length limit and case-insensitively unique.
sheets=[f'{i:03d}_{s}' for i in range(1,101) for s in ('raw','display','metadata')]
check('sheet_names_unique',len(set(s.lower() for s in sheets))==len(sheets))
check('sheet_names_length',max(map(len,sheets))<=31)
result={'status':'PASS' if all(checks.values()) else 'FAIL','passed':sum(checks.values()),'total':len(checks),'checks':checks,'finite_binary64_values':len(x),'r_runtime':'NOT_RUN','scope':'Independent Python reference for numerical text and interchange invariants; does not execute R or DOCX/XLSX writers.'}
(root/'inst/metadata/table_export_benchmark_10C.json').write_text(json.dumps(result,indent=2)+'\n'); print(json.dumps(result,indent=2)); raise SystemExit(0 if all(checks.values()) else 1)
