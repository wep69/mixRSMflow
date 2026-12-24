# Subfase 08A — Bootstrap multirresposta

Versão 0.9.0.9001; base 0.8.0.9003 (07C).

## Implementação

`mix_multi_bootstrap(object, B, method, level, seed, workers)` recebe
resultado de
[`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md).
Para modelos gaussianos de erros independentes entre unidades, mas
correlacionados entre respostas, reamostra vetores residuais centrados e
ajustados pela alavancagem, simula erros gaussianos multivariados, ou
reamostra linhas completas. Os dois primeiros métodos requerem matrizes
idênticas e todos requerem pesos unitários e dados originais alinhados.
No método paramétrico, S = E’E/(n-p); a raiz espectral admite
covariância semidefinida positiva. O método de pares permite bases
diferentes. Os offsets conhecidos são preservados, a seleção de termos
não é repetida e a configuração de desejabilidade não é reestimada.

A busca é realizada sobre todo o suporte finito armazenado, inclusive
pontos excluídos por limites de resposta na otimização original. Os
limites de resposta, orçamento, desejabilidade mínima e objetivo de
custo/desempenho são reavaliados a cada réplica. A primeira alternativa
empatada na ordem original é escolhida, registrando-se o número de
empates. As tolerâncias da otimização passam a ser armazenadas em
[`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md).
Objetos antigos assumem os padrões com aviso; devem ser reconstruídos
quando foram usados valores distintos.

Saídas: coeficientes por resposta, predições médias na composição
original fixa, composição reotimizada, respostas médias no ótimo,
desejabilidade global, custo quando disponível, frequências por
candidato e tabela de status. Falhas de refit, avaliação e ausência de
candidatos viáveis são diferenciadas. Intervalos percentis marginais do
ótimo são condicionados a réplicas viáveis; não são uma região de
confiança conjunta nem uma probabilidade de atendimento por nova unidade
experimental. Frequências condicionais e por tentativa são fornecidas.

## Evidências

`tools/joint_bootstrap_benchmark_08A.py`: 25/25 verificações em
Python/NumPy. Dados simulados com relação exata Y2=2Y1+1; covariância
residual \[\[0.025,0.05\],\[0.05,0.1\]\]. 2000 tentativas por método.
Paramétrico: 2000 viáveis; residual: 2000 viáveis; pares: 1983 viáveis e
17 falhas de posto. A correlação das predições fixas foi 1 nos três
casos. A simulação adicional de 100000 vetores gaussianos com correlação
0.7 produziu covariância cruzada 0.701936. Referências matemáticas
independentes, não testes de execução do R.

Testes R escritos, não executados: correlação perfeita, sementes,
composição, custo, ausência de viabilidade e desalinhamento dos dados.
Verificadores estáticos estrutural, API e Rd: PASS. Exemplos simulados
em agronomia, alimentos e química industrial; vinheta v19. Não há
R/Rscript disponível no ambiente.

## Limites e próximos passos

Sem BCa para o ótimo multirresposta, sem reotimização contínua por
réplica, sem bootstrap de seleção de modelos, sem pesos não unitários,
sem dependência entre linhas nem inferência de cobertura frequentista
demonstrada. PSOCK implementado mas não testado. Otimização Pareto
estocástica e probabilidade de conformidade ficam para 08C; bootstrap
hierárquico para 08B. O módulo é extensão metodológica da otimização
multirresposta discutida por Cornell (2002), seção 8.13, não
procedimento extraído do livro. Protocolo SCIENTIFIC_PACKAGE_BUILDER
seguido metodologicamente, sem execução direta da skill.
