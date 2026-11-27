"""Executa as consultas de sql/04_analises.sql e imprime os resultados."""
import argparse
import re
import sqlite3
from pathlib import Path

import pandas as pd

RAIZ = Path(__file__).resolve().parents[1]


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--db", default=str(RAIZ / "sus_rj.db"))
    args = p.parse_args()

    texto = (RAIZ / "sql" / "04_analises.sql").read_text(encoding="utf-8")
    blocos = re.split(r"^-- ## ", texto, flags=re.MULTILINE)[1:]

    con = sqlite3.connect(args.db)
    pd.set_option("display.width", 200)
    pd.set_option("display.max_columns", 20)
    for bloco in blocos:
        titulo, _, consulta = bloco.partition("\n")
        print(f"\n=== {titulo.strip()} ===")
        print(pd.read_sql_query(consulta, con).to_string(index=False))
    con.close()


if __name__ == "__main__":
    main()
