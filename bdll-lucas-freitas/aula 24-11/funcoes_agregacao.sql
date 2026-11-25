/*As funções de agregação no MySQL executam cálculos
em um conjunto de linhas e retornam um único valor como resultado

As mais utilizadas são:

COUNT(): Conta a quantidade de linhas ou registros.

SUM(): Soma os valores de uma coluna numérica.

AVG(): Calcula a média aritmética de uma coluna numérica.

MAX(): Retorna o maior valor.

MIN(): Retorna o menor valor.

Elas são frequentemente usadas junto com a cláusula GROUP BY para agrupar
resultados por categorias*/

SET NAMES utf8mb4;

-- =========================================
-- PARTE 1 - CODIGO DA AULA
-- =========================================

CREATE DATABASE IF NOT EXISTS vendas_db3;
USE vendas_db3;

-- apaga a tabela se ja existir, pra poder rodar o arquivo de novo sem dar erro
DROP TABLE IF EXISTS vendas;

-- Criar a tabela de vendas
CREATE TABLE vendas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    vendedor VARCHAR(50),
    produto VARCHAR(50),
    quantidade INT,
    preco_unitario DECIMAL(10,2)
);

-- Inserindo dados de exemplo
INSERT INTO vendas (vendedor, produto, quantidade, preco_unitario) VALUES
('Ana', 'Notebook', 2, 3500.00),
('Ana', 'Mouse', 5, 150.00),
('Bruno', 'Teclado', 3, 250.00),
('Bruno', 'Monitor', 1, 1200.00),
('Carlos', 'Mouse', 10, 140.00),
('Carlos', 'Teclado', 2, 260.00);

-- Situacao 1: estatisticas gerais da loja
-- nao tem coluna de preco total, entao faz quantidade * preco_unitario dentro do SUM
SELECT
    COUNT(*) AS total_vendas,
    SUM(quantidade * preco_unitario) AS faturamento_total,
    AVG(preco_unitario) AS media_preco,
    MAX(preco_unitario) AS maior_preco,
    MIN(preco_unitario) AS menor_preco
FROM vendas;

-- mesma coisa mas com a media arredondada em 2 casas (ROUND)
SELECT
    COUNT(*) AS total_vendas,
    SUM(quantidade * preco_unitario) AS faturamento_total,
    ROUND(AVG(preco_unitario), 2) AS media_preco,
    MAX(preco_unitario) AS maior_preco,
    MIN(preco_unitario) AS menor_preco
FROM vendas;

-- Situacao 2: quanto cada vendedor vendeu (GROUP BY)
SELECT
    vendedor,
    COUNT(*) AS qtd_vendas,
    SUM(quantidade * preco_unitario) AS faturamento
FROM vendas
GROUP BY vendedor;

-- ordenando do que mais vendeu pro que menos vendeu
SELECT
    vendedor,
    COUNT(*) AS qtd_vendas,
    SUM(quantidade * preco_unitario) AS faturamento
FROM vendas
GROUP BY vendedor
ORDER BY faturamento DESC;

-- Situacao 3: faturamento so do notebook (WHERE filtra antes de somar)
SELECT
    SUM(quantidade * preco_unitario) AS faturamento_notebook
FROM vendas
WHERE produto = 'Notebook';

-- Situacao 4: vendedores que faturaram mais de 2000
-- o WHERE nao funciona com o resultado do SUM, por isso usa o HAVING depois do GROUP BY
SELECT
    vendedor,
    SUM(quantidade * preco_unitario) AS faturamento
FROM vendas
GROUP BY vendedor
HAVING SUM(quantidade * preco_unitario) > 2000;


-- =========================================
-- PARTE 2 - EXERCICIO (E-COMMERCE)
-- =========================================

-- criei outro banco porque a tabela do exercicio tambem se chama vendas
-- e ia dar conflito com a tabela da aula
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

DROP TABLE IF EXISTS vendas;

CREATE TABLE vendas (
    id_pedido INT PRIMARY KEY,
    cliente VARCHAR(50),
    categoria VARCHAR(30),
    valor DECIMAL(10, 2),
    quantidade INT,
    status VARCHAR(20),
    data_venda DATE
);

INSERT INTO vendas VALUES
(1, 'Ana Silva', 'Smartphones', 2500.00, 1, 'Concluido', '2026-01-10'),
(2, 'Carlos Souza', 'Acessórios', 150.00, 3, 'Concluído', '2026-01-12'),
(3, 'Ana Silva', 'Notebooks', 4800.00, 1, 'Concluído', '2026-01-15'),
(4, 'Beatriz Lima', 'Smartphones', 3200.00, 1, 'Cancelado', '2026-01-18'),
(5, 'João Pedro', 'Acessórios', 80.00, 2, 'Concluído', '2026-02-02'),
(6, 'Carlos Souza', 'Notebooks', 5100.00, 1, 'Concluído', '2026-02-05'),
(7, 'Mariana Costa', 'Smartphones', 2900.00, 2, 'Concluído', '2026-02-10'),
(8, 'João Pedro', 'Monitores', 1200.00, 1, 'Concluído', '2026-02-14'),
(9, 'Beatriz Lima', 'Acessórios', 220.00, 4, 'Concluído', '2026-02-20'),
(10, 'Ana Silva', 'Monitores', 1350.00, 1, 'Cancelado', '2026-02-25');

-- 1) quantos pedidos tem no total (contando os cancelados tambem)
SELECT COUNT(*) AS total_pedidos
FROM vendas;

-- 2) faturamento total e valor medio por pedido (so concluidos)
SELECT
    SUM(valor) AS faturamento_total,
    ROUND(AVG(valor), 2) AS ticket_medio
FROM vendas
WHERE status = 'Concluído';

-- 3) menor e maior valor de um pedido concluido
SELECT
    MIN(valor) AS menor_pedido,
    MAX(valor) AS maior_pedido
FROM vendas
WHERE status = 'Concluído';

-- 4) faturamento e quantidade de itens por categoria, do maior pro menor
SELECT
    categoria,
    SUM(valor) AS faturamento,
    SUM(quantidade) AS total_itens
FROM vendas
WHERE status = 'Concluído'
GROUP BY categoria
ORDER BY faturamento DESC;

-- 5) clientes que gastaram mais de 3000 em compras concluidas
SELECT
    cliente,
    SUM(valor) AS total_gasto
FROM vendas
WHERE status = 'Concluído'
GROUP BY cliente
HAVING SUM(valor) > 3000
ORDER BY total_gasto DESC;

-- 6) desafio: por categoria, total de pedidos, ticket medio
-- e a diferenca entre o pedido mais caro e o mais barato (MAX - MIN)
SELECT
    categoria,
    COUNT(*) AS total_pedidos,
    ROUND(AVG(valor), 2) AS ticket_medio,
    MAX(valor) - MIN(valor) AS diferenca
FROM vendas
WHERE status = 'Concluído'
GROUP BY categoria;
