-- =====================================================================
-- 01_schema.sql  |  Modelo de dados (SQLite)
-- Fonte: SIH/SUS (Sistema de Informações Hospitalares) - DATASUS
-- Recorte: internações em estabelecimentos do estado do Rio de Janeiro
-- =====================================================================

DROP VIEW  IF EXISTS vw_internacoes;
DROP TABLE IF EXISTS fato_internacao;
DROP TABLE IF EXISTS dim_cid10;
DROP TABLE IF EXISTS dim_municipio;

-- Dimensão: municípios (código IBGE de 6 dígitos, como no SIH)
CREATE TABLE dim_municipio (
    cod_municipio  TEXT PRIMARY KEY,
    nome           TEXT NOT NULL
);

-- Dimensão: diagnósticos (CID-10 com 3 caracteres)
CREATE TABLE dim_cid10 (
    cod_cid3   TEXT PRIMARY KEY,
    descricao  TEXT NOT NULL
);

-- Fato: uma linha por AIH (Autorização de Internação Hospitalar)
CREATE TABLE fato_internacao (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    n_aih        TEXT,
    ano_cmpt     INTEGER NOT NULL,           -- ano de competência
    mes_cmpt     INTEGER NOT NULL,           -- mês de competência
    cnes         TEXT,                       -- estabelecimento de saúde
    munic_mov    TEXT NOT NULL,              -- município do hospital
    munic_res    TEXT,                       -- município de residência do paciente
    sexo         TEXT,                       -- 1 = masculino, 3 = feminino
    idade        INTEGER,
    cod_idade    INTEGER,                    -- 2 dias, 3 meses, 4 anos, 5 = 100+ anos
    dt_inter     TEXT,                       -- data da internação (AAAA-MM-DD)
    dt_saida     TEXT,                       -- data da saída (AAAA-MM-DD)
    diag_princ   TEXT,                       -- CID-10 do diagnóstico principal
    cid3         TEXT,                       -- 3 primeiros caracteres do CID-10
    proc_rea     TEXT,                       -- procedimento realizado
    dias_perm    INTEGER,                    -- dias de permanência
    morte        INTEGER,                    -- 1 = óbito hospitalar
    val_tot      REAL                        -- valor total da AIH (R$)
);

CREATE INDEX idx_fato_munic_mov ON fato_internacao (munic_mov);
CREATE INDEX idx_fato_cid3      ON fato_internacao (cid3);
CREATE INDEX idx_fato_periodo   ON fato_internacao (ano_cmpt, mes_cmpt);
