-- =====================================================================
-- 03_views.sql  |  View analítica com joins e campos derivados
-- =====================================================================

DROP VIEW IF EXISTS vw_internacoes;

CREATE VIEW vw_internacoes AS
SELECT
    f.id,
    f.n_aih,
    f.ano_cmpt,
    f.mes_cmpt,
    printf('%04d-%02d', f.ano_cmpt, f.mes_cmpt)       AS ano_mes,
    f.cnes,
    f.munic_mov,
    COALESCE(mh.nome, f.munic_mov)                    AS municipio_hospital,
    f.munic_res,
    COALESCE(mr.nome, f.munic_res)                    AS municipio_residencia,
    CASE f.sexo WHEN '1' THEN 'Masculino'
                WHEN '3' THEN 'Feminino'
                ELSE 'Ignorado' END                   AS sexo,
    -- idade normalizada em anos
    CASE f.cod_idade WHEN 4 THEN f.idade
                     WHEN 5 THEN f.idade + 100
                     ELSE 0 END                       AS idade_anos,
    CASE
        WHEN f.cod_idade IN (1, 2, 3)  THEN '0-4'
        WHEN f.cod_idade = 5           THEN '80+'
        WHEN f.idade < 5               THEN '0-4'
        WHEN f.idade < 15              THEN '5-14'
        WHEN f.idade < 30              THEN '15-29'
        WHEN f.idade < 60              THEN '30-59'
        WHEN f.idade < 80              THEN '60-79'
        ELSE '80+'
    END                                               AS faixa_etaria,
    f.dt_inter,
    f.dt_saida,
    f.diag_princ,
    f.cid3,
    COALESCE(c.descricao, 'Outros / não mapeado')     AS diagnostico,
    f.proc_rea,
    f.dias_perm,
    f.morte,
    f.val_tot
FROM fato_internacao f
LEFT JOIN dim_municipio mh ON mh.cod_municipio = f.munic_mov
LEFT JOIN dim_municipio mr ON mr.cod_municipio = f.munic_res
LEFT JOIN dim_cid10     c  ON c.cod_cid3       = f.cid3;
