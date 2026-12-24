# Subfase 07C — Pareto e compromisso multiobjetivo

Versão 0.8.0.9003; base 0.8.0.9002.

- [`mix_compromise()`](https://wep69.github.io/mixRSMflow/reference/mix_compromise.md)
  reusa o suporte viável de
  [`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md),
  inclusive pontos refinados já retidos. Não reotimiza continuamente.
- A fronteira é exata no suporte finito, com dominância estrita em pelo
  menos um objetivo, retenção de alternativas equivalentes e ordenação
  lexicográfica; complexidade quadrática no pior caso. O método interno
  anterior foi substituído pela mesma rotina.
- Maximização usa y, minimização usa -y, alvo usa -\|y-T\| e custo
  opcional usa -custo. O filtro épsilon opera nessas unidades, por
  exemplo `.cost=-4` exige custo \<= 4. Inexistência de candidatos não
  prova inviabilidade contínua.
- Escalas min-max fixadas antes do filtro épsilon; objetivos constantes
  são excluídos dos pesos. Perda L1 ponderada, distância L2 ponderada ao
  ideal e TOPSIS com normalização por amplitude (variante explicitada).
  As três funções podem selecionar soluções diferentes.
- A análise de sensibilidade usa cenários de pesos especificados pelo
  usuário, sem interpretação probabilística. Retém todos os empates
  dentro de tolerância; seleção restrita à fronteira elegível. Limites
  obrigatórios e eventual desejabilidade mínima do objeto anterior são
  preservados, não recalculados com os novos pesos.
- Benchmarks independentes Python: 33/33, inclusive comparação de
  fronteira lexicográfica com força bruta em 20 matrizes simuladas e
  caso com três objetivos e empates. O caso de referência retorna linhas
  2 e 4 para distância ideal; linha 3 para perda L1 e TOPSIS.
  Expectativas iniciais para perda e TOPSIS foram corrigidas após
  cálculo direto; nenhuma tolerância foi relaxada.
- Testes testthat escritos, não executados. Sem R/Rscript; sem R CMD
  check ou renderização de vinheta. Auditoria textual não equivale a
  análise sintática de R. Skill SCIENTIFIC_PACKAGE_BUILDER não executada
  diretamente.
- Exemplos simulados em substratos, farinhas e revestimentos; sem dados
  reais ou recomendações práticas.

Base metodológica: Cornell (2002), seção 8.13 (otimização simultânea e
overlay); os métodos Pareto/compromisso são extensões, não atribuídos ao
livro. TOPSIS: Lai, Y.-J.; Liu, T.-Y.; Hwang, C.-L. (1994), TOPSIS for
MODM, registro editorial
<https://www.sciencedirect.com/science/article/pii/0377221794902828>. A
variante min-max e o uso de pesos explicitados aqui são decisões da
implementação.
