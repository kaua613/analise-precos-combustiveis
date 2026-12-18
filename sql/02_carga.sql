-- 02_carga.sql
-- Pré-requisito: stg_coletas já importada pelo pgAdmin
-- (Import/Export Data: dados_limpos.csv, formato csv, header ligado, delimitador ;, encoding UTF8)
-- Ordem: dimensões primeiro, fato por último.

-- Dimensões simples
INSERT INTO dim_produto (produto)
SELECT DISTINCT produto
FROM stg_coletas;

INSERT INTO dim_bandeira (bandeira)
SELECT DISTINCT bandeira
FROM stg_coletas;

-- O DISTINCT com várias colunas olha a combinação (VALENCA entra duas vezes, uma por estado)
INSERT INTO dim_localizacao (regiao, estado, municipio)
SELECT DISTINCT regiao, estado, municipio
FROM stg_coletas;

-- Posto: o JOIN descobre o id_loc a partir de estado + município
INSERT INTO dim_posto (cnpj, id_loc)
SELECT DISTINCT s.cnpj, l.id_loc
FROM stg_coletas s
JOIN dim_localizacao l
  ON s.estado = l.estado
 AND s.municipio = l.municipio;

-- Fato: troca os textos pelos IDs das dimensões
INSERT INTO fat_coleta (id_posto, id_produto, data_coleta, valor_venda, id_bandeira)
SELECT p.id_posto, pr.id_produto, s.data_coleta, s.valor_venda, b.id_bandeira
FROM stg_coletas s
JOIN dim_posto p     ON s.cnpj = p.cnpj
JOIN dim_produto pr  ON s.produto = pr.produto
JOIN dim_bandeira b  ON s.bandeira = b.bandeira;

-- Conferências (esperado: 3, 47, 417, 7202 e 95808)
SELECT 'dim_produto' AS tabela, COUNT(*) AS linhas FROM dim_produto
UNION ALL SELECT 'dim_bandeira', COUNT(*) FROM dim_bandeira
UNION ALL SELECT 'dim_localizacao', COUNT(*) FROM dim_localizacao
UNION ALL SELECT 'dim_posto', COUNT(*) FROM dim_posto
UNION ALL SELECT 'fat_coleta', COUNT(*) FROM fat_coleta;
