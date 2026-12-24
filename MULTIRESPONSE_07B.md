# Subfase 07B: otimização multirresposta (0.8.0.9002)

Base: snapshot 07A. Fonte consultada: Cornell (2002), 3ª ed., seção
8.13, pp. 504–507, equações 8.84–8.86 (PDF pp. 523–526). A média
geométrica ponderada, o algoritmo de refinamento e a otimização
econômica são extensões, não atribuídas ao autor.

## Alterações

- Expoentes separados `weight_low` e `weight_high` para alvo;
  truncamento antes da exponenciação evita operações inválidas fora dos
  limites. `response_weights` normalizados representam importâncias, não
  expoentes de forma. Desejabilidade zero permanece zero.
- `mix_multiopt`: objetivo desejabilidade/custo, orçamento, mínimo de
  desejabilidade, limites de médias por resposta, níveis fixos de
  processo e offsets explícitos; custo coerente com dose fixa; controle
  de nomes, tolerâncias e sementes.
- Busca em malha permanece padrão; híbrido optativo inclui restauração
  de viabilidade e refinamento por cordas com cruzamentos das margens e
  nós de desejabilidade. Não certifica ótimo global ou inviabilidade.
  Regiões estreitas ou desconectadas podem ser omitidas. A busca não
  otimiza simultaneamente os níveis de processo.
- `overlay` e `candidate_results` preservam valores brutos de
  desejabilidade e flags individuais de viabilidade, orçamento, mínimo
  de D e aceitabilidade. Antes, candidatos inviáveis tinham D
  artificialmente zerada. A plotagem de D mascara os inviáveis; overlay
  ternário por pontos, não contorno exato.
- Pareto continua restrito ao suporte finito, condicionado aos limites
  obrigatórios, e pode ser desabilitado. Custo não é automaticamente
  objetivo de Pareto. Fase 07C revisará esse módulo.
- Três casos simulados: substratos, farinhas, revestimentos. Não são
  recomendações agronômicas ou industriais.

## Evidências

`tools/multiresponse_benchmark_07B.py` executado em Python/NumPy/SciPy:
26/26 verificações independentes. Ótimo ponderado (2/3,1/3,0),
D=0.5291336839893998; custo mínimo 3.4 em (.2,.3,.5), quantidade 2;
orçamento 2 e pesos iguais: (.25,.5,.25), D=sqrt(.125). Referências
matemáticas não equivalem a execução do código R. Testes R preparados,
não executados. R/Rscript indisponíveis. As restrições dizem respeito a
médias previstas, não à probabilidade conjunta de cumprimento. Sem
publicação ou promoção 1.0.0. Skill SCIENTIFIC_PACKAGE_BUILDER
indisponível para execução direta; protocolo metodológico aplicado.
