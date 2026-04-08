-- ============================================================
-- Banco de Dados SQL - 1S/2026
-- Aula 01 - Fundamentos de Modelagem de Banco de Dados
-- Script: criacao e populacao do SalesDB (MySQL Workbench)
-- ============================================================
-- Objetivo didatico deste arquivo:
-- 1) Criar um banco de dados relacional.
-- 2) Criar tabelas com chave primaria (PK) e chave estrangeira (FK).
-- 3) Inserir dados de exemplo.
-- 4) Fazer uma consulta final com JOIN para "reconstruir" a visao de negocio.
-- ============================================================

-- ============================================================
-- GUIA PREVIO: O QUE SAO DDL, DML E DQL
-- ============================================================
-- DDL (Data Definition Language)
-- O que faz: define/altera a estrutura do banco (schema).
-- Exemplos tipicos: CREATE, ALTER, DROP, TRUNCATE.
-- Neste script: DROP DATABASE, CREATE DATABASE, CREATE TABLE.
--
-- DML (Data Manipulation Language)
-- O que faz: insere, altera e remove dados das tabelas.
-- Exemplos tipicos: INSERT, UPDATE, DELETE.
-- Neste script: INSERT INTO ... VALUES.
--
-- DQL (Data Query Language)
-- O que faz: consulta dados sem alterar o conteudo armazenado.
-- Comando principal: SELECT.
-- Neste script: SELECT final com JOIN e ORDER BY.
--
-- Comando de sessao (contexto)
-- USE salesdb define qual banco sera usado na sessao atual.
-- ============================================================

-- ============================================================
-- GUIA RAPIDO DE TIPOS DE DADOS USADOS
-- ============================================================
-- INT        : numeros inteiros (sem casas decimais), ex.: 10, 900, -5
-- VARCHAR(n) : texto de tamanho variavel ate n caracteres, ex.: VARCHAR(50)
-- CHAR(n)    : texto de tamanho fixo com n caracteres, ex.: CHAR(1) para 'M'/'F'
-- DATE       : data sem horario, formato padrao 'YYYY-MM-DD'
-- TIMESTAMP  : data e hora, ex.: '2025-01-01 12:34:56'
-- NULL       : ausencia de valor (desconhecido/nao informado)
-- NOT NULL   : campo obrigatorio
-- ============================================================

-- ------------------------------------------------------------
-- PASSO 1 - Recriar o banco de dados
-- ------------------------------------------------------------

-- [DDL] DROP DATABASE
-- Remove o banco se ele ja existir.
-- IF EXISTS evita erro quando o banco ainda nao foi criado.
DROP DATABASE IF EXISTS salesdb;

-- [DDL] CREATE DATABASE
-- Cria o banco novamente.
-- CHARACTER SET define como texto sera armazenado.
-- COLLATE define regras de comparacao/ordenacao de texto.
CREATE DATABASE salesdb
    CHARACTER SET utf8mb4
    COLLATE      utf8mb4_unicode_ci;

-- [COMANDO DE SESSAO] USE
-- Seleciona o banco recem-criado como contexto atual da sessao.
USE salesdb;

-- ============================================================
-- TABELA: customers
-- ============================================================
-- Tabela de clientes.
-- Ideia de normalizacao: os dados do cliente ficam separados de pedidos.
-- Assim, alterar um cliente exige apenas 1 UPDATE na tabela correta.

-- [DDL] CREATE TABLE
CREATE TABLE customers (
    CustomerID  INT          NOT NULL,  -- identificador unico do cliente
    FirstName   VARCHAR(50)  NULL,      -- nome (ate 50 caracteres)
    LastName    VARCHAR(50)  NULL,      -- sobrenome (pode ser NULL)
    Country     VARCHAR(50)  NULL,      -- pais do cliente
    Score       INT          NULL,      -- pontuacao/classificacao do cliente

    -- PK (Primary Key): garante unicidade e nao permite valor NULL.
    CONSTRAINT pk_customers PRIMARY KEY (CustomerID)
)
-- InnoDB suporta transacoes e integridade referencial (FK).
ENGINE = InnoDB
-- Charset padrao da tabela (texto em UTF-8 completo).
DEFAULT CHARSET = utf8mb4;

-- [DML] INSERT INTO
-- INSERT com lista explicita de colunas:
-- boa pratica para evitar problemas se a ordem fisica das colunas mudar.
INSERT INTO customers (CustomerID, FirstName, LastName, Country, Score) VALUES
    (1, 'Jossef',  'Goldberg', 'Germany', 350),
    (2, 'Kevin',   'Brown',    'USA',     900),
    (3, 'Mary',    NULL,       'USA',     750),  -- exemplo de campo opcional (LastName)
    (4, 'Mark',    'Schwarz',  'Germany', 500),
    (5, 'Anna',    'Adams',    'USA',     NULL); -- exemplo de campo opcional (Score)

-- ============================================================
-- TABELA: employees
-- ============================================================
-- Tabela de funcionarios/vendedores.
-- Tambem esta separada de pedidos para evitar redundancia.
-- Destaque didatico: ManagerID referencia a propria tabela (auto-FK).

-- [DDL] CREATE TABLE
CREATE TABLE employees (
    EmployeeID  INT          NOT NULL,  -- identificador unico do funcionario
    FirstName   VARCHAR(50)  NULL,      -- nome
    LastName    VARCHAR(50)  NULL,      -- sobrenome
    Department  VARCHAR(50)  NULL,      -- departamento (Sales, Marketing, etc.)
    BirthDate   DATE         NULL,      -- data de nascimento (YYYY-MM-DD)
    Gender      CHAR(1)      NULL,      -- sexo/genero simplificado (M/F)
    Salary      INT          NULL,      -- salario anual/mensal conforme regra adotada
    ManagerID   INT          NULL,      -- FK para o gerente (que tambem e funcionario)

    -- Chave primaria da tabela.
    CONSTRAINT pk_employees PRIMARY KEY (EmployeeID),

    -- Auto-relacionamento:
    -- cada funcionario pode ter 0 ou 1 gerente;
    -- cada gerente pode ter 0..N subordinados.
    CONSTRAINT fk_employees_manager
        FOREIGN KEY (ManagerID)
        REFERENCES employees (EmployeeID)
        -- Se um gerente for removido, subordinados continuam na tabela,
        -- mas sem referencia de gerente.
        ON DELETE SET NULL
        -- Se EmployeeID do gerente mudar, a FK e atualizada automaticamente.
        ON UPDATE CASCADE,

    -- Indice para acelerar pesquisas por ManagerID e joins hierarquicos.
    INDEX idx_employees_manager (ManagerID)
)
ENGINE = InnoDB
DEFAULT CHARSET = utf8mb4;

-- [DML] INSERT INTO
INSERT INTO employees (EmployeeID, FirstName, LastName, Department, BirthDate, Gender, Salary, ManagerID) VALUES
    (1, 'Frank',   'Lee',    'Marketing', '1988-12-05', 'M', 55000, NULL), -- funcionario de topo (sem gerente)
    (2, 'Kevin',   'Brown',  'Marketing', '1972-11-25', 'M', 65000, 1),
    (3, 'Mary',    NULL,     'Sales',     '1986-01-05', 'F', 75000, 1),
    (4, 'Michael', 'Ray',    'Sales',     '1977-02-10', 'M', 90000, 2),
    (5, 'Carol',   'Baker',  'Sales',     '1982-02-11', 'F', 55000, 3);

-- ============================================================
-- TABELA: products
-- ============================================================
-- Tabela de produtos.
-- Produto nao depende da existencia de pedido (evita anomalia de insercao).

-- [DDL] CREATE TABLE
CREATE TABLE products (
    ProductID   INT          NOT NULL,  -- identificador unico do produto
    Product     VARCHAR(50)  NULL,      -- nome do produto
    Category    VARCHAR(50)  NULL,      -- categoria do produto
    Price       INT          NULL,      -- preco unitario (tipo INT para simplificar a aula)

    CONSTRAINT pk_products PRIMARY KEY (ProductID)
)
ENGINE = InnoDB
DEFAULT CHARSET = utf8mb4;

-- [DML] INSERT INTO
INSERT INTO products (ProductID, Product, Category, Price) VALUES
    (101, 'Bottle', 'Accessories', 10),
    (102, 'Tire',   'Accessories', 15),
    (103, 'Socks',  'Clothing',    20),
    (104, 'Caps',   'Clothing',    25),
    (105, 'Gloves', 'Clothing',    30);

-- ============================================================
-- TABELA: orders
-- ============================================================
-- Tabela central de pedidos/vendas.
-- Cada linha representa um item vendido em um pedido.
-- Esta tabela conecta clientes, vendedores e produtos via FKs.

-- [DDL] CREATE TABLE
CREATE TABLE orders (
    OrderID       INT           NOT NULL,  -- identificador unico do pedido
    ProductID     INT           NULL,      -- FK para products
    CustomerID    INT           NULL,      -- FK para customers
    SalespersonID INT           NULL,      -- FK para employees
    OrderDate     DATE          NULL,      -- data do pedido
    ShipDate      DATE          NULL,      -- data de envio (NULL = ainda nao enviado)
    OrderStatus   VARCHAR(50)   NULL,      -- status: Shipped, Delivered, etc.
    ShipAddress   VARCHAR(255)  NULL,      -- endereco de entrega
    BillAddress   VARCHAR(255)  NULL,      -- endereco de cobranca
    Quantity      INT           NULL,      -- quantidade comprada
    Sales         INT           NULL,      -- valor total da linha
    CreationTime  TIMESTAMP     NULL,      -- data/hora de criacao do registro

    -- Chave primaria do pedido.
    CONSTRAINT pk_orders PRIMARY KEY (OrderID),

    -- FK para cliente.
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (CustomerID)
        REFERENCES customers (CustomerID)
        -- Mantem historico do pedido se cliente for excluido.
        ON DELETE SET NULL
        -- Atualiza FK automaticamente se CustomerID mudar.
        ON UPDATE CASCADE,

    -- FK para vendedor.
    CONSTRAINT fk_orders_salesperson
        FOREIGN KEY (SalespersonID)
        REFERENCES employees (EmployeeID)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    -- FK para produto.
    CONSTRAINT fk_orders_product
        FOREIGN KEY (ProductID)
        REFERENCES products (ProductID)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    -- Indices para acelerar filtros e joins por chaves estrangeiras.
    INDEX idx_orders_customer    (CustomerID),
    INDEX idx_orders_salesperson (SalespersonID),
    INDEX idx_orders_product     (ProductID)
)
ENGINE = InnoDB
DEFAULT CHARSET = utf8mb4;

-- [DML] INSERT INTO
-- Insercao de pedidos de exemplo.
INSERT INTO orders (
    OrderID, ProductID, CustomerID, SalespersonID,
    OrderDate, ShipDate, OrderStatus,
    ShipAddress, BillAddress,
    Quantity, Sales, CreationTime
) VALUES
    (1,  101, 2, 3, '2025-01-01', '2025-01-05', 'Delivered', '9833 Mt. Dias Blv.',  '1226 Shoe St.',      1,  10, '2025-01-01 12:34:56'),
    (2,  102, 3, 3, '2025-01-05', '2025-01-10', 'Shipped',   '250 Race Court',       NULL,                 1,  15, '2025-01-05 23:22:04'),
    (3,  101, 1, 5, '2025-01-10', '2025-01-25', 'Delivered', '8157 W. Book',         '8157 W. Book',       2,  20, '2025-01-10 18:24:08'),
    (4,  105, 1, 3, '2025-01-20', '2025-01-25', 'Shipped',   '5724 Victory Lane',    '',                   2,  60, '2025-01-20 05:50:33'),
    (5,  104, 2, 5, '2025-02-01', '2025-02-05', 'Delivered', NULL,                   NULL,                 1,  25, '2025-02-01 14:02:41'),
    (6,  104, 3, 5, '2025-02-05', '2025-02-10', 'Delivered', '1792 Belmont Rd.',     NULL,                 2,  50, '2025-02-06 15:34:57'),
    (7,  102, 1, 1, '2025-02-15', '2025-02-27', 'Delivered', '136 Balboa Court',     '',                   2,  30, '2025-02-16 06:22:01'),
    (8,  101, 4, 3, '2025-02-18', '2025-02-27', 'Shipped',   '2947 Vine Lane',       '4311 Clay Rd',       3,  90, '2025-02-18 10:45:22'),
    (9,  101, 2, 3, '2025-03-10', '2025-03-15', 'Shipped',   '3768 Door Way',        '',                   2,  20, '2025-03-10 12:59:04'),
    (10, 102, 3, 5, '2025-03-15', '2025-03-20', 'Shipped',   NULL,                   NULL,                 0,  60, '2025-03-16 23:25:15');

-- ============================================================
-- CONSULTA FINAL (verificacao)
-- ============================================================
-- Esta consulta mostra como o SQL combina tabelas normalizadas.
-- JOIN reconecta os dados sem duplicar informacao nas tabelas.

-- [DQL] SELECT
SELECT
    o.OrderID,                                          -- id do pedido
    o.OrderDate,                                        -- data do pedido
    o.OrderStatus,                                      -- status logistica
    CONCAT(c.FirstName, ' ', COALESCE(c.LastName, '')) AS Cliente,    -- nome completo; COALESCE evita NULL
    c.Country                                           AS Pais,
    CONCAT(e.FirstName, ' ', COALESCE(e.LastName, '')) AS Vendedor,   -- nome completo do vendedor
    e.Department,                                       -- departamento do vendedor
    p.Product                                           AS Produto,
    p.Category                                          AS Categoria,
    p.Price                                             AS PrecoUnitario,
    o.Quantity                                          AS Quantidade,
    o.Sales                                             AS ValorTotal
FROM   orders    o
-- JOIN (INNER JOIN) retorna apenas linhas com correspondencia nas tabelas.
JOIN   customers c ON o.CustomerID    = c.CustomerID
JOIN   employees e ON o.SalespersonID = e.EmployeeID
JOIN   products  p ON o.ProductID     = p.ProductID
-- Ordena da data mais antiga para a mais recente.
ORDER  BY o.OrderDate;
