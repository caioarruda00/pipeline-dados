# Diagrama do Fluxo do Pipeline

![Diagrama do fluxo do pipeline](diagrama_pipeline.png)

```mermaid
flowchart LR
    subgraph E["1. Extração (dados/brutos/)"]
        A1["Open-Meteo Air Quality API<br/>(PM10, PM2.5, NO2 horários - CAMS)"]
        A2["Open-Meteo Historical Weather API<br/>(Clima diário - ERA5)"]
        A3["INPE Programa Queimadas<br/>(CSVs mensais Brasil jun-nov/2026)"]
    end

    subgraph T["2. Limpeza e Harmonização (01_extracao_integracao.ipynb)"]
        T1["Limpeza horária + resample diário<br/>(America/Sao_Paulo)"]
        T2["Validação de domínio +<br/>variável dias_sem_chuva"]
        T3["Deduplicação por id, UTC -> local,<br/>Haversine <= 150 km e agregação diária"]
    end

    subgraph I["3. Integração e Persistência"]
        M1["Merge 1 (inner 1:1) + Merge 2 (left 1:1)<br/>-> dados/tratados/base_diaria_anapolis.csv"]
        DB["02_etl_sql.ipynb + sql/consultas.sql<br/>-> dados/projeto.db (4 tabelas + 8 consultas)"]
    end

    subgraph V["4. EDA, Visualização e Entrega"]
        EDA["03_eda_visualizacao.ipynb<br/>(H1-H5, 7 gráficos, Antes/Depois, Painel Final)"]
        OUT["figuras/*.png + docs/<br/>(dicionário, diagrama, resumo_executivo.pdf, pitch_slides.pdf)"]
    end

    A1 --> T1 --> M1
    A2 --> T2 --> M1
    A3 --> T3 --> M1
    M1 --> DB --> EDA --> OUT
```
