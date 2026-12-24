# Subfase 09A: gráficos ternários

Versão 0.10.0.9001, cumulativa de 0.9.0.9003. Referência metodológica:
Cornell (2002), seções 1.2, 4.7–4.10 e 8.13. A triangulação e as
isobandas são uma extensão numérica do pacote, não um algoritmo
reproduzido do livro.

## Alterações

- Substituição da malha retangular mascarada pela triangulação em leque
  do polígono viável convexo, com subdivisão regular de cada triângulo.
  Isolinhas e isobandas usam interpolação linear por triângulo. Nenhuma
  predição é feita fora das restrições por construção, com verificação
  adicional de viabilidade.
- Limite de resolução de 100 subdivisões por triângulo do leque, 100000
  triângulos totais e até 50 intervalos de contorno.
- Moldura ternária compartilhada para delineamentos, contornos,
  conformidade, desejabilidade e overlay. Identificação dos componentes
  e fronteira real da região poliédrica; ponto ou linha para regiões
  degeneradas em mapas discretos.
- Opções language, bins, level, show_design, show_region, process_values
  e offset_value pelo argumento … de mix_plot. Rótulos parcialmente
  traduzidos; não é internacionalização integral.
- `mean_se` e `prediction_variance` referem-se à média na escala do
  preditor linear, não à variância de uma nova observação. O mapa de
  conformidade mantém as definições de 08C.
- `ternary_points` para regiões curvas ou degeneradas. Contornos
  contínuos limitados a polígonos bidimensionais. Contornos requerem
  ggplot2; surface3d permanece o tipo destinado a superfícies
  interativas. Versão mínima de ggplot2 3.4.0 devido a linewidth.
- Overlay, desejabilidade e probabilidades mantêm o suporte finito, sem
  interpolação. A legenda de probabilidade/desejabilidade usa escala 0–1
  quando aplicável. Pontos experimentais sobrepostos ao contorno apenas
  quando correspondem aos níveis fixos de processo/offset, por regra
  conservadora.

## Evidências

`python tools/ternary_graphics_benchmark_09A.py` executado com NumPy,
SciPy e Shapely: 24/24 verificações independentes, incluindo união e
área das células, partição em bandas e viabilidade em três regiões. As
áreas de referência foram obtidas por interseções geométricas
independentes. Resultados em
`inst/metadata/ternary_graphics_benchmark_09A.json`. Isso não testa a
implementação R.

Testes R em `tests/testthat/test-ternary-09A.R`, vinheta v22 e exemplos
simulados de agronomia, alimentos e química industrial. Não foi
executado R/Rscript, ggplot_build, renderização visual ou R CMD check. A
comparação exata de identidade visual com rsmFlow permanece pendente. O
protocolo científico foi aplicado como checklist, sem execução direta da
skill indisponível.
