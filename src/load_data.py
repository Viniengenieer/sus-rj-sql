"""Carga dos dados do SIH/SUS (DATASUS) para um banco SQLite, filtrando o RJ.

Uso:
    python src/load_data.py data/sample/sih_rj_amostra.csv
    python src/load_data.py data/raw/RDRJ2301.csv data/raw/RDRJ2302.csv --por residencia

Entrada: CSV(s) do SIH-RD (Dados Reduzidos de AIH), já convertidos de .dbc.
"""
import argparse
import sqlite3
from pathlib import Path

import pandas as pd

RAIZ = Path(__file__).resolve().parents[1]
SQL_DIR = RAIZ / "sql"
COD_UF_RJ = "33"  # os 2 primeiros dígitos do código IBGE do município = estado

COLUNAS = ["N_AIH", "ANO_CMPT", "MES_CMPT", "CNES", "MUNIC_MOV", "MUNIC_RES",
           "SEXO", "IDADE", "COD_IDADE", "DT_INTER", "DT_SAIDA", "DIAG_PRINC",
           "PROC_REA", "DIAS_PERM", "MORTE", "VAL_TOT"]


def executar_sql(con: sqlite3.Connection, arquivo: str) -> None:
    con.executescript((SQL_DIR / arquivo).read_text(encoding="utf-8"))


def transformar(df: pd.DataFrame, filtro: str) -> pd.DataFrame:
    """Filtra o RJ e padroniza tipos e nomes de colunas."""
    df = df.rename(columns=str.upper)
    ausentes = [c for c in COLUNAS if c not in df.columns]
    if ausentes:
        raise ValueError(f"Colunas ausentes no CSV: {ausentes}")
    df = df[COLUNAS].copy()

    coluna_filtro = "MUNIC_MOV" if filtro == "hospital" else "MUNIC_RES"
    df = df[df[coluna_filtro].str.startswith(COD_UF_RJ, na=False)]

    for c in ["ANO_CMPT", "MES_CMPT", "IDADE", "COD_IDADE", "DIAS_PERM", "MORTE"]:
        df[c] = pd.to_numeric(df[c], errors="coerce").fillna(0).astype(int)
    df["VAL_TOT"] = pd.to_numeric(df["VAL_TOT"], errors="coerce")

    for c in ["DT_INTER", "DT_SAIDA"]:
        df[c] = pd.to_datetime(df[c], format="%Y%m%d", errors="coerce").dt.strftime("%Y-%m-%d")

    df["DIAG_PRINC"] = df["DIAG_PRINC"].str.strip().str.upper()
    df["CID3"] = df["DIAG_PRINC"].str[:3]

    ordem = ["N_AIH", "ANO_CMPT", "MES_CMPT", "CNES", "MUNIC_MOV", "MUNIC_RES",
             "SEXO", "IDADE", "COD_IDADE", "DT_INTER", "DT_SAIDA", "DIAG_PRINC",
             "CID3", "PROC_REA", "DIAS_PERM", "MORTE", "VAL_TOT"]
    return df[ordem].astype(object).where(df[ordem].notna(), None)


def main() -> None:
    p = argparse.ArgumentParser(description="Carrega o SIH/SUS (RJ) em SQLite.")
    p.add_argument("csv", nargs="+", help="um ou mais arquivos CSV do SIH-RD")
    p.add_argument("--db", default=str(RAIZ / "sus_rj.db"), help="caminho do banco SQLite")
    p.add_argument("--por", choices=["hospital", "residencia"], default="hospital",
                   help="filtrar o RJ pelo município do hospital (padrão) ou do paciente")
    p.add_argument("--chunk", type=int, default=100_000, help="linhas por bloco de leitura")
    args = p.parse_args()

    con = sqlite3.connect(args.db)
    executar_sql(con, "01_schema.sql")
    executar_sql(con, "02_seed_dimensoes.sql")

    sql_insert = """
        INSERT INTO fato_internacao
        (n_aih, ano_cmpt, mes_cmpt, cnes, munic_mov, munic_res, sexo, idade,
         cod_idade, dt_inter, dt_saida, diag_princ, cid3, proc_rea, dias_perm,
         morte, val_tot)
        VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)"""

    total = 0
    for arquivo in args.csv:
        for bloco in pd.read_csv(arquivo, dtype=str, chunksize=args.chunk,
                                 sep=None, engine="python", encoding="utf-8"):
            limpo = transformar(bloco, args.por)
            con.executemany(sql_insert, limpo.values.tolist())
            total += len(limpo)
        print(f"{arquivo}: carregado (acumulado: {total} linhas do RJ)")

    executar_sql(con, "03_views.sql")
    con.commit()
    con.close()
    print(f"Concluído. {total} internações em {args.db}")


if __name__ == "__main__":
    main()
