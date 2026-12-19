-- Análise de preços de combustíveis (ANP): novembro/2025 e novembro/2026
-- Banco: combustiveis (PostgreSQL)
-- Modelo: dim_localizacao, dim_posto, dim_produto, dim_bandeira e
--         fat_coleta (granularidade: posto x produto x data)
-- Conteúdo: as 7 perguntas de negócio, na ordem do README
-- COMO RODAR: selecione UMA consulta por vez e aperte F5
--             (sem seleção, o pgAdmin executa tudo e só mostra a última)
-- Medida: preço médio (AVG); a amostra é sinalizada pela contagem de
--         postos e, quando preciso, filtrada com HAVING

-- Pergunta 1: quais os 10 estados com a gasolina mais cara (preço médio) e os 10 mais baratos?

-- 10 estados com a gasolina mais cara (preço médio)
SELECT
	estado,
	ROUND(AVG(valor_venda), 2) AS preco_medio,
	COUNT(*) AS coletas,
	COUNT(DISTINCT p.cnpj) AS postos
FROM
	fat_coleta c
JOIN dim_posto p
	ON c.id_posto = p.id_posto
		JOIN dim_localizacao l
			ON p.id_loc = l.id_loc
				JOIN dim_produto pr
					ON	c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY estado
ORDER BY AVG(valor_venda) DESC
LIMIT 10;

-- Norte lidera; (amostra pequena em AC e RR)

-- 10 estados com a gasolina mais baratos (preço médio)

SELECT
	estado,
	ROUND(AVG(valor_venda), 2) AS preco_medio,
	COUNT(*) AS coletas,
	COUNT(DISTINCT p.cnpj) AS postos
FROM
	fat_coleta c
JOIN dim_posto p
	ON c.id_posto = p.id_posto
		JOIN dim_localizacao l
			ON p.id_loc = l.id_loc
				JOIN dim_produto pr
					ON	c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY estado
ORDER BY AVG(valor_venda)
LIMIT 10;

-- Mais baratos: PB, MG, PI, RS e SP (todos entre 6,15 e 6,23).

-- Pergunta 2: como o preço médio da gasolina varia entre as 5 regiões do país?

SELECT
	regiao,
	ROUND(AVG(valor_venda), 2) AS preco_medio,
	COUNT(*) AS coletas,
	COUNT(DISTINCT p.cnpj) AS postos
FROM
	fat_coleta c
JOIN dim_posto p
	ON c.id_posto = p.id_posto
		JOIN dim_localizacao l
			ON p.id_loc = l.id_loc
				JOIN dim_produto pr
					ON	c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY regiao
ORDER BY preco_medio;

-- SE 6,26 (3.499 postos) | S 6,31 (1.223) | CO 6,45 (603) | NE 6,46 (1.355) | N 6,81 (456)


-- Pergunta 3: municípios com a gasolina mais cara (mínimo de 21 postos por município)


SELECT 
	estado,
	municipio,
	ROUND(AVG(valor_venda),2) AS valor_medio,
	COUNT(DISTINCT po.cnpj) AS quantidade_postos
FROM	
	fat_coleta c
JOIN dim_posto po
	ON c.id_posto = po.id_posto
		JOIN dim_localizacao l
			ON po.id_loc = l.id_loc
				JOIN dim_produto pr
					ON c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY municipio , estado
HAVING COUNT(DISTINCT po.cnpj) > 20
ORDER BY valor_medio DESC
LIMIT 10;
/*
"RO"	"PORTO VELHO"	7.18	25
"AM"	"MANAUS"	6.91	59
"PE"	"PETROLINA"	6.87	21
"TO"	"PALMAS"	6.84	32
"BA"	"VITORIA DA CONQUISTA"	6.81	21
"PR"	"CURITIBA"	6.76	96
"SP"	"BARUERI"	6.74	31
"PA"	"PARAUAPEBAS"	6.68	22
"SP"	"ATIBAIA"	6.67	25
"PR"	"MARINGA"	6.65	31
*/

-- Pergunta 4a: quais bandeiras têm o preço médio da gasolina mais alto e mais baixo? (mínimo de 11 postos por bandeira)



SELECT
	bandeira,
	ROUND(AVG(valor_venda), 2) AS valor,
	COUNT(DISTINCT id_posto) AS contagem
FROM 
	fat_coleta c
JOIN dim_bandeira b
	ON c.id_bandeira = b.id_bandeira
		JOIN dim_produto pr
			ON c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY bandeira
HAVING COUNT(DISTINCT id_posto) > 10
ORDER BY valor DESC;


SELECT
	bandeira,
	ROUND(AVG(valor_venda), 2) AS valor,
	COUNT(DISTINCT id_posto) AS contagem
FROM 
	fat_coleta c
JOIN dim_bandeira b
	ON c.id_bandeira = b.id_bandeira
		JOIN dim_produto pr
			ON c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY bandeira
HAVING COUNT(DISTINCT id_posto) > 10
ORDER BY valor;

-- Pergunta 4b: E os postos de bandeira branca cobram menos que os das marcas grandes?

SELECT 
	CASE
		WHEN bandeira = 'BRANCA' THEN 'BRANCA' ELSE 'MARCA' END AS bandeiras,
		ROUND(AVG(valor_venda),2) AS valor,
		COUNT(DISTINCT id_posto) AS contagem
FROM 
	fat_coleta c
JOIN dim_bandeira b
	ON c.id_bandeira = b.id_bandeira
		JOIN dim_produto pr
			ON c.id_produto = pr.id_produto
WHERE produto = 'GASOLINA'
GROUP BY bandeiras
ORDER BY bandeiras;

-- Extra: a branca pode parecer mais barata só por estar concentrada em regiões mais baratas, como o Sudeste.
-- A diferença continua dentro de cada região, ou desaparece em alguma?
SELECT 
	regiao,
	CASE
		WHEN bandeira = 'BRANCA' THEN 'BRANCA' ELSE 'MARCA' END AS bandeiras,
		ROUND(AVG(valor_venda),2) AS valor,
		COUNT(DISTINCT cnpj) AS contagem
FROM 
	fat_coleta c
JOIN dim_bandeira b
	ON c.id_bandeira = b.id_bandeira
		JOIN dim_produto pr
			ON c.id_produto = pr.id_produto
				JOIN dim_posto po
					ON c.id_posto = po.id_posto
						JOIN dim_localizacao l
							ON po.id_loc = l.id_loc
WHERE produto = 'GASOLINA'
GROUP BY regiao, bandeiras
ORDER BY regiao, bandeiras;

-- Pergunta 5a: Quanto a aditivada custa a mais que a comum?

SELECT
	produto,
	ROUND(AVG(valor_venda),2) AS valor,
	COUNT(DISTINCT id_posto) AS contagem
FROM
	fat_coleta c
JOIN dim_produto pr
	ON c.id_produto = pr.id_produto
WHERE produto IN ('GASOLINA', 'GASOLINA ADITIVADA')
GROUP BY produto
ORDER BY produto;

-- Pergunta 5b: isso muda por estado?

SELECT
	estado,
	ROUND(AVG(CASE WHEN produto = 'GASOLINA' THEN valor_venda END), 2) AS gasolina,
	ROUND(AVG(CASE WHEN produto = 'GASOLINA ADITIVADA' THEN valor_venda END), 2) AS aditivada,
	ROUND(AVG(CASE WHEN produto = 'GASOLINA ADITIVADA' THEN valor_venda END)
	    - AVG(CASE WHEN produto = 'GASOLINA' THEN valor_venda END), 2) AS diferenca,
	COUNT(DISTINCT cnpj) AS postos
FROM
	fat_coleta c
JOIN dim_produto pr
	ON c.id_produto = pr.id_produto
		JOIN dim_posto po
			ON c.id_posto = po.id_posto
				JOIN dim_localizacao l
					ON po.id_loc = l.id_loc
WHERE produto IN ('GASOLINA', 'GASOLINA ADITIVADA')
GROUP BY estado
ORDER BY diferenca DESC;

-- Pergunta 6: Em quais estados o etanol compensa mais que a gasolina (regra dos 70%)?
-- CASE compara a razão sem arredondar
SELECT
	estado,

	ROUND(AVG(CASE WHEN produto = 'GASOLINA' THEN valor_venda END), 2) AS gasolina,
	ROUND(AVG(CASE WHEN produto = 'ETANOL' THEN valor_venda END), 2) AS etanol,

	ROUND(AVG(CASE WHEN produto = 'ETANOL' THEN valor_venda END)
	    / AVG(CASE WHEN produto = 'GASOLINA' THEN valor_venda END), 2) AS razao,

	CASE
		WHEN AVG(CASE WHEN produto = 'ETANOL' THEN valor_venda END)
		   / AVG(CASE WHEN produto = 'GASOLINA' THEN valor_venda END) <= 0.70
		THEN 'ETANOL'
		ELSE 'GASOLINA'
	END AS compensa,

	COUNT(DISTINCT cnpj) AS postos
FROM
	fat_coleta c
JOIN dim_produto pr
	ON c.id_produto = pr.id_produto
		JOIN dim_posto po
			ON c.id_posto = po.id_posto
				JOIN dim_localizacao l
					ON po.id_loc = l.id_loc
WHERE produto IN ('ETANOL', 'GASOLINA') 
GROUP BY estado                           
ORDER BY razao;

-- Pergunta 7: O preço médio mudou entre nov/2025 e nov/2026?

-- Brasil
WITH medias AS (
    SELECT
        produto,
        AVG(CASE WHEN EXTRACT(YEAR FROM data_coleta) = 2025 THEN valor_venda END) AS media_2025,
        AVG(CASE WHEN EXTRACT(YEAR FROM data_coleta) = 2026 THEN valor_venda END) AS media_2026
    FROM fat_coleta c
	JOIN dim_produto pr
		ON c.id_produto = pr.id_produto
	GROUP BY produto
)
SELECT
    produto,
    ROUND(media_2025, 2) AS "2025",
    ROUND(media_2026, 2) AS "2026",
    ROUND( (media_2026 - media_2025) / media_2025 * 100, 2) AS variacao_pct
FROM medias
ORDER BY produto;

-- por estado
-- Atenção: estados com poucos postos (AP com 1 posto no etanol, RR com 11) têm variação pouco confiável
WITH medias AS (
    SELECT
        estado,
        produto,
        AVG(CASE WHEN EXTRACT(YEAR FROM data_coleta) = 2025 THEN valor_venda END) AS media_2025,
        AVG(CASE WHEN EXTRACT(YEAR FROM data_coleta) = 2026 THEN valor_venda END) AS media_2026,
        COUNT(DISTINCT cnpj) AS postos
    FROM fat_coleta c
    JOIN dim_produto pr
        ON c.id_produto = pr.id_produto
    JOIN dim_posto po
        ON c.id_posto = po.id_posto
    JOIN dim_localizacao l
        ON po.id_loc = l.id_loc
    GROUP BY estado, produto
)
SELECT
    estado,
    produto,
    ROUND(media_2025, 2) AS "2025",
    ROUND(media_2026, 2) AS "2026",
    ROUND((media_2026 - media_2025) / media_2025 * 100, 2) AS variacao_pct,
    postos
FROM medias
ORDER BY produto, variacao_pct DESC; 

	

