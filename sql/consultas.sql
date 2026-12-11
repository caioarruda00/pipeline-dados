-- Consultas SQL da CP2 — Qualidade do Ar em Anápolis (Grupo 6)
-- Banco de referência: dados/projeto.db
-- Período: 2026-06-01 a 2026-11-30 (fuso America/Sao_Paulo)

-- Consulta 01: identificação dos dias com maiores concentrações de PM10
SELECT
    data,
    pm10_media,
    pm10_max_hora,
    pm25_media,
    ROUND(pm25_media / pm10_media, 2) AS razao_pm25_pm10,
    no2_media
FROM qualidade_ar
ORDER BY pm10_media DESC
LIMIT 10;

-- Consulta 02: identificação dos dias com maiores concentrações de PM2.5 e comparação com a diretriz de 24h da OMS (15 µg/m³)
SELECT
    data,
    pm25_media,
    pm25_max_hora,
    pm10_media,
    no2_media,
    CASE
        WHEN pm25_media > 15 THEN 'Acima (> 15 µg/m³)'
        ELSE 'Até 15 µg/m³'
    END AS referencia_oms_24h
FROM qualidade_ar
ORDER BY pm25_media DESC
LIMIT 10;

-- Consulta 03: comparação entre qualidade do ar e condições meteorológicas (faixas de umidade mínima e chuva)
SELECT
    CASE
        WHEN c.umidade_min_pct < 25 THEN '1. Muito seco (< 25%)'
        WHEN c.umidade_min_pct < 40 THEN '2. Seco (25% a 39%)'
        WHEN c.umidade_min_pct < 60 THEN '3. Moderado (40% a 59%)'
        ELSE '4. Úmido (>= 60%)'
    END AS faixa_umidade_min,
    COUNT(*) AS dias,
    ROUND(AVG(a.pm10_media), 2) AS pm10_medio,
    ROUND(AVG(a.pm25_media), 2) AS pm25_medio,
    ROUND(AVG(a.no2_media), 2) AS no2_medio,
    ROUND(AVG(c.chuva_mm), 2) AS chuva_media_mm,
    ROUND(AVG(c.dias_sem_chuva), 1) AS media_dias_sem_chuva
FROM qualidade_ar a
INNER JOIN clima c ON a.data = c.data
GROUP BY faixa_umidade_min
ORDER BY faixa_umidade_min;

-- Consulta 04: dias com maior quantidade de focos de queimadas integrados à qualidade do ar e ao clima (JOIN de três tabelas)
SELECT
    f.data,
    f.focos_150km,
    f.focos_150km_ref,
    f.frp_150km,
    f.focos_go,
    a.pm10_media,
    a.pm25_media,
    c.umidade_min_pct,
    c.chuva_mm,
    c.dias_sem_chuva
FROM focos_queimadas f
INNER JOIN qualidade_ar a ON f.data = a.data
INNER JOIN clima c ON f.data = c.data
ORDER BY f.focos_150km DESC
LIMIT 10;

-- Consulta 05: panorama mensal integrando qualidade do ar, meteorologia e focos de queimadas (JOIN de três tabelas com LEFT JOIN)
SELECT
    SUBSTR(a.data, 1, 7) AS mes,
    COUNT(*) AS dias,
    ROUND(AVG(a.pm10_media), 2) AS pm10_medio,
    ROUND(MAX(a.pm10_media), 2) AS pm10_max_dia,
    ROUND(AVG(a.pm25_media), 2) AS pm25_medio,
    SUM(CASE WHEN a.pm25_media > 15 THEN 1 ELSE 0 END) AS dias_pm25_acima_oms,
    ROUND(SUM(c.chuva_mm), 1) AS chuva_total_mm,
    ROUND(AVG(c.umidade_min_pct), 1) AS umidade_min_media,
    SUM(COALESCE(f.focos_150km, 0)) AS total_focos_150km,
    ROUND(SUM(COALESCE(f.frp_150km, 0)), 1) AS frp_total_150km
FROM qualidade_ar a
INNER JOIN clima c ON a.data = c.data
LEFT JOIN focos_queimadas f ON a.data = f.data
GROUP BY mes
ORDER BY mes;

-- Consulta 06: análise de qualidade dos dados e dias sem correspondência entre as três fontes
SELECT
    a.data,
    a.pm10_media,
    a.pm25_media,
    a.horas_validas,
    c.chuva_mm,
    c.umidade_min_pct,
    f.focos_150km,
    f.focos_go,
    CASE
        WHEN c.data IS NULL THEN 'Sem correspondência em clima'
        WHEN f.data IS NULL THEN 'Sem registro no INPE'
        WHEN a.horas_validas < 24 THEN 'Cobertura horária incompleta'
        ELSE 'Valor nulo em indicador'
    END AS motivo
FROM qualidade_ar a
LEFT JOIN clima c ON a.data = c.data
LEFT JOIN focos_queimadas f ON a.data = f.data
WHERE c.data IS NULL
   OR f.data IS NULL
   OR a.pm10_media IS NULL
   OR a.pm25_media IS NULL
   OR a.no2_media IS NULL
   OR a.horas_validas < 24
   OR c.chuva_mm IS NULL
   OR c.umidade_min_pct IS NULL
ORDER BY a.data;

-- Consulta 07: comparação entre dias com chuva e dias sem chuva (impacto na dispersão de poluentes)
SELECT
    CASE
        WHEN c.chuva_mm > 0 THEN 'Com chuva (> 0 mm)'
        ELSE 'Sem chuva (0 mm)'
    END AS condicao_chuva,
    COUNT(*) AS dias,
    ROUND(AVG(a.pm25_media), 2) AS pm25_medio,
    ROUND(AVG(a.pm10_media), 2) AS pm10_medio,
    ROUND(AVG(a.no2_media), 2) AS no2_medio,
    ROUND(AVG(COALESCE(f.focos_150km, 0)), 1) AS media_focos_150km
FROM qualidade_ar a
INNER JOIN clima c ON a.data = c.data
LEFT JOIN focos_queimadas f ON a.data = f.data
GROUP BY condicao_chuva
ORDER BY condicao_chuva;

-- Consulta 08: classificação dos dias por intensidade de focos no raio de 150 km e relação com PM2.5 e FRP
SELECT
    CASE
        WHEN COALESCE(f.focos_150km, 0) = 0 THEN '1. Sem focos (0)'
        WHEN f.focos_150km <= 30 THEN '2. Baixo (1 a 30 focos)'
        WHEN f.focos_150km <= 100 THEN '3. Moderado (31 a 100 focos)'
        ELSE '4. Alto (> 100 focos)'
    END AS faixa_focos_150km,
    COUNT(*) AS dias,
    ROUND(AVG(a.pm25_media), 2) AS pm25_medio,
    ROUND(MAX(a.pm25_media), 2) AS pm25_maximo,
    ROUND(AVG(a.no2_media), 2) AS no2_medio,
    ROUND(AVG(COALESCE(f.frp_150km, 0)), 1) AS frp_medio_150km
FROM qualidade_ar a
LEFT JOIN focos_queimadas f ON a.data = f.data
GROUP BY faixa_focos_150km
ORDER BY faixa_focos_150km;