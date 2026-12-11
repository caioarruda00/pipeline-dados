# Qualidade do ar em Anápolis — Grupo 6

Projeto Final da 3ª VA de Data Science (Engenharia de Software, UniEVANGÉLICA): pipeline de dados que vai da limpeza à história.

## Tema e pergunta-guia

**Tema:** qualidade do ar em Anápolis (GO), na continuação do trabalho de limpeza em que validamos a série horária de PM10, PM2.5 e NO₂ da API Open-Meteo.

**Pergunta-guia:** queimadas e tempo seco explicam os piores dias de ar em Anápolis?

**Período analisado:** 01/06/2026 a 30/11/2026. Esse período cobre a estação seca, o pico de queimadas no Cerrado e o início das chuvas.

## Integrantes

| Nome | Matrícula |
|---|---|
| André Filho Nunes dos Santos | 2310176 |
| Caio Henrique Duarte de Arruda | 2310187 |
| Camilla R. Andrade Sousa | 2310795 |
| Gabriel Mendes Dujardin | 2310006 |
| Guilherme Miguel Pereira Oliveira | 2310078 |
| Wendell Novais Campos | 2311441 |

## Fontes de dados

| # | Fonte | Publicador | Link | Formato | Data da coleta | Papel |
|---|---|---|---|---|---|---|
| 1 | Air Quality API: PM10, PM2.5 e NO₂ por hora (modelo CAMS) | Open-Meteo (dados do Copernicus/ECMWF) | https://open-meteo.com/en/docs/air-quality-api | JSON via API | 10/12/2026 | **Principal**, a mesma do trabalho de limpeza |
| 2 | Historical Weather API: chuva, umidade, temperatura e vento por dia (reanálise ERA5) | Open-Meteo (dados do ECMWF) | https://open-meteo.com/en/docs/historical-weather-api | JSON via API | 10/12/2026 | Nova |
| 3 | Focos de queimadas, arquivos mensais do Brasil | INPE, Programa Queimadas | https://dataserver-coids.inpe.br/queimadas/queimadas/focos/csv/mensal/Brasil/ | CSV | 10/12/2026 | Nova, **de outro publicador** |

**Sobre o INPE:** os arquivos mensais completos passam de 100 MB na seca e não cabem no GitHub. Em `dados/brutos/` ficam só as linhas originais, sem alteração, dos focos em Goiás e no entorno de Anápolis. Os arquivos completos podem ser baixados pelo link acima (`focos_mensal_br_202606.csv` a `focos_mensal_br_202611.csv`).

As URLs exatas de cada requisição e a data e hora de cada download estão em [`dados/brutos/registro_coleta.csv`](dados/brutos/registro_coleta.csv).

**Chave de junção:** a data (um registro por dia) no fuso `America/Sao_Paulo`. A qualidade do ar é agregada de hora para dia, e os focos do INPE são convertidos de UTC para o horário local antes de virar data.

## Estrutura

```
projeto-grupo06/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # respostas das APIs (JSON) e recortes dos CSVs do INPE
│   ├── tratados/      # base_diaria_anapolis.csv (saída do notebook 01)
│   └── projeto.db     # (CP2)
├── notebooks/
│   ├── 01_extracao_integracao.ipynb
│   ├── 02_etl_sql.ipynb            # (CP2)
│   └── 03_eda_visualizacao.ipynb   # (CP3)
├── sql/
│   └── consultas.sql               # 8 consultas SQL validadas (CP2)
├── figuras/                        # 7 gráficos (5 tipos), antes/depois e painel final
└── docs/
    ├── dicionario_dados.md         # dicionário de dados do CSV e do SQLite
    ├── diagrama_pipeline.md        # diagrama Mermaid do fluxo do pipeline
    ├── diagrama_pipeline.png       # versão em imagem do diagrama do pipeline
    ├── resumo_executivo.pdf        # resumo executivo de 1 página (Big Idea, gráficos, recomendações e limitações)
    └── pitch_slides.pdf            # slides de apresentação do projeto
```

## Como rodar

```bash
python -m venv .venv
source .venv/bin/activate          # no Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter notebook notebooks/01_extracao_integracao.ipynb
```

Depois, rode **Kernel → Restart & Run All**. Repita para `02_etl_sql.ipynb` e `03_eda_visualizacao.ipynb`, nessa ordem. O notebook lê os arquivos de `dados/brutos/` e só acessa a internet se algum deles estiver faltando.

## Andamento

- [x] **CP1:** fontes escolhidas (as sugeridas no enunciado para o Grupo 6), extração, limpeza, harmonização da chave e merges validados (`indicator=True`, `validate=`)
- [x] **CP2:** banco SQLite (`dados/projeto.db`) com tabelas relacionais e 8 consultas SQL validadas (`notebooks/02_etl_sql.ipynb` e `sql/consultas.sql`)
- [x] **CP3:** perguntas e hipóteses, análises univariada, bivariada e temporal, conclusão das hipóteses H1–H5 com números e limitações (`notebooks/03_eda_visualizacao.ipynb`)
- [x] **Entrega final:** 7 gráficos (5 tipos), exercício de antes e depois, painel final (`figuras/painel_final.png`), dicionário de dados, diagrama do pipeline, resumo executivo (`docs/resumo_executivo.pdf`) e slides (`docs/pitch_slides.pdf`) *(entrega apenas de código e documentação, sem vídeo)*
