-- ============================================================================
-- VERIFICACIÓN DEL DW FORMULA 1 (ejecutar en el Editor de consultas de dw_formula_1)
-- Valores esperados calculados con los CSV entregados.
-- ============================================================================

-- 1. Conteo por capa
SELECT 'bronze.results' AS tabla, COUNT(*) AS filas FROM bronze.results          -- 27562 (con duplicados y sucios)
UNION ALL SELECT 'silver.circuits',        COUNT(*) FROM silver.circuits          -- 77
UNION ALL SELECT 'silver.races',           COUNT(*) FROM silver.races             -- 1125
UNION ALL SELECT 'silver.drivers',         COUNT(*) FROM silver.drivers           -- 861   (874 - 13 duplicados)
UNION ALL SELECT 'silver.constructors',    COUNT(*) FROM silver.constructors      -- 212
UNION ALL SELECT 'silver.status',          COUNT(*) FROM silver.status            -- 139
UNION ALL SELECT 'silver.results',         COUNT(*) FROM silver.results           -- 26735
UNION ALL SELECT 'silver.quarantine',      COUNT(*) FROM silver.quarantine_results-- 25
UNION ALL SELECT 'silver.pit_stops',       COUNT(*) FROM silver.pit_stops         -- 11371 (11542 - 171 duplicados)
UNION ALL SELECT 'gold.dim_date',          COUNT(*) FROM gold.dim_date            -- 1125
UNION ALL SELECT 'gold.dim_race',          COUNT(*) FROM gold.dim_race            -- 1125
UNION ALL SELECT 'gold.dim_driver',        COUNT(*) FROM gold.dim_driver          -- 861
UNION ALL SELECT 'gold.dim_constructor',   COUNT(*) FROM gold.dim_constructor     -- 212
UNION ALL SELECT 'gold.dim_circuit',       COUNT(*) FROM gold.dim_circuit         -- 77
UNION ALL SELECT 'gold.dim_status',        COUNT(*) FROM gold.dim_status          -- 139
UNION ALL SELECT 'gold.fact_race_results', COUNT(*) FROM gold.fact_race_results   -- 26735
UNION ALL SELECT 'gold.fact_pit_stops',    COUNT(*) FROM gold.fact_pit_stops;     -- 11362

-- 2. Cuarentena: por qué se rechazó cada resultado
SELECT quarantine_reason, COUNT(*) AS filas
FROM silver.quarantine_results
GROUP BY quarantine_reason
ORDER BY filas DESC;   -- PUNTOS_NEGATIVOS 10, CONSTRUCTOR/DRIVER/RACE_ID_NO_EXISTE 5 c/u

-- 3. Antes y después de la limpieza (ejemplos)
SELECT TOP 10 b.name AS bronze_nombre, s.race_name AS silver_nombre, b.[date] AS bronze_fecha, s.race_date AS silver_fecha
FROM bronze.races b JOIN silver.races s ON s.race_id = TRY_CAST(b.raceId AS INT)
WHERE b.name <> s.race_name OR b.[date] <> CONVERT(VARCHAR(10), s.race_date, 23);

-- 4. Prueba del modelo estrella: pilotos con más victorias
SELECT TOP 10 d.full_name, d.nationality, SUM(f.is_win) AS victorias, SUM(f.is_podium) AS podios, SUM(f.points) AS puntos
FROM gold.fact_race_results f
JOIN gold.dim_driver d ON d.driver_sk = f.driver_sk
GROUP BY d.full_name, d.nationality
ORDER BY victorias DESC;

-- 5. Pit stops promedio por constructor desde 2015
SELECT TOP 10 c.constructor_name, COUNT(*) AS paradas, AVG(p.duration_sec) AS promedio_seg
FROM gold.fact_pit_stops p
JOIN gold.dim_constructor c ON c.constructor_sk = p.constructor_sk
JOIN gold.dim_date dd ON dd.date_sk = p.date_sk
WHERE dd.[year] >= 2015
GROUP BY c.constructor_name
ORDER BY promedio_seg;
