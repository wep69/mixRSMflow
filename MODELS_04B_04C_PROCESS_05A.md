# Subfases 04B, 04C e 05A (0.6.0.9001)

Base cumulativa: 0.5.0.9001. Fonte primária: Cornell, J. A. (2002),
Experiments with Mixtures, 3rd ed., Wiley, seções 5.5 (pp. 238–241),
6.5–6.7 (pp. 300–313), 6.9 (pp. 320–323), 7.1 (pp. 354–360). Consulta
seletiva ao PDF fornecido. Nenhum PDF ou tabela integral do livro
redistribuído.

## 04B

Becker H1/H2/H3: subconjuntos de tamanho até becker_order; 2 preserva
comportamento anterior, Inf inclui todos. H2 = produto / soma^(k-1), com
zero quando soma zero; H3 = média geométrica. Cox: mapeamento dos
coeficientes livres para b0 + b’x + x’Bx, s’b=0 e Bs=0; apenas
linear/quadrático completo sem processo ou offset. Razões e lograzões
quadráticas acrescentadas em coordenadas com denominador comum. Não
implementa todas as escolhas de razões da seção 6.6, nem todos os testes
de inatividade da seção 6.9. Inversos continuam como extensão da base
quadrática, não de todas as ordens; validação de nomes reforçada.
Variável de folga completa preservada; não implica equivalência de
modelos reduzidos. Exemplos numéricos originais dos capítulos 5–7 ainda
pendentes.

## 04C

mix_linear_hypothesis() calcula teste F conjunto, estimador restrito e
covariância com restrições independentes Cb=rhs; IMSE plug-in usa
variância integrada e quadrado do viés estimado, conforme seção 5.5,
assumindo correto o modelo completo. Pesos definem medida discreta, não
garantem integração uniforme. mix_reduce(criterion=‘imse’) usa o ajuste
inicial como referência e requer integração explícita. A redução
automática permanece conservadora e não suporta todas as bases
alternativas; GLM é recusado em vez de aplicar critérios gaussianos.
PRESS ponderado deixa de fabricar denominadores para alavancagem
unitária. Adicionados resíduos externamente studentizados, DFFITS e
resíduos PRESS. A seleção pós-ajuste não fornece inferência
confirmatória corrigida.

## 05A

process_order=‘factorial’ gera todas as interações sem potências
repetidas; ordem 1/2 anterior preservada. Cruzamento usa parametrização
não redundante. Validação de níveis numéricos finitos e distintos,
limite de um milhão de combinações. O exemplo 3 componentes, quadrático,
3 fatores binários resulta em 48 colunas e posto 48; é saturado com
apenas 48 ensaios, exigindo repetições ou redução para inferência
residual. Fatores categóricos, blocagem, replicação e aleatorização de
parcelas inteiras e modelos mistura-quantidade serão tratados
separadamente. Não se afirma validação split-plot.

## Evidências

`tools/cornell_models_benchmark.py` executado em Python/NumPy: 34/34
identidades numéricas independentes (Becker, Cox, contrastes e
cruzamento factorial). `tests/testthat/test-cornell-models-process.R`
preparado, não executado. Verificadores estáticos de estrutura/API/Rd
executados. R/Rscript indisponível; instalação, roxygen2, testthat,
comparações externas e R CMD check pendentes. Skill
SCIENTIFIC_PACKAGE_BUILDER não executável diretamente neste ambiente;
procedimento cumulativo e gates preservados. Nenhuma publicação
autorizada.
