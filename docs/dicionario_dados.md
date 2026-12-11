# Dicionário de Dados — Qualidade do Ar em Anápolis (Grupo 6)

Este documento descreve a estrutura, os tipos, as unidades, as fontes e as regras de transformação da base integrada ([`dados/tratados/base_diaria_anapolis.csv`](../dados/tratados/base_diaria_anapolis.csv)) e do banco relacional SQLite ([`dados/projeto.db`](../dados/projeto.db)).

## Visão Geral da Base

- **Granularidade:** diária (`1` linha por dia, fuso `America/Sao_Paulo`).
- **Período:** `2026-06-01` a `2026-11-30` (`183` dias).
- **Ponto de referência:** Anápolis (GO), coordenadas `lat = -16,3281`, `lon = -48,9534`.
- **Chave primária / chave de junção:** `data` no formato ISO `YYYY-MM-DD`.

## Modelo Relacional (`dados/projeto.db`)

| Tabela | Origem | Linhas | Chave Primária | Chave Estrangeira | Observação |
|---|---|---:|---|---|---|
| `qualidade_ar` | Open-Meteo Air Quality API | 183 | `data` | — | Agregação diária da série horária CAMS |
| `clima` | Open-Meteo Historical Weather API | 183 | `data` | `data → qualidade_ar(data)` | Reanálise diária ERA5 |
| `focos_queimadas` | INPE · Programa Queimadas | 182 | `data` | `data → qualidade_ar(data)` | Mantém apenas dias com ≥ 1 foco detectado |
| `base_diaria_anapolis` | Consolidação (`01_extracao_integracao.ipynb`) | 183 | `data` | — | Tabela analítica única usada na EDA |

---

## Descrição das Colunas

### 1. Chave Temporal e Qualidade do Ar (`qualidade_ar`)

| Coluna | Tipo (CSV / SQLite) | Unidade | Nulos | Fonte | Descrição e Regra de Transformação |
|---|---|---:|---|---|---|
| `data` | `date` / `TEXT` | `YYYY-MM-DD` | Não | Open-Meteo / INPE | Data no horário local (`America/Sao_Paulo`). Chave única de junção entre todas as fontes. |
| `pm10_media` | `float` / `REAL` | `µg/m³` | Não | Open-Meteo Air Quality (CAMS) | Média diária das concentrações horárias de material particulado $\le 10\,\mu\text{m}$ (`pm10`), arredondada a 2 casas. |
| `pm10_max_hora` | `float` / `REAL` | `µg/m³` | Não | Open-Meteo Air Quality (CAMS) | Valor máximo horário de PM10 registrado no dia. |
| `pm25_media` | `float` / `REAL` | `µg/m³` | Não | Open-Meteo Air Quality (CAMS) | Média diária de material particulado fino $\le 2,5\,\mu\text{m}$ (`pm2_5`). Referência OMS (2021) 24h: `15 µg/m³`. |
| `pm25_max_hora` | `float` / `REAL` | `µg/m³` | Não | Open-Meteo Air Quality (CAMS) | Valor máximo horário de PM2.5 registrado no dia. |
| `no2_media` | `float` / `REAL` | `µg/m³` | Não | Open-Meteo Air Quality (CAMS) | Média diária das concentrações horárias de dióxido de nitrogênio (`nitrogen_dioxide`). |
| `no2_max_hora` | `float` / `REAL` | `µg/m³` | Não | Open-Meteo Air Quality (CAMS) | Valor máximo horário de NO₂ registrado no dia. |
| `horas_validas` | `int` / `INTEGER` | horas (`0–24`) | Não | Derivada (Open-Meteo) | Quantidade de horas válidas no dia após limpeza (remoção de duplicadas e valores negativos + interpolação temporal até 3h). Todos os 183 dias possuem `24` horas válidas. |
| `horas_imputadas` | `int` / `INTEGER` | horas (`0–24`) | Não | Derivada (Open-Meteo) | Quantidade de horas preenchidas por interpolação temporal no dia (`0` em todos os 183 dias deste período). |

### 2. Meteorologia (`clima`)

| Coluna | Tipo (CSV / SQLite) | Unidade | Nulos | Fonte | Descrição e Regra de Transformação |
|---|---|---:|---|---|---|
| `temp_max_c` | `float` / `REAL` | `°C` | Não | Open-Meteo Weather (ERA5) | Temperatura máxima diária a 2 metros (`temperature_2m_max`). |
| `temp_media_c` | `float` / `REAL` | `°C` | Não | Open-Meteo Weather (ERA5) | Temperatura média diária a 2 metros (`temperature_2m_mean`). |
| `chuva_mm` | `float` / `REAL` | `mm` | Não | Open-Meteo Weather (ERA5) | Precipitação acumulada no dia (`precipitation_sum`), validada como `≥ 0`. |
| `umidade_media_pct` | `int` / `INTEGER` | `%` | Não | Open-Meteo Weather (ERA5) | Umidade relativa média diária a 2 metros (`relative_humidity_2m_mean`), entre `0` e `100`. |
| `umidade_min_pct` | `int` / `INTEGER` | `%` | Não | Open-Meteo Weather (ERA5) | Umidade relativa mínima diária a 2 metros (`relative_humidity_2m_min`), entre `0` e `100`. |
| `vento_max_kmh` | `float` / `REAL` | `km/h` | Não | Open-Meteo Weather (ERA5) | Velocidade máxima do vento a 10 metros (`wind_speed_10m_max`). |
| `vento_direcao_graus` | `int` / `INTEGER` | graus (`0–360`) | Não | Open-Meteo Weather (ERA5) | Direção predominante do vento a 10 metros (`wind_direction_10m_dominant`). |
| `dias_sem_chuva` | `int` / `INTEGER` | dias | Não | Derivada (Open-Meteo) | Contagem acumulada de dias consecutivos sem chuva relevante (`chuva_mm < 1 mm`); reinicia para `0` quando chove `≥ 1 mm`. |

### 3. Focos de Queimadas e Integração (`focos_queimadas` e `base_diaria_anapolis`)

| Coluna | Tipo (CSV / SQLite) | Unidade | Nulos | Fonte | Descrição e Regra de Transformação |
|---|---|---:|---|---|---|
| `focos_150km` | `int` / `INTEGER` | focos | Não* | INPE · Programa Queimadas | Contagem diária de focos (todos os satélites, sem duplicação de `id`) em um raio de `≤ 150 km` de Anápolis (distância de Haversine). |
| `focos_150km_ref` | `int` / `INTEGER` | focos | Não* | INPE · Programa Queimadas | Contagem diária de focos a `≤ 150 km` detectados exclusivamente pelo satélite de referência (`AQUA_M-T`). |
| `frp_150km` | `float` / `REAL` | `MW` | Não* | INPE · Programa Queimadas | Soma diária da Potência Radiativa do Fogo (`frp`, *Fire Radiative Power*) dos focos a `≤ 150 km`, arredondada a 1 casa. |
| `focos_go` | `int` / `INTEGER` | focos | Não* | INPE · Programa Queimadas | Contagem total de focos no estado de Goiás (`estado == "GOIAS"` após padronização de texto). |
| `sem_registro_inpe` | `bool` / `INTEGER` | `False/True` (`0/1`) | Não | Derivada (Merge 2) | Presente apenas em `base_diaria_anapolis`. Marca `True`/`1` nos dias sem nenhum foco detectado pelo INPE em GO ou no raio de 150 km (ocorre em `1` dia: `2026-11-22`, preenchido com `0` nas métricas de focos). |

> \* Na tabela normalizada `focos_queimadas`, existe apenas `182` linhas (dias com pelo menos 1 foco). Ao fazer `LEFT JOIN` a partir de `qualidade_ar` ou usar `base_diaria_anapolis`, o único dia sem registro (`2026-11-22`) recebe `0` com a flag `sem_registro_inpe = 1`.
