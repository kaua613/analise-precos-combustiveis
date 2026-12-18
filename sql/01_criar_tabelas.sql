-- 01_criar_tabelas.sql
-- Banco: combustiveis (PostgreSQL)
-- Modelo: dimensões (localização, posto, produto, bandeira) + fato de coletas

-- Recria o modelo do zero (a fato primeiro, porque depende das outras).
-- A stg_coletas fica de fora para não perder o CSV já importado.
DROP TABLE IF EXISTS fat_coleta, dim_posto, dim_localizacao, dim_produto, dim_bandeira;

-- Tabela de passagem: recebe o CSV limpo inteiro, na mesma ordem das colunas
CREATE TABLE IF NOT EXISTS stg_coletas(
	regiao VARCHAR(100),
	estado VARCHAR(100),
	municipio VARCHAR(100),
	cnpj VARCHAR(100),
	produto VARCHAR(100),
	data_coleta DATE,
	valor_venda DECIMAL(10,2),
	bandeira VARCHAR(100),
	ano INT
);

CREATE TABLE dim_localizacao(
	id_loc SERIAL PRIMARY KEY,
	regiao VARCHAR(100) NOT NULL,
	estado VARCHAR(100) NOT NULL,
	municipio VARCHAR(100) NOT NULL,
	UNIQUE (estado, municipio)  -- o município sozinho não é único (ex.: VALENCA)
);

CREATE TABLE dim_posto(
	id_posto SERIAL PRIMARY KEY,
	cnpj VARCHAR(100) NOT NULL UNIQUE,
	id_loc INT NOT NULL,
	FOREIGN KEY (id_loc) REFERENCES dim_localizacao (id_loc)
);

CREATE TABLE dim_produto(
	id_produto SERIAL PRIMARY KEY,
	produto VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE dim_bandeira(
	id_bandeira SERIAL PRIMARY KEY,
	bandeira VARCHAR(100) NOT NULL UNIQUE
);

-- Granularidade: um posto x um produto x uma data
-- A bandeira fica na fato porque o posto pode trocar de bandeira ao longo do tempo
CREATE TABLE fat_coleta(
	id_posto INT,
	id_produto INT,
	data_coleta DATE,
	valor_venda DECIMAL(10,2) NOT NULL,
	id_bandeira INT NOT NULL,

	PRIMARY KEY (id_posto, id_produto, data_coleta),

	FOREIGN KEY (id_posto) REFERENCES dim_posto(id_posto),
	FOREIGN KEY (id_produto) REFERENCES dim_produto(id_produto),
	FOREIGN KEY (id_bandeira) REFERENCES dim_bandeira(id_bandeira)
);
