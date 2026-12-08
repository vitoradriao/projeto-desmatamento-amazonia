-- =============================================================================
-- Consultas SQL — Projeto Desmatamento na Amazônia Legal (CP2 e entrega final)
-- Banco: dados/projeto.db (SQLite)
-- Tabelas: dim_uf, prodes_uf_ano, rebanho_bovino_uf_ano, base_uf_ano
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Consulta 1: Qualidade de dados (nulos, duplicidades e chaves sem par)
-- O que responde: verifica se há valores nulos nas colunas-chave, duplicidades
-- de chave primária ou registros do rebanho bovino na Amazônia Legal sem
-- correspondência no PRODES (e quantifica os estados fora da Amazônia Legal
-- que ficam propositalmente sem par no PRODES).
-- -----------------------------------------------------------------------------
SELECT
    'dim_uf' AS tabela,
    COUNT(*) AS total_linhas,
    SUM(CASE WHEN cod_uf IS NULL OR uf IS NULL OR area_km2 IS NULL THEN 1 ELSE 0 END) AS nulos_chave,
    COUNT(*) - COUNT(DISTINCT cod_uf) AS chaves_duplicadas,
    0 AS registros_sem_par_prodes
FROM dim_uf

UNION ALL

SELECT
    'prodes_uf_ano' AS tabela,
    COUNT(*) AS total_linhas,
    SUM(CASE WHEN uf IS NULL OR ano IS NULL OR incremento_km2 IS NULL THEN 1 ELSE 0 END) AS nulos_chave,
    COUNT(*) - COUNT(DISTINCT uf || '-' || ano) AS chaves_duplicadas,
    0 AS registros_sem_par_prodes
FROM prodes_uf_ano

UNION ALL

SELECT
    'rebanho_bovino_uf_ano' AS tabela,
    COUNT(*) AS total_linhas,
    SUM(CASE WHEN r.cod_uf IS NULL OR r.ano IS NULL OR r.bovinos_cabecas IS NULL THEN 1 ELSE 0 END) AS nulos_chave,
    COUNT(*) - COUNT(DISTINCT r.cod_uf || '-' || r.ano) AS chaves_duplicadas,
    SUM(CASE WHEN p.uf IS NULL THEN 1 ELSE 0 END) AS registros_sem_par_prodes
FROM rebanho_bovino_uf_ano r
JOIN dim_uf d ON d.cod_uf = r.cod_uf
LEFT JOIN prodes_uf_ano p ON p.uf = d.uf AND p.ano = r.ano;


-- -----------------------------------------------------------------------------
-- Consulta 2: JOIN entre 3 tabelas — Desmatamento acumulado e avanço do rebanho
-- por estado da Amazônia Legal (2008 a 2025)
-- O que responde: consolida as 3 tabelas normalizadas (prodes_uf_ano, dim_uf e
-- rebanho_bovino_uf_ano) para comparar o desmatamento acumulado (km2), o % da
-- área estadual desmatada no período e a variação do rebanho bovino (2008 vs 2025).
-- -----------------------------------------------------------------------------
SELECT
    d.uf,
    d.nome_uf,
    d.regiao,
    ROUND(d.area_km2, 1) AS area_uf_km2,
    ROUND(SUM(p.incremento_km2), 2) AS desmatamento_acum_km2,
    ROUND(100.0 * SUM(p.incremento_km2) / d.area_km2, 2) AS pct_area_desmatada_2008_2025,
    MAX(CASE WHEN p.ano = 2008 THEN r.bovinos_cabecas END) AS rebanho_2008,
    MAX(CASE WHEN p.ano = 2025 THEN r.bovinos_cabecas END) AS rebanho_2025,
    ROUND(
        100.0 * (
            MAX(CASE WHEN p.ano = 2025 THEN r.bovinos_cabecas END)
            - MAX(CASE WHEN p.ano = 2008 THEN r.bovinos_cabecas END)
        ) / MAX(CASE WHEN p.ano = 2008 THEN r.bovinos_cabecas END),
        2
    ) AS var_rebanho_pct
FROM prodes_uf_ano p
INNER JOIN dim_uf d
    ON d.uf = p.uf
INNER JOIN rebanho_bovino_uf_ano r
    ON r.cod_uf = d.cod_uf AND r.ano = p.ano
WHERE d.amazonia_legal = 1
GROUP BY d.uf, d.nome_uf, d.regiao, d.area_km2
ORDER BY desmatamento_acum_km2 DESC;


-- -----------------------------------------------------------------------------
-- Consulta 3: Evolução anual do desmatamento e do rebanho na Amazônia Legal
-- O que responde: mostra ano a ano (2008–2025) o total de incremento de
-- desmatamento (km2), a quantidade de feições mapeadas e o efetivo bovino total
-- nos 9 estados da Amazônia Legal, permitindo observar tendências conjuntas.
-- -----------------------------------------------------------------------------
SELECT
    p.ano,
    SUM(p.feicoes) AS total_feicoes,
    ROUND(SUM(p.incremento_km2), 2) AS desmatamento_km2,
    SUM(r.bovinos_cabecas) AS rebanho_total_cabecas,
    ROUND(SUM(r.bovinos_cabecas) / 1000000.0, 2) AS rebanho_milhoes
FROM prodes_uf_ano p
INNER JOIN dim_uf d
    ON d.uf = p.uf
INNER JOIN rebanho_bovino_uf_ano r
    ON r.cod_uf = d.cod_uf AND r.ano = p.ano
GROUP BY p.ano
ORDER BY p.ano;


-- -----------------------------------------------------------------------------
-- Consulta 4: Concentração relativa ao território e densidade bovina (2025)
-- O que responde: ranqueia os estados pela perda florestal acumulada relativa
-- ao tamanho do território (km2 desmatados por 1.000 km2 de área estadual) e
-- relaciona com a densidade bovina (cabeças/km2) no último ano da série (2025).
-- -----------------------------------------------------------------------------
SELECT
    d.uf,
    d.nome_uf,
    ROUND(SUM(p.incremento_km2) / (d.area_km2 / 1000.0), 2) AS desmat_km2_por_1000km2,
    ROUND(
        MAX(CASE WHEN r.ano = 2025 THEN r.bovinos_cabecas END) * 1.0 / d.area_km2,
        2
    ) AS densidade_bovina_2025_cab_km2,
    ROUND(SUM(p.incremento_km2), 2) AS desmatamento_acum_km2
FROM prodes_uf_ano p
INNER JOIN dim_uf d
    ON d.uf = p.uf
INNER JOIN rebanho_bovino_uf_ano r
    ON r.cod_uf = d.cod_uf AND r.ano = p.ano
GROUP BY d.uf, d.nome_uf, d.area_km2
ORDER BY desmat_km2_por_1000km2 DESC;


-- -----------------------------------------------------------------------------
-- Consulta 5: Ano de pico do desmatamento por estado e respectivo rebanho
-- O que responde: identifica em qual ano cada estado da Amazônia Legal teve o
-- maior incremento de desmatamento no período 2008–2025 e qual era o tamanho
-- do rebanho bovino naquele mesmo ano.
-- -----------------------------------------------------------------------------
WITH ranking_uf AS (
    SELECT
        d.uf,
        d.nome_uf,
        p.ano,
        ROUND(p.incremento_km2, 2) AS incremento_km2,
        r.bovinos_cabecas,
        ROW_NUMBER() OVER (PARTITION BY d.uf ORDER BY p.incremento_km2 DESC) AS pos
    FROM prodes_uf_ano p
    INNER JOIN dim_uf d
        ON d.uf = p.uf
    INNER JOIN rebanho_bovino_uf_ano r
        ON r.cod_uf = d.cod_uf AND r.ano = p.ano
)
SELECT
    uf,
    nome_uf,
    ano AS ano_pico,
    incremento_km2 AS pico_desmatamento_km2,
    bovinos_cabecas AS rebanho_no_ano_pico
FROM ranking_uf
WHERE pos = 1
ORDER BY pico_desmatamento_km2 DESC;


-- =============================================================================
-- Consultas usadas no notebook 03 (EDA e visualização)
-- O notebook 03 lê este arquivo e executa cada consulta pelo número.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Consulta 6: Incremento por UF e ano, com a participação de cada UF no ano
-- O que responde: quanto cada estado desmatou em cada ano e que fatia do total
-- da Amazônia Legal isso representa (função de janela SUM() OVER PARTITION BY).
-- Alimenta o mapa de calor e o exercício de antes e depois.
-- -----------------------------------------------------------------------------
SELECT
    uf,
    ano,
    ROUND(incremento_km2, 2) AS incremento_km2,
    bovinos_cabecas,
    ROUND(100.0 * incremento_km2 / SUM(incremento_km2) OVER (PARTITION BY ano), 2) AS participacao_ano_pct
FROM base_uf_ano
ORDER BY uf, ano;


-- -----------------------------------------------------------------------------
-- Consulta 7: Participação de cada UF no desmatamento por período
-- O que responde: a fronteira do desmatamento mudou de lugar? Compara a fatia de
-- cada estado em quatro períodos: queda (2008–2012), estabilidade (2013–2018),
-- alta (2019–2022) e nova queda (2023–2025).
-- -----------------------------------------------------------------------------
WITH por_periodo AS (
    SELECT
        CASE
            WHEN ano <= 2012 THEN '2008-2012'
            WHEN ano <= 2018 THEN '2013-2018'
            WHEN ano <= 2022 THEN '2019-2022'
            ELSE '2023-2025'
        END AS periodo,
        uf,
        SUM(incremento_km2) AS desmatamento_km2
    FROM base_uf_ano
    GROUP BY periodo, uf
)
SELECT
    periodo,
    uf,
    ROUND(desmatamento_km2, 2) AS desmatamento_km2,
    ROUND(100.0 * desmatamento_km2 / SUM(desmatamento_km2) OVER (PARTITION BY periodo), 2) AS participacao_pct
FROM por_periodo
ORDER BY periodo, participacao_pct DESC;


-- -----------------------------------------------------------------------------
-- Consulta 8: Desmatamento e rebanho em índice (2008 = 100)
-- O que responde: no tempo, o rebanho sobe e desce junto com o desmatamento?
-- As duas séries têm unidades diferentes (km2 e cabeças), então são levadas a
-- uma base comum (2008 = 100) com FIRST_VALUE() em vez de um gráfico com dois eixos.
-- -----------------------------------------------------------------------------
WITH anual AS (
    SELECT
        ano,
        SUM(incremento_km2) AS desmatamento_km2,
        SUM(bovinos_cabecas) AS rebanho_cabecas
    FROM base_uf_ano
    GROUP BY ano
)
SELECT
    ano,
    ROUND(desmatamento_km2, 2) AS desmatamento_km2,
    rebanho_cabecas,
    ROUND(100.0 * desmatamento_km2 / FIRST_VALUE(desmatamento_km2) OVER (ORDER BY ano), 1) AS indice_desmatamento,
    ROUND(100.0 * rebanho_cabecas / FIRST_VALUE(rebanho_cabecas) OVER (ORDER BY ano), 1) AS indice_rebanho
FROM anual
ORDER BY ano;
