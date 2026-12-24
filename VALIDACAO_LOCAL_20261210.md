# Validação local no Windows 11 (snapshot 0.2.0.9001)

1.  Extraia o ZIP em uma pasta sem caracteres especiais, por exemplo
    C:/Rdev/mixRSMflow. Use uma versão de R \>= 4.2 e Rtools
    correspondente. Instale dependências do DESCRIPTION, devtools,
    roxygen2, rcmdcheck, pkgdown, testthat, Pandoc/Quarto e os backends
    opcionais que desejar testar. Não instale mixexp como dependência
    obrigatória: está arquivado.
2.  Na pasta do pacote, execute os scripts Python
    `python tools/static_audit.py`, `python tools/static_api_audit.py`,
    `python tools/static_rd_audit.py` (os resultados não substituem R).
3.  Em R, execute `devtools::load_all('.')`, `devtools::test('.')`,
    depois `devtools::document('.')`; revise diferenças de
    NAMESPACE/man. Execute novamente `devtools::test('.')`. Para validar
    PSOCK, instale a versão corrente em biblioteca local, reinicie R e
    use [`library(mixRSMflow)`](https://wep69.github.io/mixRSMflow/).
    Compare
    `mix_bootstrap(f, B=100, method='parametric', seed=42, workers=1)$draws`
    e
    `mix_bootstrap(f, B=100, method='parametric', seed=42, workers=2)$draws`
    com `all.equal`. Construa f com os dados simulados da nova vinheta.
4.  Execute `source('inst/examples/agronomic-mixtures.R')`,
    `devtools::build_vignettes('.')`, `pkgdown::build_site('.')`.
    Inspecione as figuras, nomes de componentes, tabelas, as mensagens
    de falha, e se todas as composições propostas somam o total e
    respeitam os limites.
5.  Execute `tarball <- devtools::build('.', path='..', vignettes=TRUE)`
    e
    `rcmdcheck::rcmdcheck(tarball, args='--as-cran', error_on='warning')`.
    Revise os NOTES e o log completo. Execute
    `inst/scripts/run_validation_battery.R` com o pacote instalado,
    conforme VALIDATION.md histórico.
6.  Faça o benchmark histórico de mixexp em uma biblioteca isolada
    usando o código da versão arquivada 1.2.7.1 do CRAN. Não declare
    equivalência antes de comparar as matrizes de delineamento
    ordenadas, predições, efeitos, resíduos e as métricas com
    tolerâncias documentadas. Dados e equações de Cornell exigem o livro
    integral.
7.  Arquive logs,
    [`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html),
    resultados testthat e versões das dependências. Resolva os erros;
    mantenha a versão de desenvolvimento até conclusão dos gates. A
    versão 1.0.0 não é automática nem autorizada por aprovação meramente
    estática.

**Current validator:** use LOCAL_VALIDATION_12C.md and
VALIDATE_WINDOWS.ps1; older commands below are historical.
