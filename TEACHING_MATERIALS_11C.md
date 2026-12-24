# mixRSMflow 0.12.0.9003 \| Subfase 11C

## Entrega

Seis cheatsheets temáticos (fluxo geral, delineamentos,
modelos/inferência, binárias/ternárias, otimização/bootstrap,
gráficos/tabelas); três fluxogramas didáticos (fluxo, seleção de
modelos, seleção de gráficos); guia bilíngue da API com 80 funções e
catálogo histórico de 26 registros numéricos. Cada material tem HTML
offline e PDF. O PDF unificado contém 19 páginas A4 paisagem.
`cheatsheet/index.html` é a entrada offline. Os materiais estão no
snapshot de desenvolvimento, excluídos do build do pacote pela regra
preexistente `^cheatsheet$`.

## Proveniência e reprodução

- API, títulos em inglês, argumentos e exemplos consultados no snapshot
  11B: páginas Rd, vinhetas, scripts de exemplos e inventário público.
  As descrições portuguesas do índice são sínteses editoriais.
- Os exemplos didáticos são adaptações e não foram executados em R; não
  são resultados experimentais. As fontes científicas permanecem nos
  arquivos BibTeX/RIS do pacote e na matriz de rastreabilidade de
  Cornell (2002). Não foi feita nova verificação externa nesta rodada.
- `python tools/build_teaching_11C.py` (Python, WeasyPrint, PyMuPDF;
  fonte DejaVu Sans instalada) recompõe o material.
  `python tools/teaching_audit_11C.py` confere 10 propriedades. Não são
  dependências R.
- Catálogo CSV conserva hash SHA-256 de cada JSON. Não se agregam
  contagens de testes heterogêneos. Nenhum benchmark foi reexecutado. A
  discrepância de Cornell 4.65 e 09C (18/19) permanece aberta; ver
  `inst/metadata/open_gates_11A.csv`.

## Validação realizada

- Quatro auditores estáticos executados e aprovados: estrutura, chamadas
  da API (2.623 chamadas, 3.348 argumentos nomeados), Rd e documentação.
  Auditor adicional dos materiais: 10/10 propriedades aprovadas.
- Renderização real de 11 PDFs individuais (19 páginas) e montagem do
  PDF completo. Inspeção visual de mosaico de todas as páginas e
  verificação programática de limites de texto, links offline, presença
  dos 80 nomes no HTML e PDF e hashes dos 26 registros.
- Comparação de SHA-256 dos 222 arquivos em R/, man/, vignettes/ e
  tests/ com o snapshot 11B: todos idênticos. Nenhuma mudança nos
  métodos estatísticos. Permanecem 80 funções, 30 métodos S3, 291
  definições R, 33 vinhetas e 36 arquivos de testes.

## Limitações e próxima fase

R/Rscript não disponível. Não houve execução de exemplos, testes,
vinhetas, gráficos do pacote ou R CMD check. Os PDFs/HTML criados são
materiais didáticos independentes, não renderizações das 33 vinhetas. A
tradução integral das vinhetas e da ajuda permanece fora desta rodada;
fichas e fluxogramas têm títulos e sínteses bilíngues, guia da API tem
descrições em ambos os idiomas. Não se certifica compatibilidade com
rsmFlow. A validação visual foi dos materiais PDF, não dos gráficos
produzidos pelo pacote. As skills científicas específicas não foram
executadas diretamente.

Próxima fase 12: 12A (testes de integração e matriz de cobertura), 12B
(validação numérica e regressões), 12C (preparação do ambiente e gates
de validação local Windows 11). O lançamento 1.0.0 continua condicionado
à aprovação local e à resolução ou delimitação documentada das
pendências.
