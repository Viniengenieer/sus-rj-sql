# 🏥 Internações do SUS no Rio de Janeiro — Projeto SQL

Projeto de análise de dados em **SQL** usando o **SIH/SUS** (Sistema de Informações Hospitalares do Sistema Único de Saúde, publicado pelo DATASUS), com recorte no **estado do Rio de Janeiro**.

O projeto mostra um fluxo completo: **extração → carga (ETL) → modelagem → análise em SQL**.

## O que o projeto demonstra

- Modelagem dimensional simples (tabela fato + dimensões)
- ETL em Python/pandas com filtro por UF, tratamento de tipos e datas
- SQL analítico: `JOIN`, `CTE`, *window functions* (`LAG`, `ROW_NUMBER`, `NTILE`, `SUM() OVER`), agregações e views
- Perguntas de negócio sobre saúde pública (diagnósticos mais frequentes, mortalidade, custo, deslocamento de pacientes)

## Estrutura

```
sus-rj-sql/
├── data/
│   ├── raw/                  # dados reais do DATASUS (não versionados)
│   └── sample/               # amostra SINTÉTICA para testar o projeto
├── sql/
│   ├── 01_schema.sql         # criação das tabelas e índices
│   ├── 02_seed_dimensoes.sql # municípios e CID-10 (dimensões)
│   ├── 03_views.sql          # view analítica vw_internacoes
│   └── 04_analises.sql       # consultas analíticas
├── src/
│   ├── gerar_amostra.py      # gera a amostra sintética
│   ├── load_data.py          # carga: CSV -> SQLite (filtra o RJ)
│   └── run_queries.py        # executa e imprime as consultas
├── requirements.txt
└── README.md
```

## Como executar

```bash
pip install -r requirements.txt

# 1) Carregar os dados no SQLite (aqui, a amostra sintética)
python src/load_data.py data/sample/sih_rj_amostra.csv

# 2) Rodar as análises
python src/run_queries.py
```

Também dá para abrir o banco `sus_rj.db` em qualquer cliente SQLite (DBeaver, DB Browser for SQLite) e rodar `sql/04_analises.sql` direto.

## ⚠️ Sobre os dados

O arquivo em `data/sample/` é **sintético (fictício)**, gerado por `src/gerar_amostra.py` apenas para o projeto rodar sem download. **Os números dos resultados da amostra não representam a realidade.**

### Usando os dados reais do SUS

1. Baixe os arquivos **SIH-RD** (AIH Reduzida) do Rio de Janeiro no DATASUS. Eles têm o formato `RDRJAAMM.dbc` (ex.: `RDRJ2301.dbc` = RJ, jan/2023). Estão no FTP do DATASUS, pasta `dissemin/publicos/SIHSUS`.
2. Converta de `.dbc` para `.csv` (por exemplo, com o **TabWin** ou a biblioteca Python **PySUS**) e salve em `data/raw/`.
3. Carregue:

```bash
python src/load_data.py data/raw/RDRJ2301.csv data/raw/RDRJ2302.csv
```

Por padrão o filtro do RJ usa o **município do hospital** (`MUNIC_MOV` começando com `33`). Para filtrar pelo **município de residência do paciente**, use `--por residencia`.

> Os dados do SIH são anonimizados (não há nome ou CPF). Mesmo assim, não versionamos os arquivos brutos por causa do tamanho.

## Modelo de dados

| Tabela | Descrição |
|---|---|
| `fato_internacao` | Uma linha por AIH: município, CNES, sexo, idade, datas, CID-10, dias de permanência, óbito e valor |
| `dim_municipio` | Código IBGE (6 dígitos) e nome — contém os principais municípios; **complete com a tabela do IBGE** para cobertura total |
| `dim_cid10` | CID-10 (3 caracteres) e descrição — contém só os diagnósticos da amostra; amplie para os dados reais |
| `vw_internacoes` | View com joins, faixa etária e idade em anos |

## Análises incluídas

1. Visão geral (total, valor, permanência média, mortalidade)
2. Top 10 diagnósticos
3. Internações e mortalidade por município
4. Evolução mensal com variação percentual (`LAG`)
5. Faixa etária × sexo
6. Diagnóstico mais frequente por município (`ROW_NUMBER`)
7. Deslocamento de pacientes entre municípios
8. Participação de cada diagnóstico no custo total (`SUM() OVER`)
9. Corte de longa permanência (`NTILE`)

## Próximos passos

- Completar as dimensões (municípios do IBGE, CID-10 completo, tabela de procedimentos SIGTAP)
- Migrar para PostgreSQL
- Criar um dashboard (Metabase, Power BI ou Streamlit)
- Cruzar com dados de população (IBGE) para calcular taxas por 100 mil habitantes

## Fonte

DATASUS — Ministério da Saúde: https://datasus.saude.gov.br
