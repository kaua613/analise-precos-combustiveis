# Preços de combustíveis no Brasil (ANP): novembro/2025 e novembro/2026

Projeto de análise de dados de ponta a ponta com a série histórica de preços de combustíveis da ANP: limpeza em **Python (pandas)**, modelagem e carga em **PostgreSQL**, sete perguntas de negócio respondidas em **SQL** e um dashboard em **Power BI**.

**Ferramentas:** Python (pandas) · PostgreSQL · SQL (JOIN, GROUP BY, HAVING, CASE WHEN, CTE) · Power BI (DAX) · Git

---

## Principais achados

1. **A gasolina ficou cerca de 5% mais cara em um ano, e o etanol ficou praticamente parado.** Gasolina comum de R$ 6,19 para R$ 6,50 (+5,04%), aditivada de R$ 6,39 para R$ 6,71 (+5,00%) e etanol de R$ 4,44 para R$ 4,46 (+0,39%).
2. **O etanol passou a compensar em mais estados.** Pela regra popular dos 70% (etanol compensa quando custa até 70% do preço da gasolina), a razão nacional caiu de **0,72 para 0,69**, e o número de estados em que o etanol compensa subiu de **4 para 10**.
3. **O Norte é a região mais cara e o Sudeste a mais barata:** R$ 6,81 contra R$ 6,26 na gasolina, uma diferença de R$ 0,55 por litro.
4. **Postos de bandeira branca cobram em média R$ 0,17 a menos** que os de marcas (cerca de 2,6%), e a diferença aparece em todas as regiões (no Nordeste, é praticamente um empate).
5. **A gasolina aditivada custa R$ 0,20 a mais que a comum** em média, mas o valor varia de R$ 0,06 (RN) a R$ 0,30 (AP).
6. **Média e máximo contam histórias diferentes:** São Paulo tem o posto mais caro do país (R$ 9,29, em Barueri), mas está entre os estados com a gasolina mais barata na média.

---

## Dashboard

| Visão geral (gasolina) | Etanol ou gasolina? (2025) |
|---|---|
| ![Visão geral](dashboard/pagina1_visao_geral.png) | ![Etanol ou gasolina em 2025](dashboard/pagina2_etanol_gasolina_2025.png) |

| Etanol ou gasolina? (2026) | Variação 2025 contra 2026 (gasolina) |
|---|---|
| ![Etanol ou gasolina em 2026](dashboard/pagina2_etanol_gasolina_2026.png) | ![Variação da gasolina](dashboard/pagina3_variacao_gasolina.png) |

![Variação do etanol](dashboard/pagina3_variacao_etanol.png)

O arquivo [`dashboard/dashboard-combustivel.pbix`](dashboard/dashboard-combustivel.pbix) tem três páginas: **visão geral** (preço médio por estado, região e bandeira), **etanol contra gasolina** (razão por estado com a linha dos 70% e a diferença da aditivada) e **2025 contra 2026** (variação percentual por produto e por estado). Há também uma versão em PDF na mesma pasta e um tema próprio ([`tema_combustiveis.json`](dashboard/tema_combustiveis.json)).

Os dados foram importados do PostgreSQL (modo Importar). O arquivo abre sem o banco, mas para atualizar os dados é preciso ter o banco `combustiveis` local.

Medidas DAX principais:

```
Preço Médio = AVERAGE(Coleta[valor_venda])
Postos = DISTINCTCOUNT(Coleta[id_posto])
Preço 2025 = CALCULATE([Preço Médio], Coleta[Ano] = 2025)
Preço 2026 = CALCULATE([Preço Médio], Coleta[Ano] = 2026)
Variação % = DIVIDE([Preço 2026] - [Preço 2025], [Preço 2025])
Razão Etanol Gasolina = DIVIDE([Preço Etanol], [Preço Gasolina])
```

Todos os números do dashboard foram conferidos contra os resultados das consultas SQL.

---

## Estrutura do repositório

```
analise-precos-combustiveis/
├── dados/
│   ├── brutos/                  # CSVs originais da ANP (não versionados)
│   └── limpos/dados_limpos.csv  # resultado da limpeza (95.808 linhas)
├── 01_limpeza.ipynb             # limpeza e junção dos dados em Python
├── sql/
│   ├── 01_criar_tabelas.sql     # modelo do banco
│   ├── 02_carga.sql             # carga das dimensões e da tabela fato
│   └── 03_consultas.sql         # as 7 perguntas de negócio
├── dashboard/                   # .pbix, PDF, tema e prints
└── README.md
```

---

## Dados

- **Fonte:** [Série histórica de preços de combustíveis (dados abertos da ANP)](https://www.gov.br/anp/pt-br/centrais-de-conteudo/dados-abertos), arquivos de gasolina e etanol de novembro de 2025 e novembro de 2026.
- **Produtos:** gasolina comum, gasolina aditivada e etanol.
- **Tamanho:** 43.066 linhas em 2025 (03/11 a 28/11) e 52.746 em 2026 (02/11 a 30/11), com 16 colunas cada.
- **Depois da limpeza:** 95.808 coletas, 7.202 postos, 417 combinações município + estado, 27 estados, 5 regiões e 47 bandeiras.

Cada linha do arquivo é **uma coleta de preço de um posto, para um produto, em uma data** (a granularidade do modelo).

---

## Limpeza dos dados (Python)

Feita no notebook [`01_limpeza.ipynb`](01_limpeza.ipynb), como uma função `limpar_arquivo()` aplicada aos dois arquivos.

| Decisão | Motivo |
|---|---|
| Leitura com `sep=";"`, `encoding="utf-8-sig"` e `dtype=str` | O arquivo usa ponto e vírgula e traz um caractere invisível (BOM) no início. Ler tudo como texto evita tipos adivinhados errados |
| Mantidas 8 colunas: região, estado, município, CNPJ, bandeira, produto, valor de venda e data | São as que as perguntas usam |
| Descartada a coluna **Valor de Compra** | 100% vazia |
| Descartados **Complemento e demais dados de endereço** (rua, número, bairro, CEP) | As análises vão do município para cima. O Complemento era cerca de 78% vazio |
| Descartada a **Unidade de Medida** | Todas as linhas eram `R$ / litro` |
| `strip()` em todas as colunas de texto | O CNPJ vinha com um espaço no começo (19 caracteres no lugar de 18) |
| Valor de venda: vírgula trocada por ponto e conversão para `float` | O arquivo usa vírgula decimal |
| Data convertida de dia/mês/ano e criada a coluna `Ano` | Separar 2025 de 2026 |
| Linhas duplicadas | Nenhuma encontrada |

### Preços absurdos: verificar antes de remover

Os preços mínimo e máximo de cada produto foram comparados com o **histórico do próprio posto** e com os **outros postos do município**. Um erro costuma aparecer uma vez só e destoar; um preço real se repete em várias coletas ou em vários postos.

**Removidas 4 linhas de 95.812 (identificadas por CNPJ + produto + valor):**

- Gasolina aditivada a R$ 9,99 em Votuporanga/SP e em Tupã/SP, onde os demais postos ficavam em torno de R$ 6
- Etanol a R$ 3,19 em Paranaguá/PR, em um posto que variou 3,99, 3,19 e 4,19 nas três coletas
- Gasolina a R$ 5,09 em Rio Claro/SP, preço isolado enquanto os postos mais baratos da cidade repetiam R$ 5,85

**Mantidos, por serem reais:** gasolina a R$ 9,29 e aditivada a R$ 9,59 em Barueri/SP (vários postos da cidade cobram valores parecidos), etanol a R$ 6,49 em Serra Talhada/PE, etanol a R$ 3,39 em Americana/SP e aditivada a R$ 5,19 em São José dos Campos/SP.

Também foram testadas regras automáticas (por exemplo, "remover o que passa de 30% da mediana do estado") e **descartadas**, porque eliminavam preços reais, como cidades caras da Amazônia e promoções de etanol em Goiânia.

---

## Modelo do banco (PostgreSQL)

Modelo estrela com uma tabela fato (`fat_coleta`) e quatro dimensões.

```mermaid
erDiagram
    dim_localizacao ||--o{ dim_posto : "id_loc"
    dim_posto ||--o{ fat_coleta : "id_posto"
    dim_produto ||--o{ fat_coleta : "id_produto"
    dim_bandeira ||--o{ fat_coleta : "id_bandeira"

    dim_localizacao {
        int id_loc PK
        varchar regiao
        varchar estado
        varchar municipio
    }
    dim_posto {
        int id_posto PK
        varchar cnpj
        int id_loc FK
    }
    dim_produto {
        int id_produto PK
        varchar produto
    }
    dim_bandeira {
        int id_bandeira PK
        varchar bandeira
    }
    fat_coleta {
        int id_posto PK, FK
        int id_produto PK, FK
        date data_coleta PK
        int id_bandeira FK
        decimal valor_venda
    }
```

Decisões de modelagem:

- **Granularidade:** posto × produto × data. A chave primária da fato é composta (`id_posto`, `id_produto`, `data_coleta`), o que impede carregar a mesma coleta duas vezes.
- **Bandeira na tabela fato, e não na dimensão do posto:** 271 dos 7.202 postos **trocaram de bandeira** entre 2025 e 2026. Guardar a bandeira no posto atribuiria os preços à marca errada.
- **Localização em uma dimensão só:** região, estado e município formam uma hierarquia. O município sozinho não é único (existe **Valença** em dois estados), por isso a restrição `UNIQUE (estado, municipio)`.
- **Carga em duas etapas:** o CSV limpo é importado em uma tabela de passagem (`stg_coletas`) e distribuído para o modelo com `INSERT ... SELECT DISTINCT` e `JOIN`s.

---

## Análises (SQL)

Todas as consultas estão em [`sql/03_consultas.sql`](sql/03_consultas.sql). As perguntas 1 a 4 usam a gasolina comum, com os dois novembros juntos.

### 1. Quais estados têm a gasolina mais cara e mais barata?

Por **preço médio**, e não pelo máximo: o máximo é definido por um posto só.

| Mais caros | Preço médio | Postos | | Mais baratos | Preço médio | Postos |
|---|---|---|---|---|---|---|
| AC | 7,45 | 17 | | PB | 6,15 | 103 |
| RR | 7,31 | 16 | | MG | 6,20 | 685 |
| RO | 7,13 | 75 | | PI | 6,20 | 94 |
| AM | 7,03 | 76 | | RS | 6,20 | 485 |
| SE | 6,68 | 44 | | SP | 6,23 | 2.200 |

O Norte lidera, mas **AC e RR têm só 16 e 17 postos**: a diferença para o Sudeste é grande o bastante para ser confiável, mas a posição exata entre eles não é.

### 2. Como o preço varia entre as regiões?

| Região | Preço médio | Postos |
|---|---|---|
| Sudeste | 6,26 | 3.499 |
| Sul | 6,31 | 1.223 |
| Centro-Oeste | 6,45 | 603 |
| Nordeste | 6,46 | 1.355 |
| Norte | 6,81 | 456 |

O Norte custa R$ 0,55 a mais que o Sudeste. Centro-Oeste e Nordeste estão em **empate técnico** (1 centavo). A região mais barata é também a de maior amostra, o que é uma coincidência de contagem, não uma explicação.

### 3. Quais municípios têm a gasolina mais cara?

Exigindo **pelo menos 21 postos por município**, para que um posto isolado não defina a média (e agrupando por município + estado, por causa de Valença).

| Município | Preço médio | Postos |
|---|---|---|
| Porto Velho/RO | 7,18 | 25 |
| Manaus/AM | 6,91 | 59 |
| Petrolina/PE | 6,87 | 21 |
| Palmas/TO | 6,84 | 32 |
| Vitória da Conquista/BA | 6,81 | 21 |
| Curitiba/PR | 6,76 | 96 |
| Barueri/SP | 6,74 | 31 |
| Parauapebas/PA | 6,68 | 22 |
| Atibaia/SP | 6,67 | 25 |
| Maringá/PR | 6,65 | 31 |

O ranking **depende do limite escolhido**: com um mínimo de 10 postos, o topo seria ocupado por um município pequeno de Alagoas.

### 4. Quais bandeiras cobram mais e menos, e a branca é mais barata?

**4a. Ranking de bandeiras** (mínimo de 11 postos):

| Mais caras | Preço médio | Postos | | Mais baratas | Preço médio | Postos |
|---|---|---|---|---|---|---|
| Equador | 7,13 | 24 | | Rodoil | 6,17 | 38 |
| Atem's | 7,08 | 28 | | Charrua | 6,17 | 28 |
| Dislub | 6,54 | 14 | | Stang | 6,20 | 14 |
| SP | 6,53 | 18 | | **Branca** | **6,25** | **2.531** |
| Taurus | 6,51 | 24 | | ALE | 6,27 | 205 |

Só Equador e Atem's se destacam; do 3º ao 10º lugar a diferença total é de 16 centavos. O preço médio por bandeira **mistura o efeito da marca com o da região**: as duas mais caras operam em estados onde todos os preços são altos.

**4b. Branca contra marcas:**

| Grupo | Preço médio | Postos |
|---|---|---|
| Branca | 6,25 | 2.531 |
| Marcas | 6,42 | 4.822 |

A branca cobra R$ 0,17 a menos (cerca de 2,6%). A soma dos postos (7.353) passa do total (7.136) porque cerca de 217 postos trocaram de bandeira e aparecem nos dois grupos.

Para checar se a diferença vem só de a branca estar concentrada em regiões baratas, a mesma comparação foi feita por região:

| Região | Branca | Marcas | Diferença |
|---|---|---|---|
| Sudeste | 6,09 | 6,35 | 0,26 |
| Norte | 6,64 | 6,87 | 0,23 |
| Sul | 6,20 | 6,35 | 0,15 |
| Centro-Oeste | 6,39 | 6,49 | 0,10 |
| Nordeste | 6,45 | 6,46 | 0,01 |

A branca é mais barata em **todas** as regiões, então o efeito não é só de localização. Dentro de cada região ainda há mistura de estados e cidades.

### 5. Quanto a aditivada custa a mais que a comum, e isso muda por estado?

No país: aditivada R$ 6,56 contra R$ 6,36 da comum, **R$ 0,20 a mais (cerca de 3,1%)**.

Por estado, a diferença vai de **R$ 0,06 (RN) a R$ 0,30 (AP)**, com mediana de R$ 0,17. Nenhum estado tem a aditivada mais barata que a comum.

| Maior diferença | R$ | Postos | | Menor diferença | R$ | Postos |
|---|---|---|---|---|---|---|
| AP | 0,30 | 33 | | RN | 0,06 | 78 |
| SP | 0,28 | 2.214 | | RR | 0,07 | 16 |
| MG | 0,24 | 691 | | AM | 0,08 | 77 |
| PI | 0,22 | 94 | | SE | 0,08 | 45 |
| RS | 0,21 | 487 | | DF | 0,08 | 98 |

O número nacional (0,20) é puxado por São Paulo, que tem a maior amostra; a mediana dos estados (0,17) descreve melhor o estado típico. Há um padrão que vale investigar, **sem tratar como conclusão**: onde a gasolina comum é mais barata (SP, MG, PI, RS), a diferença tende a ser maior; no Norte, onde a comum é mais cara, tende a ser menor (correlação de cerca de −0,59 entre os 27 estados).

### 6. Em quais estados o etanol compensa (regra dos 70%)?

A regra popular diz que o etanol compensa quando custa até 70% do preço da gasolina comum, porque rende cerca de 30% menos. A razão é calculada sobre as médias de cada estado, e a comparação com 0,70 usa a razão **sem arredondar** (MG, AC e DF aparecem como 0,70 na tela, mas só MG está abaixo do limite).

Com os dois novembros juntos, o etanol compensa em **6 estados**:

| Estado | Razão | Postos |
|---|---|---|
| MT | 0,64 | 134 |
| MS | 0,64 | 97 |
| SP | 0,66 | 2.217 |
| GO | 0,68 | 279 |
| PR | 0,68 | 460 |
| MG | 0,70 | 691 |

No outro extremo ficam AP (0,89), MA (0,80) e RS (0,78).

**Por ano, a história muda:**

| | Razão nacional | Estados em que o etanol compensa |
|---|---|---|
| Novembro de 2025 | 0,72 | **4**: MS, MT, PR e SP |
| Novembro de 2026 | 0,69 | **10**: os 4 anteriores, mais AC, AM, BA, DF, GO e MG |

O AM (0,6988) está praticamente no limite. A regra dos 70% é uma aproximação: o resultado real depende do consumo de cada carro.

### 7. O preço mudou entre novembro de 2025 e novembro de 2026?

Feita com CTE (`WITH`) e a variação calculada como (2026 − 2025) ÷ 2025, **arredondando só no final**. Arredondar as médias antes da conta mudaria o resultado do etanol de +0,39% para +0,45%.

**No país:**

| Produto | 2025 | 2026 | Variação |
|---|---|---|---|
| Etanol | 4,44 | 4,46 | +0,39% |
| Gasolina | 6,19 | 6,50 | +5,04% |
| Gasolina aditivada | 6,39 | 6,71 | +5,00% |

**Por estado:**

- **Gasolina:** o Piauí (+12,2%), o Ceará (+10,2%) e Roraima (+8,9%) lideram a alta. O **Acre foi o único estado com queda** (−0,8%) e o Rio Grande do Sul ficou parado.
- **Etanol:** a média nacional (+0,39%) esconde movimentos opostos: **15 estados subiram e 12 caíram**, de +8,7% no Espírito Santo (ES) a −10,1% no Amazonas (AM). Também caíram Goiás (−6,9%), Mato Grosso (−6,0%) e Acre (−5,9%).

O Amapá tem **um único posto de etanol** na base, então sua variação (+0,9%) não é confiável. No dashboard, o gráfico por estado só mostra estados com mais de 10 postos.

---

## Limitações

- **Só dois meses de novembro.** É uma comparação entre o mesmo mês de dois anos, não uma série de preços ao longo do ano, e não captura sazonalidade (por exemplo, a entressafra da cana).
- **Os postos pesquisados não são os mesmos nos dois anos** (43 mil linhas em 2025 e 52 mil em 2026), por isso as comparações usam médias, e nunca totais.
- **Médias simples.** Não são ponderadas por volume de vendas nem por população.
- **Amostra desigual entre estados.** AC, RR e AP têm poucos postos, e suas posições nos rankings são frágeis. Onde isso importa, a contagem de postos aparece ao lado.
- **Preço por bandeira mistura marca e região.**
- **Correlações observadas não são causas.** Padrões como "estados onde o etanol compensa são fortes na produção de cana" são hipóteses plausíveis, não resultados dos dados.
- **A regra dos 70% é uma aproximação** e depende do consumo do veículo.

---

## Como reproduzir

1. Baixe os CSVs de gasolina e etanol de novembro de 2025 e de novembro de 2026 na página de dados abertos da ANP e salve em `dados/brutos/` como `25-11-gasolina-etanol.csv` e `26-11-gasolina-etanol.csv`.
2. Execute o notebook `01_limpeza.ipynb` (requer Python 3 e pandas). Ele gera `dados/limpos/dados_limpos.csv`.
3. No PostgreSQL, crie o banco `combustiveis` e rode `sql/01_criar_tabelas.sql`.
4. Importe `dados_limpos.csv` na tabela `stg_coletas` (formato csv, cabeçalho ligado, delimitador `;`, encoding UTF8). No pgAdmin: botão direito na tabela → *Import/Export Data*.
5. Rode `sql/02_carga.sql`. Os resultados esperados são 3 produtos, 47 bandeiras, 417 localidades, 7.202 postos e 95.808 coletas.
6. Rode as consultas de `sql/03_consultas.sql`, uma de cada vez.
7. Abra `dashboard/dashboard-combustivel.pbix` no Power BI Desktop.

---

## O que este projeto mostra

- Limpeza e validação de dados reais com decisões documentadas (inclusive o que **não** remover)
- Modelagem dimensional com justificativa a partir dos próprios dados
- SQL analítico: `JOIN`, `GROUP BY`, `HAVING`, `CASE WHEN`, agregação condicional e CTE
- Cuidado com amostra, arredondamento e correlação contra causalidade
- Dashboard em Power BI com medidas DAX, validado contra o SQL

---

**Autor:** [kaua613](https://github.com/kaua613)
**Fonte dos dados:** Agência Nacional do Petróleo, Gás Natural e Biocombustíveis (ANP).
