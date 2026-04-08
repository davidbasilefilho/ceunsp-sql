/* ===============================================================================
   CEUNSP - BANCO DE DADOS SQL
   -------------------------------------------------------------------------------
   DISCIPLINA:  Banco de Dados SQL
   DOCENTE:     Anderson Henrique Rodrigues Ferreira
   AMBIENTE:    MySQL Workbench
   SCRIPT:      exercicios_03_gabarito.sql
   BASE:        salesdb
   -------------------------------------------------------------------------------

   GABARITO — EXERCICIOS DE AULA - SEMANAS 02 E 03
   Tabelas: customers (20 linhas), employees (12 linhas),
            products  (15 linhas), orders     (60 linhas)
   =============================================================================== */

USE salesdb;


-- ============================================================================
-- GABARITO — EXERCICIO 1
-- Tabela: customers | Conceitos: SELECT, alias, CONCAT, COALESCE, coluna derivada
-- ============================================================================

SELECT
    CustomerID                                        AS id,             -- Alias renomeia CustomerID para id.
    CONCAT(FirstName, ' ', COALESCE(LastName, ''))    AS nome_completo,  -- COALESCE substitui LastName NULL por string vazia.
    Score + 50                                        AS score_com_bonus  -- Coluna derivada: Score NULL propaga NULL para o resultado.
FROM customers;                                                           -- Sem WHERE: todas as 20 linhas sao retornadas.


-- ============================================================================
-- GABARITO — EXERCICIO 2
-- Tabela: products | Conceitos: WHERE com >, ORDER BY DESC
-- ============================================================================

SELECT
    Product,   -- Nome do produto.
    Category,  -- Categoria.
    Price      -- Preco; campo do filtro e criterio de ordenacao.
FROM products  -- Tabela consultada.
WHERE Price > 100     -- Estritamente acima de 100; Price = 100 seria excluido.
ORDER BY Price DESC;  -- Maior preco primeiro.


-- ============================================================================
-- GABARITO — EXERCICIO 3
-- Tabela: customers | Conceitos: AND, OR, parenteses, IS NOT NULL, ORDER BY
-- ============================================================================

SELECT
    CustomerID,  -- Identificador do cliente.
    FirstName,   -- Primeiro nome.
    Country,     -- Pais; campo do filtro.
    Score        -- Pontuacao; campo do filtro e criterio de ordenacao.
FROM customers   -- Tabela consultada.
WHERE (Country = 'USA'    AND Score > 600)           -- Grupo 1: EUA com score alto.
   OR (Country = 'France' AND Score IS NOT NULL)     -- Grupo 2: Franca com score preenchido.
ORDER BY Score DESC;                                 -- Maior score primeiro.
-- Ponto de atencao: sem parenteses o AND seria avaliado antes do OR,
-- agrupando 'Score IS NOT NULL' apenas com 'Country = France',
-- mas 'Score > 600' ficaria solto com 'Country = USA', que ja e AND — aqui os parenteses
-- garantem a leitura exata do enunciado.


-- ============================================================================
-- GABARITO — EXERCICIO 4
-- Tabela: orders | Conceitos: IN, BETWEEN (datas), AND multiplo, ORDER BY composto
-- ============================================================================

SELECT
    OrderID,     -- Identificador do pedido.
    OrderDate,   -- Data do pedido; campo do BETWEEN e criterio de ordenacao.
    OrderStatus, -- Status; campo do IN.
    Sales        -- Valor de venda; campo do filtro e criterio de ordenacao.
FROM orders      -- Tabela de pedidos.
WHERE OrderStatus IN ('Shipped', 'Delivered')          -- Lista de status validos.
  AND OrderDate BETWEEN '2025-01-01' AND '2025-06-30'  -- Primeiro semestre de 2025; extremos incluidos.
  AND Sales > 100                                       -- Apenas pedidos acima de 100.
ORDER BY OrderDate DESC,  -- Criterio 1: mais recente primeiro.
         Sales DESC;      -- Criterio 2: empates de data resolvidos pelo maior valor.


-- ============================================================================
-- GABARITO — EXERCICIO 5
-- Tabela: customers | Conceitos: LIKE com _ e %, IS NULL, OR, CONCAT + COALESCE
-- ============================================================================

SELECT
    CustomerID                                        AS id,             -- Identificador do cliente.
    CONCAT(FirstName, ' ', COALESCE(LastName, ''))    AS nome_completo,  -- Tratamento de NULL no sobrenome.
    Score                                             -- Pontuacao; pode ser NULL.
FROM customers                                        -- Tabela consultada.
WHERE LastName IS NULL            -- Criterio 1: cliente sem sobrenome registrado.
   OR FirstName LIKE '_a%'        -- Criterio 2: _ = qualquer caractere; 'a' = segundo caractere exato.
ORDER BY FirstName ASC;           -- Ordena alfabeticamente pelo primeiro nome.
-- Ponto de atencao: Mary (ID 3) satisfaz OS DOIS criterios; aparece apenas uma vez no resultado.


-- ============================================================================
-- GABARITO — EXERCICIO 6
-- Tabela: employees | Conceitos: NOT IN, BETWEEN numerico, ORDER BY composto
-- ============================================================================

SELECT
    EmployeeID, -- Identificador do funcionario.
    FirstName,  -- Primeiro nome.
    LastName,   -- Sobrenome; Mary (ID 3) tem LastName NULL.
    Department, -- Departamento; campo do NOT IN e criterio primario de ordenacao.
    Salary      -- Salario; campo do BETWEEN e criterio secundario de ordenacao.
FROM employees  -- Tabela de funcionarios.
WHERE Department NOT IN ('IT', 'Finance')  -- Exclui IT e Finance (Finance nao existe no dataset).
  AND Salary BETWEEN 50000 AND 80000       -- Faixa salarial; extremos 50000 e 80000 incluidos.
ORDER BY Department ASC,  -- Criterio 1: departamentos em ordem alfabetica.
         Salary DESC;     -- Criterio 2: dentro de cada departamento, maior salario primeiro.


-- ============================================================================
-- GABARITO — EXERCICIO 7
-- Tabela: orders | Conceitos: GROUP BY, HAVING, COUNT(*), SUM, alias no ORDER BY
-- ============================================================================

SELECT
    OrderStatus,                  -- Status do pedido; coluna de agrupamento.
    COUNT(*)    AS total_pedidos, -- COUNT(*) conta todas as linhas do grupo, inclusive com Sales NULL.
    SUM(Sales)  AS total_vendas   -- SUM acumula o valor de venda de cada pedido do grupo.
FROM orders                       -- Tabela de pedidos.
GROUP BY OrderStatus              -- Forma um grupo para cada valor distinto de OrderStatus.
HAVING COUNT(*) > 3               -- Mantem apenas grupos com mais de 3 pedidos.
                                  -- HAVING age sobre grupos; WHERE age sobre linhas individuais.
ORDER BY total_pedidos DESC;      -- Maior numero de pedidos primeiro.
                                  -- ORDER BY pode referenciar alias do SELECT (passo 6 da ordem logica).


-- ============================================================================
-- GABARITO — EXERCICIO 8 — Consulta integradora
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 8a. Quais paises tem mais de 2 clientes com score acima de 500?
-- ----------------------------------------------------------------------------

SELECT
    Country,                     -- Pais; coluna de agrupamento.
    COUNT(*) AS total_clientes   -- Quantidade de clientes que passaram no filtro WHERE.
FROM customers                   -- Tabela consultada.
WHERE Score > 500                -- Passo 2: filtra antes de agrupar; NULL descartado automaticamente.
GROUP BY Country                 -- Passo 3: agrupa por pais.
HAVING COUNT(*) > 2              -- Passo 4: mantem apenas paises com mais de 2 clientes qualificados.
ORDER BY total_clientes DESC;    -- Passo 6: maior contagem primeiro.

-- ----------------------------------------------------------------------------
-- 8b. Quais produtos da categoria Bikes custam acima da media de preco dos Bikes?
-- ----------------------------------------------------------------------------

SELECT
    Product,   -- Nome do produto.
    Category,  -- Categoria.
    Price      -- Preco; comparado com a media calculada pela subquery.
FROM products  -- Tabela consultada.
WHERE Category = 'Bikes'  -- Filtra apenas produtos da categoria Bikes.
  AND Price > (           -- Compara o preco de cada linha com a media calculada abaixo.
      SELECT AVG(Price)   -- Subquery escalar: retorna um unico valor (media dos Bikes = 356,67).
      FROM products
      WHERE Category = 'Bikes'
  )
ORDER BY Price DESC;      -- Mais caro primeiro.

-- ----------------------------------------------------------------------------
-- 8c. Quais pedidos de marco/2025 ainda nao foram despachados?
-- ----------------------------------------------------------------------------

SELECT
    OrderID,     -- Identificador do pedido.
    OrderDate,   -- Data do pedido.
    OrderStatus, -- Status atual.
    ShipDate     -- Data de envio; NULL indica pendente de despacho.
FROM orders      -- Tabela de pedidos.
WHERE OrderDate BETWEEN '2025-03-01' AND '2025-03-31'  -- Apenas pedidos de marco/2025.
  AND ShipDate IS NULL                                  -- Sem data de envio registrada.
ORDER BY OrderDate ASC;  -- Do pedido mais antigo ao mais recente dentro do mes.

-- ----------------------------------------------------------------------------
-- 8d. Qual o maior e o menor salario de cada departamento?
-- ----------------------------------------------------------------------------

SELECT
    Department,                    -- Departamento; coluna de agrupamento.
    MAX(Salary) AS maior_salario,  -- Maior salario dentro do grupo.
    MIN(Salary) AS menor_salario,  -- Menor salario dentro do grupo.
    COUNT(*)    AS total_func      -- Quantidade de funcionarios no departamento.
FROM employees                     -- Tabela de funcionarios.
GROUP BY Department                -- Agrupa por departamento.
ORDER BY maior_salario DESC;       -- Departamento com maior teto salarial primeiro.
