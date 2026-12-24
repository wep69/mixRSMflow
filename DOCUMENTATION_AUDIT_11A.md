# mixRSMflow 0.12.0.9001 \| 11A

Audit date: 2026-12-11. Base: 0.11.0.9003 (10C). Source snapshot, not an
R build or released package.

## Síntese

A subfase 11A consolidou a documentação e os metadados, sem modificar os
métodos estatísticos em R/. A auditoria textual das 80 funções
exportadas verificou a existência de uma definição por função, uma
página Rd, alias, assinatura (nomes e ordem), documentação de 592
argumentos e presença no índice pkgdown. Todas as 30 vinhetas estão no
índice. Os quatro verificadores estáticos passaram. Não houve execução
de R.

## Correções documentais

- Sincronização de DESCRIPTION, CITATION.cff, README.md, NEWS.md e
  PROJECT_STATUS.md.
- O README atribuía incorretamente ao snapshot atual uma validação
  Windows histórica. A validação anterior foi preservada com escopo
  explícito; a atual está marcada NOT_RUN. O checklist de release possui
  gates novos, não herdados como aprovados.
- O registro de métodos ainda descrevia um excerto de 12 páginas. O PDF
  integral de 674 páginas está disponível e seu sumário foi consultado
  nesta etapa (PDF páginas 5–17); as referências a páginas impressas
  permanecem distintas da paginação PDF. Não foi realizada leitura
  integral nem auditoria de cada equação. A matriz de rastreabilidade
  mapeia métodos e extensões, não certifica equivalência.
- Registro de dependências conciliado com DESCRIPTION: 32 entradas
  contando R, sem novas dependências.
- Bibliografia BibTeX, RIS e CSV sincronizada (16 registros, mesmo
  conjunto de DOI). Cópias BibTeX e RIS também em inst/references para
  uso após instalação. Citação do software em inst/CITATION com versão
  fornecida por meta\$Version, ainda sem execução em R. Autores e
  mantenedor preservados.
- A política de dados agora informa a existência de entradas numéricas
  derivadas do livro em scripts/testes, sem inferir licença de
  redistribuição do acesso ao PDF. O livro integral não é incluído.

## Referências verificadas nesta rodada

Cornell (2002), 3ª edição, DOI 10.1002/9781118204221 e ISBN
9780471393672: Wiley e identificação do PDF fornecido. Cornell & Ramsey
(1998), DOI 10.1080/00401706.1998.10485481: DOI e páginas confirmados;
grafia completa do prenome Ramsey mantida como pendência. Três entradas
adicionadas: Derringer & Suich (1980), DOI
10.1080/00224065.1980.11980968; Lai, Liu & Hwang (1994), DOI
10.1016/0377-2217(94)90282-8; Loy & Korobova (2022), DOI
10.32614/RJ-2023-015 (ano do volume, embora o identificador contenha
2023). Fontes e datas registradas no CSV. Os registros anteriores
preservam suas datas de verificação. Não houve revalidação externa
completa da bibliografia nem do ecossistema de software.

## Cobertura e pendências

O inventário public_api_inventory.csv indica, por função, arquivo R, Rd,
argumentos, exemplos, menções em vinhetas e testes, e situação de
runtime. 56/80 páginas possuem bloco examples; 75/80 funções são
mencionadas com chamada nas vinhetas; 69/80 têm chamada textual nos
arquivos de teste. Menções não comprovam cobertura efetiva. A auditoria
não compara todos os valores padrão nem verifica semântica de cada item,
não substitui roxygen2, parse, exemplos, testes ou check.

open_gates_11A.csv consolida 13 itens, incluindo as divergências já
registradas em 4.65 (550/567 arestas e 683/685 faces) e no biplot 09C
(18/19; erro máximo de coeficientes 0,00832 contra tolerância de 0,006).
Não foram refeitos esses benchmarks, nem relaxadas tolerâncias. As
extensões de bootstrap, Pareto, conformidade e exportação não são
atribuídas ao livro como métodos originais. Cobertura frequentista,
compatibilidade rsmFlow, renderização e execução permanecem pendentes.

## Validação local

1.  Extrair o ZIP em uma pasta de desenvolvimento. Conferir
    SOURCE_MANIFEST_SHA256.txt antes de editar.
2.  Executar os quatro scripts Python: tools/static_audit.py,
    tools/static_api_audit.py, tools/static_rd_audit.py,
    tools/documentation_audit_11A.py. Guardar os JSON produzidos.
3.  No R local (\>= 4.2.0), instalar Imports e Suggests relevantes.
    Regenerar documentação com roxygen2::roxygenise() em uma cópia,
    inspecionando diferenças em NAMESPACE e man antes de aceitar
    mudanças.
4.  Executar exemplos, testthat, renderização das vinhetas, comparações
    gráficas e backends. Construir e instalar em biblioteca limpa,
    executar R CMD check –as-cran, conferir logs e registrar
    erros/avisos/notas. Conferir citation(“mixRSMflow”) e
    system.file(“references”, package=“mixRSMflow”). Não promover a
    versão automaticamente.
5.  Em 11B, preencher lacunas de exemplos e chamadas em vinhetas/testes,
    conferir todos os fluxos de Agronomia, Ciência dos Alimentos e
    Química Industrial; usar dados simulados ou com licença conhecida.

As skills científicas específicas não estavam disponíveis para execução
direta; o protocolo foi aplicado manualmente. Nenhum agente independente
foi executado. Esta rodada não cria figuras nem resultados
experimentais.
