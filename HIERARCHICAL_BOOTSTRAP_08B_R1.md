# mixRSMflow 0.9.0.9002.1 \| 08B-R1

Complemento à subfase 08B solicitada novamente. A versão de 08C
(0.9.0.9003) foi preservada.

## Implementação

- `mix_mixed_bootstrap(..., workers=1L)` preserva a execução sequencial;
  `workers>1` utiliza PSOCK, com instalação correspondente de mixRSMflow
  e lme4 nos processos. As bibliotecas e o tipo de RNG são configurados
  a partir do processo principal. A semente é atribuída à réplica, não
  ao worker; o estado RNG do usuário é restaurado. O worker é uma função
  interna de namespace, evitando capturar as matrizes de saída da função
  principal.
- Ajuste e extração de parâmetros ocorrem nos workers; predições e
  reotimização finita ocorrem no processo principal. Falhas de refit,
  não convergência, predições não finitas e ausência de candidato viável
  são distintas. Coeficientes e variâncias de refits aceitos são
  preservados mesmo se a predição falhar. Singularidade convergente
  continua sendo registrada sem exclusão automática.
- `diagnostics`: contagem, denominador, frequência e erro padrão Monte
  Carlo binomial. A viabilidade condicional utiliza todos os reajustes
  aceitos; falhas de predição são visíveis no diagnóstico e não são
  contadas como soluções viáveis. `stage` e `replicate_notes` mantêm a
  etapa e mensagens de cada réplica. Frequências não são intervalos de
  confiança de parâmetros ou probabilidades de conformidade de futuras
  observações.
- Limite adicional de memória para matrizes de coeficientes e
  componentes de variância.

## Verificações

Oito testes numéricos independentes em Python, referentes a contagens e
MCSE, executados pelo script `tools/bootstrap_diagnostics_08BR1.py`. Os
três verificadores estáticos foram executados. Não há R/Rscript no
ambiente; nenhum teste testthat, PSOCK, reajuste lme4, instalação,
vinheta ou R CMD check foi executado nesta rodada. A skill
SCIENTIFIC_PACKAGE_BUILDER não foi executada diretamente.

## Validação no Windows 11

Em R, depois de instalar a versão atualizada e as dependências
(incluindo lme4 e testthat), a partir da pasta raiz do código-fonte
extraído:

``` r

Sys.setenv(MIXRSMFLOW_TEST_PSOCK = "true")
library(mixRSMflow)
stopifnot(as.character(packageVersion("mixRSMflow")) == "0.9.0.9002.1")
testthat::test_file("tests/testthat/test-mixed-bootstrap-08B.R")
```

O teste opt-in compara ambos os métodos em execução sequencial e com
dois processos, incluindo sementes, status, grupos sorteados,
coeficientes, variâncias e predições. Para validação de publicação
executar também toda a suíte, build, vinhetas e R CMD check. Não se
afirma equivalência bit a bit entre plataformas/BLAS ou desempenho
superior com paralelismo; custo de serialização e memória dependem do
modelo. Se PSOCK falhar, usar temporariamente workers=1 e investigar
ambiente.

## Limites

Permanecem pendentes bootstrap hierárquico multirresposta, GLS, GLMM,
wild, BCa, otimização contínua por réplica, cobertura frequentista e
certificação R. Exemplos simulados existentes de Agronomia, Ciência dos
Alimentos e Química Industrial foram preservados.
