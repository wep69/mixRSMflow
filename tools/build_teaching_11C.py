#!/usr/bin/env python3
"""Build offline teaching material from the actual source inventory. Python + WeasyPrint; does not execute R."""
import csv, json, re, html, hashlib
from pathlib import Path
from weasyprint import HTML
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'cheatsheet'; OUT.mkdir(exist_ok=True)
VER=re.search(r'^Version: (.+)$',(ROOT/'DESCRIPTION').read_text(),re.M)[1]
E=html.escape
CSS='''@page {size:A4 landscape;margin:12mm 14mm 13mm; @bottom-left {content:"mixRSMflow | reference material | R NOT_RUN";font-size:8pt;color:#526477} @bottom-right {content:counter(page) " / " counter(pages);font-size:8pt;color:#526477}} *{box-sizing:border-box} body{font-family:DejaVu Sans,sans-serif;color:#172d40;font-size:11pt;line-height:1.42;max-width:1250px;margin:18px auto;padding:0 18px} @media print{body{margin:0;padding:0;max-width:none}} h1{font-size:24pt;line-height:1.1;margin:4px 0 6px;color:#123950} h2{font-size:13pt;margin:0 0 5px;color:#12665c} h3{font-size:11pt;margin:8px 0 4px} p{margin:4px 0 8px} .kicker{font-size:9pt;letter-spacing:1.6px;color:#12665c;font-weight:bold;text-transform:uppercase} .lead{color:#526477;font-size:10pt;margin-bottom:12px} .grid{display:table;width:100%;table-layout:fixed;border-spacing:8px} .pair{display:table-row} .cell{display:table-cell;width:50%;padding:10px 13px;border:1px solid #b8cdd1;border-radius:6px;vertical-align:top;background:#f7faf9} pre{font-family:DejaVu Sans Mono,monospace;font-size:9.5pt;white-space:pre-wrap;overflow-wrap:break-word;background:#eaf1f3;padding:7px;margin:6px 0;border-radius:4px} code{font-family:DejaVu Sans Mono,monospace;font-size:.9em;color:#123950} .note{background:#f3eee2;border-left:4px solid #a66c28;padding:8px 12px;margin-top:9px;font-size:9pt} .en{color:#4e6270;font-size:9pt} table{border-collapse:collapse;width:100%;font-size:9.2pt;table-layout:fixed} th{background:#123950;color:white;text-align:left} td,th{padding:5px 7px;border-bottom:1px solid #c9d5da;overflow-wrap:break-word;vertical-align:top} tr:nth-child(even) td{background:#f3f7f8} tr{break-inside:avoid} thead{display:table-header-group} .step{padding:11px;border:1px solid #a9c4c4;background:#f0f7f6;border-radius:6px;margin:5px 0} .step strong{color:#12665c} .arrow{text-align:center;font-size:14pt;color:#12665c;margin:0;line-height:1.1} .flow{display:table;width:100%;table-layout:fixed;border-spacing:9px} .lane{display:table-cell;vertical-align:top;width:33.33%} .small{font-size:8pt;color:#526477} .page{break-before:page} a{color:#12665c} @media screen and (max-width:720px){.grid,.pair,.cell,.flow,.lane{display:block;width:100%}.cell{margin-bottom:8px} table{table-layout:auto}}'''
def write(stem,title,subtitle,body,kicker='Ficha de referência | Quick reference'):
    s=f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>{E(title)}</title><style>{CSS}</style></head><body><div class="kicker">{E(kicker)} · {VER}</div><h1>{E(title)}</h1><p class="lead">{E(subtitle)}</p>{body}</body></html>'
    p=OUT/(stem+'.html');p.write_text(s,encoding='utf-8');HTML(filename=str(p)).write_pdf(str(OUT/(stem+'.pdf')))
def cell(title,pt,code,en):
    return f'<div class="cell"><h2>{E(title)}</h2><p>{E(pt)}</p><pre>{E(code)}</pre><p class="en">{E(en)}</p></div>'
def sheet(stem,title,subtitle,cards,note):
    body='<div class="grid">'+''.join('<div class="pair">'+''.join(cell(*x) for x in cards[i:i+2])+'</div>' for i in range(0,len(cards),2))+'</div><div class="note">'+E(note)+'</div>'
    write(stem,title,subtitle,body)
sheet('01-fluxo-geral','Fluxo geral / General workflow','Da especificação à decisão científica | From specification to reporting',[
('01 · Especificar / Specify','Defina componentes, soma e limites antes do experimento.','library(mixRSMflow)\nsp <- mix_spec(c("A", "B", "C"))\nd <- mix_demo_data("mixture", n_rep=3,\n                   seed=12)','Use reproducible simulated data for learning.'),
('02 · Ajustar / Fit','Compare modelos estimáveis e confira a estrutura de erro.','f <- mix_fit("response", d, sp)\nmix_anova(f)\nmix_diagnose(f)','Inspect lack of fit, residuals and experimental units.'),
('03 · Interpretar / Interpret','Examine trajetórias e predições antes de otimizar.','mix_effects(f, type="cox")\nmix_plot(f, "ternary_filled")\nopt <- mix_optimize(f, goal="maximize")','A numerical optimum is not automatically a scientific recommendation.'),
('04 · Comunicar / Report','Separe dados numéricos, apresentação e metadados.','tab <- mix_table(f, "coefficients")\nmix_export_table(tab, "results.html")\nutils::sessionInfo()','Record package version, limits, seed and uncertainty.')], 'Amostras simuladas. Exemplos transcritos/adaptados da API e vinhetas; execução em R pendente. Consulte v01, v11 e v30.')
sheet('02-delineamentos','Delineamentos / Experimental designs','Região viável, informação e unidades experimentais | Feasibility and information',[
('01 · Região / Region','Os limites devem ser compatíveis com a soma dos componentes.','sp <- mix_spec(c("A","B","C"),\n               lower=.05, upper=.8)\nmix_vertices(sp)\nmix_candidates(sp)','Check feasibility before choosing a design.'),
('02 · Clássicos / Classical','Use lattice ou centroid para regiões adequadas; vértices extremos para restrições.','de <- mix_design(sp,"extreme_vertices")\nmix_plot(de, "design")\n# Inspect rank; a linear basis is a starting point.\nmix_design_eval(de,model="scheffe_linear")','Inspect rank and prediction-variance criteria.'),
('03 · Ótimos / Optimal','O critério D favorece informação; I enfatiza variância média de predição.','op <- mix_optimal_design(sp,\n  runs=12, criterion="D", seed=12)\nmix_design_eval(op)','Finite candidate support; heuristic search is not a global certificate.'),
('04 · Dependência / Dependence','Defina blocos, parcelas principais, processo e quantidade pelo delineamento.','?mix_block_design\n?mix_split_plot_design\n?mix_design_runs\n?mix_fit_amount','Randomization and true replication follow experimental units.')], 'Não confundir número de componentes com dimensão efetiva. Consulte v02, v03, v05, v08 e v13. Código em R não executado.')
sheet('03-modelos-inferencia','Modelos e inferência / Models and inference','Escolha da base e avaliação do ajuste | Model basis and diagnostics',[
('01 · Scheffé','O modelo linear não inclui intercepto livre quando a soma é fixa.','f1 <- mix_fit("response",d,sp,\n              model="scheffe_linear")\nf2 <- mix_fit("response",d,sp,\n              model="scheffe_quadratic")','Use d and sp from sheet 01.'),
('02 · Diagnóstico / Diagnostics','Avalie posto, falta de ajuste quando estimável, resíduos e influência.','mix_compare(f1,f2)\nmix_anova(f2)\nmix_diagnose(f2)\nmix_table(f2,"diagnostics")','Do not choose a model solely from p-values.'),
('03 · Estruturas / Structures','GLM para famílias adequadas; GLS e mistos para dependência modelada.','?mix_fit\n?mix_fit_gls\n?mix_fit_mixed\n?mix_fit_bayes','Use the appropriate error model; optional backends required.'),
('04 · Predição / Prediction','IC da média e IP de nova observação são diferentes.','mix_predict(f2,interval="confidence")\nmix_predict(f2,interval="prediction")\nmix_table(f2,"coefficients")','Prediction intervals are Gaussian only; check method scope.')], 'Ajustes e inferência dependem de pressupostos e estimabilidade. Consulte v04, v09, v13 e v28. Exemplos não executados em R.')
sheet('04-binarias-ternarias','Misturas binárias e ternárias / Binary and ternary mixtures','Escolha gráfica pela dimensão efetiva | Select plots by effective dimension',[
('01 · Binária / Binary','Use uma coordenada independente; a outra é complementar.','sp2 <- mix_spec(c("A","B"))\nb <- data.frame(A=rep(seq(0,1,.25),each=2))\nb$B <- 1-b$A\nb$y <- with(b,2*A+4*B+3*A*B)+c(-.1,.1)\nf <- mix_fit("y",b,sp2)','Simulated binary experiment.'),
('02 · Curva / Curve','Dados observados, IC pontual, IP e desvio da aditividade.','mix_plot(f,"binary_confidence")\nmix_plot(f,"binary_prediction")\nmix_plot(f,"binary_blending")','Restricted blending reference uses feasible endpoints.'),
('03 · Ternária / Ternary','Contornos interpolados por triângulos na região poliédrica.','# f2: three-component fit from sheet 03\nmix_plot(f2,"ternary_filled")\nmix_plot(f2,"ternary_points")','Finite points are not a continuous conformity map.'),
('04 · Processo / Process','Uma variável de processo acrescenta uma coordenada independente.','?mix_binary_process_data\n?mix_fit_amount\n# For a fitted binary process model fp:\n# mix_plot(fp,"binary_process_contour")','Fix other process variables; check joint experimental support.')], 'Consulte v22–v27. Curvas e superfícies não implicam extrapolação segura. Exemplos não executados em R.')
sheet('05-otimizacao-bootstrap','Otimização e bootstrap / Optimization and uncertainty','Distinguir objetivo nominal, estabilidade e conformidade | Decision under uncertainty',[
('01 · Ótimo / Optimum','Maximizar, minimizar, atingir alvo ou minimizar custo sob limites.','# f: fit from sheet 01\nop <- mix_optimize(f,goal="maximize",\n                   seed=123)\nmix_table(op,"optimum")','Hybrid search is heuristic; check feasibility.'),
('02 · Bootstrap','Use reamostragem coerente com as unidades independentes.','bt <- mix_bootstrap(f,B=1000,\n                    method="parametric",seed=123)\nbt$intervals\n?mix_mixed_bootstrap','BCa scope is limited; inspect failure counts.'),
('03 · Multirresposta / Multiple responses','Combine metas, restrições, custo e pesos de importância.','?mix_multi_fit\n?mix_multiopt\n?mix_compromise\n?mix_multi_bootstrap','Resample aligned response vectors jointly.'),
('04 · Conformidade / Conformity','A frequência de seleção não é probabilidade de uma nova unidade atender às especificações.','# mo: result of mix_multiopt()\n# cf <- mix_conformity(mo,B=2000,\n#        type="future",min_probability=.95)\n?mix_conformity','Predictive conformity is approximate and conditional on model assumptions.')], 'Aumente B após verificar estabilidade Monte Carlo. Ótimos bootstrap e Pareto usam suporte finito; não confundir com cobertura frequentista. Consulte v16–v21 e v26.')
sheet('06-graficos-tabelas','Gráficos e tabelas / Graphics and tables','Apresentação editorial separada do cálculo | Scientific communication',[
('01 · Gráficos / Plots','Escolha a geometria, mostre observações e indique unidades.','# f: fit from sheet 01\np <- mix_plot(f,"ternary_filled",\n              language="pt")\nmix_export_plot(p,"figure.pdf")','Use vector files when supported; inspect labels.'),
('02 · Tabelas / Tables','Dados originais e apresentação formatada são separados.','t <- mix_table(f,"coefficients",\n               language="pt",digits=4)\nt$data\nt$display','Do not infer precision from rounded display.'),
('03 · Exportar / Export','RDS preserva o objeto; CSV e Excel têm limitações.','mix_export_table(t,"table.rds")\nmix_export_table(t,"table.html")\n# Optional dependencies:\n# mix_export_table(t,"table.docx")','DOCX and XLSX require optional packages; inspect outputs.'),
('04 · Relatório / Report','Conserve arquivos de sessão e metadados.','mix_export_bundle(list(t),tempdir(),\n                  plots=list(p))\n?mix_report\nutils::sessionInfo()','Do not claim a report is validated until rendered and inspected.')], 'Consulte v10, v24, v28–v30. A renderização das figuras e exportações pelo pacote R ainda não foi validada.')
def flow(stem,title,subtitle,lanes,note):
    out='<div class="flow">'
    for heading,steps in lanes:
        out+='<div class="lane"><h2>'+E(heading)+'</h2>'
        out+='<p class="arrow">↓</p>'.join(f'<div class="step"><strong>{E(a)}</strong><p>{E(b)}</p><p class="small">{E(c)}</p></div>' for a,b,c in steps)+'</div>'
    out+='</div><div class="note">'+E(note)+'</div>'
    write(stem,title,subtitle,out,'Fluxograma didático | Teaching diagram')
flow('07-fluxograma-analise','Da pergunta à decisão / Analysis pathway','Fluxo da esquerda para a direita; cada coluna é uma etapa. Reavaliar se diagnóstico ou viabilidade falharem.',[
('1 · Planejar / Plan',[('Pergunta e unidades','Definir resposta, componentes, restrições, processo, repetições.','mix_spec'),('Região viável','Checar limites, dimensão e possíveis pontos extremos.','mix_region · mix_vertices'),('Delineamento','Escolher modelo candidato, randomização e blocos.','mix_design · mix_optimal_design')]),
('2 · Modelar / Model',[('Ajustar','Escolher família, base e estrutura de erro.','mix_fit · mix_fit_mixed · mix_fit_gls'),('Diagnosticar','Posto, falta de ajuste, resíduos e dependência.','mix_diagnose · mix_compare'),('Interpretar','Predições e efeitos em trajetórias viáveis.','mix_predict · mix_effects')]),
('3 · Decidir / Decide',[('Otimizar','Limites de resposta, custo, desejabilidade e Pareto.','mix_optimize · mix_multiopt'),('Quantificar incerteza','Escolher reamostragem e avaliar falhas.','mix_bootstrap · mix_conformity'),('Comunicar','Relatar métodos, limitações, dados e sessão.','mix_table · mix_export_bundle')])], 'Fluxo conceitual: não substitui avaliação científica do delineamento, validação externa ou confirmação experimental da formulação.')
flow('08-fluxograma-modelos','Escolha dos modelos / Model selection','Três caminhos a partir da estrutura observacional; não são regras automáticas.',[
('Independentes / Independent',[('Resposta contínua','Gaussian LM se pressupostos adequados.','mix_fit, Scheffé linear/quadrático'),('Resposta não gaussiana','Escolher família e ligação apropriadas.','mix_fit(family=...)'),('Comparar','Estimabilidade, diagnóstico, plausibilidade e ajuste.','mix_compare · mix_diagnose')]),
('Dependentes / Dependent',[('Estrutura de covariância','GLS para dependência explicitamente modelada.','mix_fit_gls'),('Blocos / parcelas','Modelo misto conforme unidades e fatores aleatórios.','mix_fit_mixed'),('Incerteza','Bootstrap paramétrico ou conglomerados, se admissível.','mix_mixed_bootstrap')]),
('Extensões / Extensions',[('Processo e quantidade','Separar proporção, processo e quantidade total.','mix_fit · mix_fit_amount'),('Múltiplas respostas','Ajustar respostas alinhadas; preservar dependência.','mix_multi_fit · mix_multi_bootstrap'),('Modelos alternativos','Investigar bases alternativas e backends opcionais.','mix_basis · mix_fit_bayes · mix_bo')])], 'Não usar valor p isolado para escolher modelo. Verificar escopo específico: GLMM, bootstrap misto multirresposta e cobertura ainda não certificados.')
flow('09-fluxograma-graficos','Escolha das visualizações / Plot selection','Geometria da composição e natureza da quantidade exibida.',[
('Composição / Composition',[('Dimensão efetiva 1','Curvas binárias com eixo complementar quando aplicável.','binary_response · binary_confidence'),('Dimensão efetiva 2','Contorno ternário para três componentes livres.','ternary_filled · ternary_points'),('Quatro ou mais','Tetraedro, fatias ou perfis conforme o suporte.','tetrahedron_points · slice_ternary')]),
('Processo / Process',[('Binária + processo','Duas coordenadas independentes.','binary_process_contour'),('Superfície / malha','Fixar níveis restantes; verificar suporte conjunto.','binary_process_surface · wireframe'),('Quantidade','Variação da quantidade total além da composição.','binary_amount_surface')]),
('Decisão / Decision',[('Ótimo e custo','Exibir candidatos, restrições e objetivo.','binary_optimum · binary_cost'),('Conformidade e Pareto','Manter suporte finito sem interpolação indevida.','binary_conformity · pareto_frequency'),('Exportação','PDF/SVG vetorial quando suportado; HTML para widget.','mix_export_plot')])], 'Mapas interpolados de resposta não equivalem a regiões contínuas certificadas. Figura didática, não resultado experimental.')
# Bilingual navigation of the actual 80 API entries, with original English Rd titles.
rows=list(csv.DictReader((ROOT/'inst/metadata/public_api_inventory.csv').open(encoding='utf-8')))
body='<p>Índice alfabético de funções públicas. Consulte <code>?nome_da_funcao</code> para assinatura, argumentos, exemplos e limitações. / Alphabetical index of exported functions; use R help for arguments and scope.</p>'
pt={r['function']:r['purpose_pt'] for r in csv.DictReader((OUT/'api_purpose_pt.csv').open(encoding='utf-8'))}
assert set(pt)=={r['function'] for r in rows}
for start in range(0,len(rows),10):
    if start:body+='<div class="page"></div><h2>Índice de funções / Function index</h2>'
    body+='<table><col style="width:25%"><col style="width:48%"><col style="width:27%"><thead><tr><th>Função / Function</th><th>Finalidade / Purpose (original Rd title)</th><th>Primeira vinheta / First vignette</th></tr></thead><tbody>'
    for r in rows[start:start+10]:
        rd=(ROOT/r['help']).read_text();title=re.search(r'\\title\{([^}]+)\}',rd)[1]
        body+=f'<tr><td><code>{E(r["function"])}</code></td><td>{E(pt[r["function"]])}<br><span class="small">{E(title)}</span></td><td>{E(r["vignette_mentions"].split(";")[0])}</td></tr>'
    body+='</tbody></table>'
body+='<div class="note">80 funções documentadas textualmente; R NOT_RUN. Os exemplos não são certificados por este índice. / Textual documentation is not runtime certification.</div>'
write('10-guia-api','Guia rápido da API / API quick guide','80 funções públicas · descrições em português e títulos originais em inglês',body,'Manual de referência | Reference manual')
# Consolidate original records without inventing a uniform denominator.
meta=ROOT/'inst/metadata'; records=[]
for p in sorted(meta.glob('*.json')):
    if 'benchmark' not in p.name and p.name!='bootstrap_diagnostics_08BR1.json':continue
    d=json.loads(p.read_text()); checks=d.get('checks'); total=d.get('total',d.get('checks_total',d.get('n_checks',d.get('count')))); passed=d.get('passed',d.get('checks_passed'))
    if isinstance(checks,dict) and all(isinstance(v,bool) for v in checks.values()):total=len(checks);passed=sum(checks.values())
    if isinstance(checks,list) and all(isinstance(v,dict) and isinstance(v.get('passed'),bool) for v in checks):total=len(checks);passed=sum(v['passed'] for v in checks)
    if passed is None and d.get('status')=='PASS' and isinstance(total,int):passed=total
    status=d.get('status','REGISTRO_SEM_STATUS')
    if passed is not None and total is not None:status='PASS' if passed==total else 'DISCREPANCIA'
    if p.name=='cornell_candidates_benchmark.json':status='DISCREPANCIA'
    records.append(dict(record=p.name,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),status=status,passed='' if passed is None else passed,total='' if total is None else total,r_runtime='NOT_RUN',note='Registro histórico, não reexecutado na 11C' if not ('DISCREP' in status or 'REVIEW' in status) else 'Divergência mantida; consultar registro original e gates G04/G05'))
with (OUT/'benchmark_catalog_11C.csv').open('w',newline='',encoding='utf-8') as f:
    w=csv.DictWriter(f,fieldnames=list(records[0]));w.writeheader();w.writerows(records)
body='<p>Catálogo de evidências históricas da pasta <code>inst/metadata</code>. Contagens são preservadas apenas quando explicitamente registradas ou dedutíveis de verificações booleanas. Não somar resultados de naturezas distintas.</p>'
for start in range(0,len(records),13):
    if start:body+='<div class="page"></div><h2>Registros / Records</h2>'
    body+='<table><col style="width:52%"><col style="width:28%"><col style="width:20%"><thead><tr><th>Registro JSON</th><th>Situação histórica</th><th>Aprovadas / total</th></tr></thead><tbody>'
    for r in records[start:start+13]:body+=f'<tr><td>{E(r["record"])}</td><td>{E(r["status"])}</td><td>{r["passed"]}/{r["total"]}</td></tr>' if r['total']!='' else f'<tr><td>{E(r["record"])}</td><td>{E(r["status"])}</td><td>Não comparável</td></tr>'
    body+='</tbody></table>'
body+='<div class="note">Cornell 4.65: 550 vs 567 arestas e 683 vs 685 faces. Biplot 09C: 18/19, divergência de coeficientes arredondados e sinal na equação 8.82. Gates G04/G05 permanecem abertos. R NOT_RUN. Nenhum benchmark foi reexecutado nesta etapa.</div>'
write('11-catalogo-benchmarks','Catálogo de benchmarks / Benchmark catalogue',f'{len(records)} registros históricos · referências independentes, não testes do pacote R',body,'Rastreabilidade científica | Scientific evidence')
# Standalone HTML landing page; all paths relative, no external assets.
links=[]
for p in sorted(OUT.glob('[0-9]*.html')):
    title=re.search(r'<title>(.*?)</title>',p.read_text())[1];links.append(f'<tr><td>{title}</td><td><a href="{p.name}">HTML</a></td><td><a href="{p.stem}.pdf">PDF</a></td></tr>')
(OUT/'index.html').write_text(f'<!doctype html><html lang="pt-BR"><meta charset="utf-8"><title>mixRSMflow material didático</title><style>{CSS}</style><body><h1>mixRSMflow | Material didático</h1><p>Versão {VER} · Offline · R NOT_RUN</p><table><thead><tr><th>Material</th><th>HTML</th><th>PDF</th></tr></thead><tbody>{"".join(links)}</tbody></table><p><a href="benchmark_catalog_11C.csv">Catálogo CSV</a></p><p>Os códigos são exemplos documentais, não resultados executados. Consulte os arquivos de origem e as 33 vinhetas para detalhes.</p></body></html>',encoding='utf-8')
print(f'{len(records)} benchmark records; {len(rows)} API rows; {len(links)} paired materials')
# Consolidated printable copy; individual files remain available.
import fitz
combined=fitz.open()
for p in sorted(OUT.glob('[0-9]*.pdf')):
    with fitz.open(p) as source: combined.insert_pdf(source)
combined.set_metadata({'title':f'mixRSMflow {VER} - Material didático','subject':'Cheatsheets, teaching diagrams, API guide and historical evidence catalogue'})
combined.save(OUT/'material_didatico_completo.pdf'); combined.close()
idx=OUT/'index.html';idx.write_text(idx.read_text().replace('<p><a href="benchmark_catalog_11C.csv">','<p><a href="material_didatico_completo.pdf">PDF completo para impressão</a></p><p><a href="benchmark_catalog_11C.csv">'),encoding='utf-8')
