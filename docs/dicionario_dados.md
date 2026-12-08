# Dicionário de dados

Projeto: Desmatamento na Amazônia Legal (3ª VA de Data Science).
Banco: `dados/projeto.db` (SQLite), gerado por `notebooks/02_etl_sql.ipynb` a partir dos CSVs de `dados/tratados/`, que por sua vez são gerados por `notebooks/01_extracao_integracao.ipynb`.

O fluxo completo está em [fluxo_pipeline.md](fluxo_pipeline.md).

## Visão geral das tabelas

| Tabela (SQLite) | Arquivo tratado | Granularidade (1 linha =) | Linhas | Chave primária | Origem |
|---|---|---|---|---|---|
| `dim_uf` | `dados/tratados/dim_uf.csv` | uma Unidade da Federação | 27 | `cod_uf` | IBGE Localidades + IBGE/SIDRA 4714 (Censo 2022) |
| `prodes_uf_ano` | `dados/tratados/prodes_uf_ano.csv` | uma UF da Amazônia Legal em um ano | 162 | `uf` + `ano` | INPE/PRODES, agregado de feição para UF × ano |
| `rebanho_bovino_uf_ano` | `dados/tratados/rebanho_bovino_uf_ano.csv` | uma UF em um ano | 486 | `cod_uf` + `ano` | IBGE/SIDRA 3939 (PPM) |
| `base_uf_ano` | `dados/tratados/base_uf_ano.csv` | uma UF da Amazônia Legal em um ano | 162 | `uf` + `ano` | junção das três anteriores (tabela analítica) |

Relacionamentos: `prodes_uf_ano.uf` → `dim_uf.uf`; `rebanho_bovino_uf_ano.cod_uf` → `dim_uf.cod_uf`; `base_uf_ano.cod_uf` → `dim_uf.cod_uf`.

## `dim_uf`: dimensão Unidade da Federação

| Coluna | Tipo | Unidade | Descrição | Exemplo | Fonte |
|---|---|---|---|---|---|
| `cod_uf` | INTEGER | código | Código IBGE da UF (2 dígitos). Chave primária | `15` | IBGE Localidades (`id`) |
| `uf` | TEXT | sigla | Sigla da UF, em maiúsculas e sem espaços. Única | `PA` | IBGE Localidades (`sigla`) |
| `nome_uf` | TEXT | — | Nome da UF | `Pará` | IBGE Localidades (`nome`) |
| `regiao` | TEXT | — | Grande região do IBGE | `Norte` | IBGE Localidades (`regiao.nome`) |
| `amazonia_legal` | INTEGER (0/1) | — | 1 se a UF faz parte da Amazônia Legal (AC, AP, AM, MA, MT, PA, RO, RR, TO) | `1` | derivada no notebook 01 |
| `area_km2` | REAL | km² | Área territorial da UF (estado inteiro) | `1245870.704` | SIDRA 4714, variável 6318 |
| `populacao_2022` | INTEGER | pessoas | População residente no Censo 2022 | `8120131` | SIDRA 4714, variável 93 |

## `prodes_uf_ano`: desmatamento por UF e ano

| Coluna | Tipo | Unidade | Descrição | Exemplo | Fonte |
|---|---|---|---|---|---|
| `uf` | TEXT | sigla | Sigla da UF (coluna `state` do PRODES) | `PA` | PRODES |
| `ano` | INTEGER | ano PRODES | Ano do mapeamento (1º de agosto do ano anterior a 31 de julho) | `2022` | PRODES (`year`) |
| `feicoes` | INTEGER | polígonos | Número de polígonos de desmatamento mapeados | `27092` | contagem de `uuid` |
| `incremento_km2` | REAL | km² | Soma da área dos polígonos mapeados no ano. Não é a taxa oficial do PRODES, que tem correções estatísticas | `4527.56` | soma de `area_km` |

## `rebanho_bovino_uf_ano`: efetivo bovino por UF e ano

| Coluna | Tipo | Unidade | Descrição | Exemplo | Fonte |
|---|---|---|---|---|---|
| `cod_uf` | INTEGER | código | Código IBGE da UF | `15` | SIDRA 3939 (`D1C`) |
| `nome_uf_sidra` | TEXT | — | Nome da UF como escrito pelo SIDRA (usado para conferir a chave) | `Pará` | SIDRA 3939 (`D1N`) |
| `ano` | INTEGER | ano civil | Ano de referência da PPM | `2022` | SIDRA 3939 (`D3C`) |
| `bovinos_cabecas` | INTEGER | cabeças | Efetivo de bovinos em 31 de dezembro | `24791060` | SIDRA 3939 (`V`), variável 105, categoria 2670 |

Valores especiais do SIDRA: `-` vira 0; `..`, `...` e `X` viriam NA. Nenhum apareceu na série 2008–2025.

## `base_uf_ano`: tabela analítica integrada

Resultado de `prodes_uf_ano` ⟕ `dim_uf` (por `uf`) ⟕ `rebanho_bovino_uf_ano` (por `cod_uf` + `ano`). Tem as colunas de `prodes_uf_ano` (`uf`, `ano`, `feicoes`, `incremento_km2`), as de `dim_uf` (`cod_uf`, `nome_uf`, `regiao`, `amazonia_legal`, `area_km2`, `populacao_2022`) e `bovinos_cabecas`. Os tipos e significados são os mesmos das tabelas de origem. Nenhuma coluna tem nulos.

## Métricas derivadas (calculadas em SQL, `sql/consultas.sql`)

| Métrica | Fórmula | Consulta |
|---|---|---|
| `desmatamento_acum_km2` | `SUM(incremento_km2)` no período 2008–2025 | 2, 4 |
| `pct_area_desmatada_2008_2025` | `100 × desmatamento acumulado / area_km2` | 2 |
| `var_rebanho_pct` | `100 × (rebanho 2025 − rebanho 2008) / rebanho 2008` | 2 |
| `desmat_km2_por_1000km2` | `desmatamento acumulado / (area_km2 / 1000)` | 4 |
| `densidade_bovina_2025_cab_km2` | `bovinos 2025 / area_km2` | 4 |
| `participacao_ano_pct` | `100 × incremento da UF / incremento de todas as UFs no ano` | 6 |
| `participacao_pct` (período) | `100 × desmatamento da UF no período / total do período` | 7 |
| `indice_desmatamento`, `indice_rebanho` | `100 × valor do ano / valor de 2008` | 8 |

## Dado bruto da fonte principal (PRODES)

Arquivo `dados/brutos/prodes_incrementos_2008_2025_bruto.csv.gz`: 835.274 linhas, uma por polígono desmatado.

| Coluna | Descrição | Tratamento no notebook 01 |
|---|---|---|
| `fid` | identificador da feição no servidor | inteiro |
| `state` | sigla da UF | `strip` + maiúsculas; precisa ser UF da Amazônia Legal |
| `main_class` | classe principal (`DESMATAMENTO`) | maiúsculas; outras classes vão para a quarentena |
| `class_name` | classe com o ano (`D2022`) | maiúsculas; precisa bater com `year` |
| `def_cloud` | indicador de desmatamento sob nuvem | inteiro |
| `year` | ano PRODES | inteiro entre 2008 e 2025 |
| `area_km` | área do polígono em km² | decimal maior que zero |
| `source`, `satellite`, `sensor` | origem da imagem | `strip` + minúsculas |
| `uuid` | identificador único do polígono | obrigatório; duplicados removidos |
| `image_date` | data da imagem | data `AAAA-MM-DD` |

## Cuidados de interpretação

- No Maranhão, em Mato Grosso e no Tocantins, o PRODES cobre só a parte do estado dentro do bioma Amazônia. Rebanho, área e população são do estado inteiro.
- O ano PRODES (agosto a julho) e o ano da PPM (31 de dezembro) não coincidem exatamente.
- Área e população são do Censo 2022 e ficam fixas para toda a série.
