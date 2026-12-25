-- 1. Monthly production against plan
SELECT month, unit_code, production_ton, planned_ton,
       ROUND(100 * production_ton / NULLIF(planned_ton, 0), 1) AS plan_pct
FROM vw_monthly_summary ORDER BY month, unit_code;

-- 2. Lost tonnage by cause
SELECT u.code, o.limiting_factor, COUNT(*) AS hours,
       SUM(GREATEST(o.planned_ton - o.production_ton, 0)) AS lost_ton
FROM unit_operation o JOIN production_unit u USING (unit_id)
WHERE o.limiting_factor <> 'none'
GROUP BY u.code, o.limiting_factor ORDER BY u.code, lost_ton DESC;

-- 3. Energy intensity by month
SELECT month, unit_code, kwh_per_ton, m3_per_ton
FROM vw_monthly_summary ORDER BY unit_code, month;

-- 4. Electricity limit by hour of day in summer
SELECT EXTRACT(HOUR FROM ts) AS hour, ROUND(AVG(elec_limit_mw), 1) AS avg_limit_mw
FROM plant_hour WHERE EXTRACT(MONTH FROM ts) IN (6,7,8,9)
GROUP BY 1 ORDER BY 1;

-- 5. Monthly energy cost
SELECT DATE_TRUNC('month', o.ts)::date AS month,
       ROUND(SUM(o.elec_mwh * 1000 * e.price), 0) AS elec_cost,
       ROUND(SUM(o.gas_km3  * 1000 * g.price), 0) AS gas_cost
FROM unit_operation o
JOIN energy_tariff e ON e.source = 'ELEC' AND o.ts::date BETWEEN e.start_date AND e.end_date
JOIN energy_tariff g ON g.source = 'GAS'  AND o.ts::date BETWEEN g.start_date AND g.end_date
GROUP BY 1 ORDER BY 1;
