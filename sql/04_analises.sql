-- =====================================================================
-- 04_analises.sql  |  Consultas analíticas
-- Cada consulta começa com um marcador "-- ## Título".
-- =====================================================================

-- ## 1. Visão geral das internações
SELECT
    COUNT(*)                         AS total_internacoes,
    ROUND(SUM(val_tot), 2)           AS valor_total_reais,
    ROUND(AVG(val_tot), 2)           AS valor_medio_aih,
    ROUND(AVG(dias_perm), 1)         AS permanencia_media_dias,
    ROUND(100.0 * SUM(morte) / COUNT(*), 2) AS taxa_mortalidade_pct
FROM vw_internacoes;

-- ## 2. Top 10 diagnósticos (CID-10) por número de internações
SELECT
    cid3,
    diagnostico,
    COUNT(*)                 AS internacoes,
    ROUND(AVG(dias_perm), 1) AS permanencia_media,
    ROUND(AVG(val_tot), 2)   AS valor_medio
FROM vw_internacoes
GROUP BY cid3, diagnostico
ORDER BY internacoes DESC
LIMIT 10;

-- ## 3. Internações e mortalidade por município do hospital
SELECT
    municipio_hospital,
    COUNT(*)                                   AS internacoes,
    SUM(morte)                                 AS obitos,
    ROUND(100.0 * SUM(morte) / COUNT(*), 2)    AS taxa_mortalidade_pct,
    ROUND(SUM(val_tot), 2)                     AS valor_total
FROM vw_internacoes
GROUP BY municipio_hospital
ORDER BY internacoes DESC;

-- ## 4. Evolução mensal das internações (com variação sobre o mês anterior)
WITH mensal AS (
    SELECT ano_mes, COUNT(*) AS internacoes
    FROM vw_internacoes
    GROUP BY ano_mes
)
SELECT
    ano_mes,
    internacoes,
    LAG(internacoes) OVER (ORDER BY ano_mes) AS mes_anterior,
    ROUND(100.0 * (internacoes - LAG(internacoes) OVER (ORDER BY ano_mes))
          / LAG(internacoes) OVER (ORDER BY ano_mes), 1) AS variacao_pct
FROM mensal
ORDER BY ano_mes;

-- ## 5. Internações por faixa etária e sexo
SELECT
    faixa_etaria,
    sexo,
    COUNT(*)                 AS internacoes,
    ROUND(AVG(val_tot), 2)   AS valor_medio
FROM vw_internacoes
GROUP BY faixa_etaria, sexo
ORDER BY faixa_etaria, sexo;

-- ## 6. Ranking: diagnóstico mais frequente em cada município (window function)
WITH contagem AS (
    SELECT municipio_hospital, diagnostico, COUNT(*) AS internacoes
    FROM vw_internacoes
    GROUP BY municipio_hospital, diagnostico
),
ranking AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY municipio_hospital
                              ORDER BY internacoes DESC) AS posicao
    FROM contagem
)
SELECT municipio_hospital, diagnostico, internacoes
FROM ranking
WHERE posicao = 1
ORDER BY internacoes DESC;

-- ## 7. Pacientes que se deslocam: residem em um município e se internam em outro
SELECT
    municipio_residencia,
    municipio_hospital,
    COUNT(*) AS internacoes
FROM vw_internacoes
WHERE munic_res <> munic_mov
GROUP BY municipio_residencia, municipio_hospital
ORDER BY internacoes DESC
LIMIT 10;

-- ## 8. Diagnósticos de maior custo total e participação no gasto (%)
SELECT
    diagnostico,
    ROUND(SUM(val_tot), 2) AS custo_total,
    ROUND(100.0 * SUM(val_tot) / SUM(SUM(val_tot)) OVER (), 2) AS participacao_pct
FROM vw_internacoes
GROUP BY diagnostico
ORDER BY custo_total DESC
LIMIT 10;

-- ## 9. Corte de longa permanência (início do último decil de dias de internação)
WITH ordenado AS (
    SELECT dias_perm,
           NTILE(10) OVER (ORDER BY dias_perm) AS decil
    FROM fato_internacao
)
SELECT MIN(dias_perm) AS corte_dias_longa_permanencia
FROM ordenado
WHERE decil = 10;
