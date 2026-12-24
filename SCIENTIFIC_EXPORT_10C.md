# mixRSMflow 0.11.0.9003 \| Subfase 10C

## Escopo e decisões

Atualização cumulativa da versão 0.11.0.9002. Exportação sem reajuste,
reamostragem ou modificação dos objetos `mix_table`. Foram acrescentadas
`mix_export_table`, `mix_as_table`, `mix_export_bundle` e reformulada
`mix_report`. Quatro dependências opcionais em Suggests: openxlsx,
officer, flextable, gt. Nenhuma dependência obrigatória adicional. A
documentação pública das interfaces foi consultada:
<https://ycphs.github.io/openxlsx/reference/writeData.html>,
<https://davidgohel.github.io/flextable/reference/add_footer_lines.html>
e <https://gt.rstudio.com/reference/tab_source_note.html>. Nenhuma nova
inferência é atribuída a Cornell.

| Formato | Conteúdo | Restrição |
|----|----|----|
| CSV | Uma tabela bruta, 17 algarismos significativos para valores numéricos comuns | Sem esquema de tipos; texto protegido por apóstrofo por padrão; NA pode ser ambíguo na leitura |
| XLSX | Abas raw, display e metadata de cada tabela | Precisão numérica do Excel; NA vazio; Inf, -Inf e NaN como texto |
| DOCX | Tabelas editáveis formatadas com notas | officer e flextable; tabelas largas podem exigir diagramação |
| HTML, MD | Tabelas formatadas, títulos e notas | HTML estático sem dependência adicional |
| TEX | Fragmento tabular com escape de caracteres | Requer preâmbulo e compilação externos |
| RDS | Objetos originais completos | Formato R, usar somente arquivos confiáveis |
| QMD | Fonte de relatório, sem execução | Renderização externa não testada |

O bundle reúne tabelas, RDS, figuras existentes ggplot ou htmlwidgets e
informação de sessão. Gráficos base nativos não são aceitos pelo bundle;
exportá-los pelo mix_plot. A apresentação do relatório agora usa
mix_table e inclui mensagens de seções indisponíveis. A busca
exploratória legada permanece como padrão e pode ser desativada por
auto_optimize=FALSE. Não há certificação do ótimo global. A
internacionalização cobre títulos e tabelas gerados; rótulos originais e
idioma de tabelas fornecidas são preservados. O relatório HTML contém
tabelas HTML reais. DOCX/PDF de relatório usam R Markdown e Pandoc; PDF
requer LaTeX. A função de exportação de tabelas DOCX usa
officer/flextable, sem Pandoc. O QMD é fonte estática, não relatório
executado. Nenhum arquivo DOCX/XLSX/PDF foi gerado por R neste ambiente.

## Evidência

Benchmark Python independente: 21/21 verificações, incluindo 9.997
valores finitos IEEE binary64 recuperados com 17 algarismos
significativos, limites, caracteres especiais e proteção textual CSV.
Isso verifica referências de intercâmbio, não a execução da
implementação R. Três auditorias estáticas passaram. Os testes R foram
escritos e não executados. As divergências metodológicas anteriores
permanecem registradas. A skill SCIENTIFIC_PACKAGE_BUILDER não foi
executada diretamente.

## Validação local no Windows 11

Extraia o snapshot para uma pasta sem caracteres problemáticos. Abra
R/RStudio e execute a partir da raiz do pacote:

``` r

install.packages(c("remotes", "testthat", "roxygen2", "rmarkdown", "openxlsx", "officer", "flextable", "gt", "svglite"))
remotes::install_deps(dependencies = TRUE)
# Em uma cópia de trabalho, regenerar a documentação e revisar as diferenças:
roxygen2::roxygenise()
# Instalar e executar testes com dependências opcionais presentes:
remotes::install_local(".", dependencies = FALSE, force = TRUE)
testthat::test_local(".", filter = "table-export-10C")
testthat::test_local(".")
```

Executar o R CMD build e R CMD check –as-cran conforme os scripts
existentes. Não promover a versão antes da validação. Confirmar abertura
em Word e Excel, tipos numéricos no XLSX, notas e caracteres especiais,
paginação e largura das tabelas. Testar PDF e DOCX com Pandoc e LaTeX
instalados, renderizar QMD com Quarto CLI. Validar exportação CSV com
texto potencialmente executável, NA, Inf, NaN e números muito pequenos;
comparar RDS via identical. Confirmar que HTML e seus assets viajam
juntos e que as tabelas não são substituídas por imagens. O teste
automatizado não substitui revisão visual. Revisar regressão de
mix_report em modelos simples e multirresposta. A validação visual e de
execução permanece NOT_RUN.

## Próxima fase 11

11A: auditoria e consolidação de documentação e referências; 11B:
vinhetas e exemplos integrados; 11C: cheatsheets, materiais didáticos e
benchmarks científicos consolidados. As etapas podem ser reordenadas
após auditoria do acervo.
