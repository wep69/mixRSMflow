# Subfase 08B \| mixRSMflow 0.9.0.9002

## Implementação

[`mix_mixed_bootstrap()`](https://wep69.github.io/mixRSMflow/reference/mix_mixed_bootstrap.md)
acrescenta bootstrap paramétrico incondicional de modelos gaussianos
`lmer` (novos efeitos aleatórios e novos resíduos, delineamento fixo) e
bootstrap de casos por conglomerados externos independentes. Este último
exige que todos os grupos aleatórios sejam interceptos simples com
colunas de identificação globalmente aninhadas, ordenadas do nível
externo ao interno. O sorteio copia todas as observações de cada
conglomerado e renomeia os identificadores aninhados; não sorteia
subparcelas isoladamente. A estrutura cruzada é recusada no método de
conglomerados. O método paramétrico delega a simulação ao lme4,
inclusive para estruturas mais gerais suportadas pelo ajuste original,
sem certificação de execução nesta etapa.

A função retorna amostras de coeficientes, variâncias/covariâncias,
médias populacionais e, opcionalmente, solução ótima em candidatos
fornecidos. Objetivos: maximizar, minimizar, atingir alvo ou minimizar
custo com limites da média. A otimização usa a parte fixa do modelo, não
os BLUPs. Os níveis de processo são informados nos candidatos.
Intervalos marginais percentis são condicionados a reajustes aceitos, e
os do ótimo também à existência de solução viável. Empates são
resolvidos pela primeira posição. As frequências de seleção não são
probabilidades preditivas de conformidade.

A convergência, singularidade, avisos, mensagens e falhas são
registrados por réplica; ajustes singulares convergentes são mantidos
(estimativas de fronteira). O ajuste original não convergente é
recusado. A fração mínima de sucesso padrão é 0,8; abaixo disso os
intervalos são suprimidos, sem apagar os registros. A semente e as
sementes por réplica são retornadas; restaura-se o estado aleatório do
chamador. O processamento é serial.

## Referências e verificação

- Cornell, J. A. (2002). Experiments with Mixtures, 3rd ed. Wiley. Seção
  7.4 e Apêndice 7A, pp. 435–436, equações 7A.1–7A.4. A estrutura de
  covariância usada no benchmark foi conferida diretamente no PDF
  fornecido. O bootstrap é uma extensão, não uma técnica atribuída ao
  livro.
- Documentação lme4:
  <https://lme4.github.io/lme4/reference/simulate.merMod.html> e
  <https://lme4.github.io/lme4/reference/refit.html> (simulação e
  reajuste).
- Bootstrapping Clustered Data in R using lmeresampler:
  <https://journal.r-project.org/articles/RJ-2023-015/> (reamostragem
  por conglomerados aninhados).

`tools/hierarchical_bootstrap_benchmark_08B.py` executado: 26/26
verificações independentes; simulação de 30.000 vetores gaussianos com a
covariância de 48 observações do Apêndice 7A. Variâncias de bloco,
parcela principal e resíduo: 0,368, 0,665 e 1,258. O cálculo GLS usa
covariância conhecida e não equivale a um reajuste REML. Verificação dos
IDs em conglomerados duplicados e da otimização discreta. Evidência JSON
em `inst/metadata/hierarchical_bootstrap_benchmark_08B.json`.

## Limitações e gates

Não há R/Rscript no ambiente. Os testes testthat, a instalação, a
renderização da vinheta, a verificação efetiva de convergência de lme4 e
R CMD check NÃO foram executados. Não foram certificados modelos com
inclinações aleatórias ou efeitos cruzados, embora a simulação
paramétrica seja delegada ao lme4. Não há suporte nesta API a GLS, GLMM,
bootstrap residual/wild hierárquico, BCa, reamostragem em todos os
níveis, otimização contínua, reotimização multirresposta hierárquica ou
paralelização. A validade de casos depende de conglomerados
intercambiáveis amostrados independentemente; com blocos fixos ou poucos
conglomerados não deve ser aplicado indiscriminadamente. Cobertura
frequentista e incerteza de componentes de variância na fronteira exigem
estudos adicionais. A skill SCIENTIFIC_PACKAGE_BUILDER não foi executada
diretamente; seguiu-se o protocolo cumulativo anterior.
