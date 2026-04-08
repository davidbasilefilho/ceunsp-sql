/* ===============================================================================
   CEUNSP - BANCO DE DADOS SQL
   -------------------------------------------------------------------------------
   DISCIPLINA:  Banco de Dados SQL
   DOCENTE:     Anderson Henrique Rodrigues Ferreira
   AMBIENTE:    MySQL Workbench
   SCRIPT:      exercicios_03_enunciados.sql
   BASE:        salesdb
   -------------------------------------------------------------------------------

   EXERCICIOS DE AULA - SEMANAS 02 E 03
   Tabelas: customers (20 linhas), employees (12 linhas),
            products  (15 linhas), orders     (60 linhas)
   =============================================================================== */

USE salesdb;


-- ============================================================================
-- DICAS GERAIS PARA RESOLUCAO
-- ============================================================================
--
-- 1. ORDEM LOGICA DE EXECUCAO DO SQL
--    O banco executa as clausulas nesta ordem — escreva pensando assim:
--
--      FROM        → de qual tabela vem os dados?
--      WHERE       → quais linhas eu quero? (filtra antes de agrupar)
--      GROUP BY    → quero agrupar por alguma coluna?
--      HAVING      → quero filtrar grupos? (age apos GROUP BY)
--      SELECT      → quais colunas exibir? alias so existe aqui em diante
--      ORDER BY    → em que ordem exibir? pode usar alias do SELECT
--
-- 2. ESTRUTURA BASICA DE UMA CONSULTA
--
--      SELECT  coluna1, coluna2, expressao AS alias
--      FROM    tabela
--      WHERE   condicao
--      GROUP BY coluna1
--      HAVING  condicao_de_grupo
--      ORDER BY coluna ASC | DESC;
--
-- 3. DICAS RAPIDAS POR CONCEITO
--
--    CONCAT / COALESCE
--      • CONCAT(col1, ' ', col2)  → junta textos com separador
--      • COALESCE(col, '')        → substitui NULL por valor padrao
--      • Score + 50               → NULL + qualquer numero = NULL
--
--    WHERE — filtros
--      • =, <>, >, >=, <, <=     → comparacoes simples
--      • AND tem precedencia sobre OR — use parenteses para garantir a logica
--      • BETWEEN a AND b          → extremos incluidos
--      • IN ('v1','v2')           → lista de valores validos
--      • NOT IN ('v1','v2')       → exclui os valores da lista
--      • LIKE 'J%'                → comeca com J
--      • LIKE '_a%'               → qualquer char + 'a' na 2a posicao
--      • IS NULL / IS NOT NULL    → unica forma de testar nulo
--
--    GROUP BY / HAVING
--      • Toda coluna no SELECT que nao seja funcao de agregacao
--        deve aparecer no GROUP BY
--      • HAVING filtra grupos; WHERE filtra linhas individuais
--      • COUNT(*) conta todas as linhas; COUNT(col) ignora NULL
--
--    ORDER BY
--      • ASC = crescente (padrao); DESC = decrescente
--      • ORDER BY col1 DESC, col2 ASC → dois criterios
--      • Pode referenciar alias definidos no SELECT
--
-- ============================================================================


-- ============================================================================
-- EXERCICIO 1
-- Tabela: customers | Conceitos: SELECT, alias, CONCAT, COALESCE, coluna derivada
-- ============================================================================
--
-- Exiba o identificador, o nome completo (primeiro nome + sobrenome, tratando
-- NULL com COALESCE) e o score acrescido de 50 pontos de todos os clientes.
-- Nomeie as colunas como: id, nome_completo e score_com_bonus.
--
-- Dica: use CONCAT(col1, ' ', COALESCE(col2, '')) para tratar sobrenome NULL.
--       O que acontece com Score quando ele ja e NULL antes de somar 50?
--

SELECT
    -- escreva sua query aqui
FROM customers;


-- ============================================================================
-- EXERCICIO 2
-- Tabela: products | Conceitos: WHERE com >, ORDER BY DESC
-- ============================================================================
--
-- Liste o nome, a categoria e o preco dos produtos com preco acima de 100,
-- ordenados do mais caro para o mais barato.
--
-- Dica: "acima de 100" e estritamente maior — Price = 100 deve ficar fora.
--

SELECT
    -- escreva sua query aqui
FROM products
WHERE -- condicao de filtro
ORDER BY -- criterio de ordenacao;


-- ============================================================================
-- EXERCICIO 3
-- Tabela: customers | Conceitos: AND, OR, parenteses, IS NOT NULL, ORDER BY
-- ============================================================================
--
-- Mostre os clientes dos EUA com score acima de 600, OU clientes da Franca
-- com qualquer score preenchido (nao nulo).
-- Ordene pelo score de forma decrescente.
--
-- Dica: use parenteses para separar os dois grupos de condicao.
--       Lembre-se: AND e avaliado antes de OR sem parenteses.
--

SELECT
    -- escreva sua query aqui
FROM customers
WHERE -- dois grupos com parenteses
ORDER BY -- criterio de ordenacao;


-- ============================================================================
-- EXERCICIO 4
-- Tabela: orders | Conceitos: IN, BETWEEN (datas), AND multiplo, ORDER BY composto
-- ============================================================================
--
-- Exiba os pedidos com status Shipped ou Delivered, realizados entre
-- 01/01/2025 e 30/06/2025, com valor de venda acima de 100.
-- Ordene pela data do pedido (mais recente primeiro) e pelo valor (maior primeiro).
--
-- Dica: datas no MySQL usam o formato 'AAAA-MM-DD'.
--       ORDER BY com dois criterios: coluna1 DESC, coluna2 DESC.
--

SELECT
    -- escreva sua query aqui
FROM orders
WHERE -- IN para status + BETWEEN para datas + condicao de valor
ORDER BY -- dois criterios;


-- ============================================================================
-- EXERCICIO 5
-- Tabela: customers | Conceitos: LIKE com _ e %, IS NULL, OR, CONCAT + COALESCE
-- ============================================================================
--
-- Encontre clientes com sobrenome ausente (NULL), OU cujo primeiro nome tenha
-- a letra 'a' como segundo caractere.
-- Exiba id, nome completo e score. Ordene pelo primeiro nome.
--
-- Dica: o caractere '_' no LIKE representa exatamente um caractere qualquer.
--       LIKE '_a%' → qualquer char + 'a' + qualquer coisa depois.
--

SELECT
    -- escreva sua query aqui
FROM customers
WHERE -- IS NULL OR LIKE
ORDER BY -- criterio de ordenacao;


-- ============================================================================
-- EXERCICIO 6
-- Tabela: employees | Conceitos: NOT IN, BETWEEN numerico, ORDER BY composto
-- ============================================================================
--
-- Liste os funcionarios que nao pertencem aos departamentos IT nem Finance,
-- com salario entre 50000 e 80000 (inclusive).
-- Ordene por departamento (A a Z) e depois por salario decrescente.
--
-- Dica: NOT IN ('v1', 'v2') exclui ambos os valores de uma so vez.
--       BETWEEN com numeros funciona igual ao BETWEEN com datas — extremos incluidos.
--

SELECT
    -- escreva sua query aqui
FROM employees
WHERE -- NOT IN + BETWEEN
ORDER BY -- dois criterios;


-- ============================================================================
-- EXERCICIO 7
-- Tabela: orders | Conceitos: GROUP BY, HAVING, COUNT(*), SUM, alias no ORDER BY
-- ============================================================================
--
-- Para cada status de pedido, mostre quantos pedidos existem e qual o valor
-- total de vendas. Exiba apenas os status com mais de 3 pedidos.
-- Ordene pelo total de pedidos de forma decrescente.
--
-- Dica: HAVING e o WHERE dos grupos — ele age DEPOIS do GROUP BY.
--       No ORDER BY voce pode usar o alias definido no SELECT.
--

SELECT
    -- escreva sua query aqui
FROM orders
GROUP BY -- coluna de agrupamento
HAVING -- condicao sobre o grupo
ORDER BY -- alias DESC;


-- ============================================================================
-- EXERCICIO 8 — Consulta integradora (quatro subconsultas independentes)
-- Tabelas: customers, orders, products, employees
-- Conceitos: GROUP BY + HAVING, MAX/MIN, subquery escalar, COUNT, AVG
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 8a. Quais paises tem mais de 2 clientes com score acima de 500?
-- Tabela: customers
--
-- Dica: filtre as linhas com WHERE antes de agrupar,
--       depois use HAVING para filtrar os grupos formados.
-- ----------------------------------------------------------------------------

SELECT
    -- escreva sua query aqui
FROM customers
WHERE -- filtra score
GROUP BY -- agrupa por pais
HAVING -- condicao sobre o grupo
ORDER BY -- criterio;


-- ----------------------------------------------------------------------------
-- 8b. Quais produtos da categoria Bikes custam acima da media de preco dos Bikes?
-- Tabela: products
--
-- Dica: use uma subquery escalar no WHERE:
--       WHERE Price > (SELECT AVG(Price) FROM products WHERE Category = 'Bikes')
--       A subquery retorna um unico numero que e comparado com cada linha.
-- ----------------------------------------------------------------------------

SELECT
    -- escreva sua query aqui
FROM products
WHERE Category = 'Bikes'
  AND Price > (
      -- subquery escalar aqui
  )
ORDER BY Price DESC;


-- ----------------------------------------------------------------------------
-- 8c. Quais pedidos de marco/2025 ainda nao foram despachados?
-- Tabela: orders
--
-- Dica: use BETWEEN para o mes de marco e IS NULL para ShipDate.
--       "Nao despachado" significa que a data de envio nao foi preenchida.
-- ----------------------------------------------------------------------------

SELECT
    -- escreva sua query aqui
FROM orders
WHERE -- BETWEEN marco/2025 + ShipDate IS NULL
ORDER BY -- criterio;


-- ----------------------------------------------------------------------------
-- 8d. Qual o maior e o menor salario de cada departamento?
-- Tabela: employees
--
-- Dica: MAX e MIN sao funcoes de agregacao — funcionam com GROUP BY
--       da mesma forma que COUNT e SUM.
-- ----------------------------------------------------------------------------

SELECT
    -- escreva sua query aqui
FROM employees
GROUP BY -- agrupa por departamento
ORDER BY -- criterio;