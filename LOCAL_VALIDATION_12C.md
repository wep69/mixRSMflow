# mixRSMflow 0.13.0.9003: validação local no Windows 11

**Subfase 12C e preparação da fase 13.** Código-fonte candidato de
desenvolvimento, não certificado. A execução será no PC local. Nenhum
resultado de R, Rtools, PowerShell ou Shiny foi produzido no ambiente de
desenvolvimento desta rodada.

## 1. Preparar o ambiente

1.  Extraia o ZIP em uma pasta curta, por exemplo `C:\mix\mixRSMflow`,
    fora de OneDrive e sem substituir o pacote instalado. O ZIP e TAR.GZ
    fornecidos são snapshots de desenvolvimento; não são o resultado de
    `R CMD build`.
2.  Instale R \>= 4.2 (preferencialmente versão estável atual) e o
    Rtools correspondente à versão efetivamente escolhida. Consulte
    <https://cran.r-project.org/bin/windows/base/> e
    <https://cran.r-project.org/bin/windows/Rtools/> para escolher
    versões compatíveis. RStudio é opcional. Instale Pandoc (também
    fornecido por RStudio/Quarto), Quarto CLI para os relatórios QMD e
    LaTeX/TinyTeX para o manual/PDF. Para o perfil completo, configure a
    cadeia de compilação de Stan exigida pelo backend brms. Reinicie o
    terminal após alterar PATH. O perfil completo verifica Rtools, mas
    não instala ferramentas de sistema.
3.  Abra PowerShell comum, sem privilégios administrativos. Use a pasta
    com `DESCRIPTION` e `VALIDATE_WINDOWS.ps1`. Se necessário,
    desbloqueie apenas o script local após verificar o conteúdo, com
    `Unblock-File -LiteralPath .\VALIDATE_WINDOWS.ps1`. Não altere
    permanentemente a política de execução do Windows.

## 2. Executar o diagnóstico

``` powershell
Set-Location C:\mix\mixRSMflow
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\VALIDATE_WINDOWS.ps1 -Profile core -InstallDependencies -OutputRoot C:\mix\validation
```

O `Bypass` vale apenas para este processo PowerShell.
`-InstallDependencies` autoriza instalar dependências R ausentes do CRAN
na biblioteca própria da rodada. Sem essa opção, o script somente
verifica os pacotes existentes. A biblioteca da rodada fica em primeiro
lugar, mas bibliotecas existentes ainda podem fornecer dependências; os
caminhos e versões são registrados. Não se trata de ambiente hermético.
Se o R não for localizado, acrescente
`-RscriptPath 'C:\Program Files\R\R-x.y.z\bin\Rscript.exe'`,
substituindo x.y.z pela versão instalada. O perfil core é diagnóstico e
**nunca** autoriza promoção, mesmo quando todas as etapas aplicáveis
passam. A construção de vinhetas pode exigir pacotes opcionais; se
faltar uma dependência, instale-a ou use o perfil completo.

## 3. Executar a validação completa

``` powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\VALIDATE_WINDOWS.ps1 -Profile full -InstallDependencies -OutputRoot C:\mix\validation
```

O perfil full ativa `MIXRSMFLOW_TEST_PSOCK=true` e
`MIXRSMFLOW_TEST_STAN=true`, exige todos os Suggests declarados,
verifica ferramentas de compilação, executa exemplos, comparadores
externos, exportações e `R CMD check --as-cran`. Um backend indisponível
não é considerado aprovado. Não reduza a lista de testes para obter
aprovação. Se o sistema não puder instalar uma dependência ou a rede não
estiver disponível, registre a falha e faça a correção local. Para
execução offline, prepare previamente os pacotes e ferramentas; o
`--as-cran` pode produzir NOTEs relacionados à rede, que devem ser
avaliados. Quarto CLI e LaTeX não são instalados automaticamente.

Cada execução cria uma pasta exclusiva contendo `work/mixRSMflow`,
`library`, `evidence` e `RELATORIO_FINAL_DESENVOLVEDOR.md`. O arquivo
original não é alterado. O manifesto SHA-256 é conferido antes da cópia;
caminhos e hashes da cópia final ficam em CSV. Os arquivos da aplicação
não são publicados ou enviados à rede pelo validador. A instalação de
dependências e o próprio R CMD check podem acessar repositórios
externos.

## 4. Etapas e critérios

| Etapa | Evidência / condição |
|----|----|
| environment | R \>= 4.2, caminhos e sessão |
| dependencies | versões e disponibilidade, Pandoc e Rtools (full) |
| parse | fontes R, testes e exemplos analisados sintaticamente |
| roxygen | arquivos originais e hashes antes/depois; diferenças são REVIEW |
| build | tarball construído com vinhetas |
| install | instalação do tarball em biblioteca da rodada |
| api | 80 exports conferidos no pacote instalado |
| testthat | 147 ou mais blocos; zero falhas, erros, avisos e omissões para PASS |
| battery | quatro cenários congelados |
| examples | 22 scripts executados em processos separados |
| vignettes | 33 documentos instalados; inventário de eval=FALSE para revisão |
| external | comparadores AlgDesign/skpr; suporte comparável e valores finitos |
| graphics_export | PDF/SVG/PNG/TIFF/HTML, DOCX/XLSX/CSV/RDS/QMD, Quarto, Shiny construído |
| check | R CMD check –as-cran; zero ERROR/WARNING; NOTE implica REVIEW |

Estados: PASS, FAIL, REVIEW, BLOCKED, NOT_RUN. O runner registra logs e
continua etapas independentes depois da instalação. Falhas em
pré-requisitos bloqueiam dependentes. Um código de saída 2 significa que
a validação não está integralmente aprovada. O código 0 significa apenas
que os gates computacionais estritos registrados passaram no perfil
full; **não** significa release autorizado. Os gates manuais estão em
`evidence/manual_review.csv`. Revisões de NOTE e warnings não são
permissões para silenciar falhas. Se um NOTE for justificável, registre
texto, evidência, responsável e decisão; a regra automatizada
conservadora continuará sinalizando REVIEW. Não reclassifique
manualmente os resultados originais.

A construção das vinhetas não executa blocos explicitamente desativados.
Inspecione-os e, quando apropriado, execute exemplos controlados em
sessão isolada, principalmente os exemplos interativos e os backends
lentos. A comparação externa não certifica equivalência de algoritmos. A
construção do Shiny não testa o uso interativo: abra
[`mixRSMflow::run_mixrsm_app()`](https://wep69.github.io/mixRSMflow/reference/run_mixrsm_app.md)
em R local e confira as interfaces binárias, ternárias e de processo.
Inspecione manualmente os artefatos em `visual_review/` e os documentos
em `rendered_vignettes/`; confira conteúdo, legibilidade, eixos,
unidades, fontes, editabilidade e precisão de dados. Para a cobertura de
todos os gráficos, execute também os exemplos restantes e testes visuais
específicos; o validador fornece amostras e não uma certificação visual
exaustiva.

## 5. Correção local (fase 13)

1.  Examine `evidence/stage_results.csv`, logs da etapa,
    `testthat_results.csv`, `check/`, `check_messages.txt` e
    `roxygen_hash_diff.csv`. Não altere a pasta da rodada original.
2.  Copie `work/mixRSMflow` da última rodada para uma pasta nova, por
    exemplo `C:\mix\corrigido\mixRSMflow`. Compare com o snapshot
    original. Corrija primeiro erros de dependência/compilação, depois
    erros de código e inferência, depois documentação e exportação.
    Mantenha o registro de cada alteração em `NEWS.md` e,
    preferencialmente, Git local. Não modifique dados, resultados
    esperados ou tolerâncias para ocultar erros. A divergência Cornell
    4.65 e a equação 8.82 permanecem documentadas.
3.  Rerode a cópia corrigida (o manifesto antigo não será usado como se
    representasse a versão corrigida):

``` powershell
Set-Location C:\mix\corrigido\mixRSMflow
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\VALIDATE_WINDOWS.ps1 -Profile full -InstallDependencies -AcceptModifiedSource -OutputRoot C:\mix\validation
```

`-AcceptModifiedSource` registra hashes efetivos e diferenças do
manifesto. É destinado exclusivamente a mudanças locais intencionais,
não para aceitar arquivos corrompidos ou alterações desconhecidas. Não
existe correção automática irrestrita: nenhuma alteração científica será
feita sem revisão. As pendências do registro
`inst/metadata/open_gates_12B.csv` e a revisão dos direitos de
redistribuição dos fixtures são parte da fase 13. O perfil full deve ser
repetido após toda mudança relevante. Guarde a rodada anterior.

## 6. Promoção condicionada para 1.0.0 (fase 14)

A promoção será local. Antes de alterar a versão, conclua os gates
computacionais e manuais, incluindo os 13 gates científicos históricos,
documentando limitações aceitas de escopo. É necessário consentimento
dos mantenedores e autorização de redistribuição ou substituição dos
dados derivados de Cornell. Nenhum aceite de gate pode ser inferido da
simples existência de um arquivo. Quando a versão de desenvolvimento
estiver aprovada, faça uma nova cópia do código validado, registre os
commits e atualize `DESCRIPTION`, `NEWS.md`, `CITATION.cff`, README,
estado do projeto e checklist para 1.0.0 **candidata**, sem dizer que
está publicada. O `inst/CITATION` usa dinamicamente `meta$Version`.

Execute novamente o perfil full com `-AcceptModifiedSource` para a cópia
1.0.0. Verifique o tarball `mixRSMflow_1.0.0.tar.gz` efetivamente
construído, instalado e testado, o SHA-256 da rodada e as revisões
manuais para essa versão exata. Só então a versão pode ser considerada
1.0.0 local. Não reutilize evidência do número de versão anterior. Se
houver mudanças depois da validação (mesmo documentação), reconstrua e
valide o candidato novamente. Não há upload CRAN/GitHub, tag, release ou
publicação automática. Essas ações são separadas e somente no PC local,
se o mantenedor decidir.

## 7. Evidências para enviar ao desenvolvedor

Envie `RELATORIO_FINAL_DESENVOLVEDOR.md`, `evidence_summary.json`,
`evidence_index.csv`, `stage_results.csv`, resultados de testthat e da
bateria, logs relevantes, `manual_review.csv` preenchido e, se
necessário, o tarball construído e o diff local. O índice descreve os
arquivos gerados antes da revisão manual; após preenchê-la, gere hashes
dos documentos de revisão e registre a data separadamente. Não envie a
biblioteca inteira; revise os logs para retirar informações pessoais ou
credenciais. O validador não registra chaves de API deliberadamente, mas
logs de software externo podem conter informações do ambiente.

## 8. Limitações

O runner foi escrito e auditado estaticamente, sem execução de R ou
PowerShell neste ambiente. Não há certificação de sintaxe ou semântica
em R, Windows ou das APIs opcionais. Não houve novos benchmarks
numéricos. A fase 13 depende dos resultados locais; pendências
científicas e de compatibilidade não são resolvidas pela execução
automática. As skills científicas específicas não estavam disponíveis
para execução direta.
