"""Gera um CSV SINTÉTICO no formato do SIH/SUS (RD) para testar o projeto.

ATENÇÃO: os dados gerados são FICTÍCIOS. Servem apenas para rodar o pipeline
sem precisar baixar os arquivos reais do DATASUS.
"""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(42)

MUNICIPIOS = ["330455", "330330", "330190", "330170", "330350", "330490",
              "330100", "330390", "330630", "330045", "330240", "330070"]
PESOS_MUN = [35, 8, 4, 9, 8, 10, 5, 4, 5, 4, 4, 4]
CIDS = ["J18", "I10", "O80", "A09", "E11", "I21", "J44", "N39", "I50",
        "A41", "O60", "S72", "I63", "K35", "Z99"]
SAIDA = Path(__file__).resolve().parents[1] / "data" / "sample" / "sih_rj_amostra.csv"

colunas = ["N_AIH", "UF_ZI", "ANO_CMPT", "MES_CMPT", "CNES", "MUNIC_RES",
           "MUNIC_MOV", "SEXO", "IDADE", "COD_IDADE", "DT_INTER", "DT_SAIDA",
           "DIAG_PRINC", "PROC_REA", "DIAS_PERM", "MORTE", "VAL_TOT"]

linhas = []
for i in range(3000):
    mov = random.choices(MUNICIPIOS, PESOS_MUN)[0]
    res = mov if random.random() < 0.8 else random.choices(MUNICIPIOS, PESOS_MUN)[0]
    cid = random.choice(CIDS)
    sexo = "3" if cid in ("O80", "O60") else random.choice(["1", "3"])
    idade = random.randint(18, 40) if cid in ("O80", "O60") else int(random.triangular(0, 95, 55))
    cod_idade = 4
    if idade < 1 and random.random() < 0.5:
        cod_idade, idade = 3, random.randint(1, 11)
    dias = max(1, int(random.expovariate(1 / 5)))
    inter = date(2023, 1, 1) + timedelta(days=random.randint(0, 364))
    saida = inter + timedelta(days=dias)
    morte = 1 if random.random() < (0.18 if cid in ("A41", "I21", "I63") else 0.03) else 0
    valor = round(random.uniform(300, 1800) + dias * random.uniform(80, 250), 2)
    linhas.append([
        f"33{random.randint(10**10, 10**11 - 1)}", mov, inter.year, inter.month,
        f"{random.randint(2000000, 2999999)}", res, mov, sexo, idade, cod_idade,
        inter.strftime("%Y%m%d"), saida.strftime("%Y%m%d"),
        cid + str(random.randint(0, 9)), f"0{random.randint(301000000, 411999999)}",
        dias, morte, valor,
    ])

with open(SAIDA, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(colunas)
    w.writerows(linhas)
print(f"Amostra sintética gerada: {SAIDA} ({len(linhas)} linhas)")
