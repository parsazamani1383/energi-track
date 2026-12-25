-- One row per unit per hour: the table the ML project extracts.
CREATE OR REPLACE VIEW vw_ml_dataset AS
SELECT
    o.ts,
    u.code AS unit_code,
    EXTRACT(HOUR  FROM o.ts)::int AS hour,
    EXTRACT(MONTH FROM o.ts)::int AS month,
    h.temperature_c,
    h.elec_limit_mw,
    h.gas_limit_km3,
    o.planned_ton,
    COALESCE(m.lost_capacity, 0) AS maintenance_impact,
    o.input_stock_ton,
    o.production_ton,   -- target 1: achievable production
    o.elec_mwh,         -- target 2: electricity use
    o.gas_km3,          -- target 3: gas use
    o.limiting_factor   -- outcome: analysis only, never a model input
FROM unit_operation o
JOIN plant_hour h USING (ts)
JOIN production_unit u USING (unit_id)
LEFT JOIN LATERAL (
    SELECT LEAST(SUM(e.capacity_impact), 1) AS lost_capacity
    FROM maintenance mt
    JOIN equipment e USING (equipment_id)
    WHERE e.unit_id = o.unit_id AND o.ts >= mt.start_time AND o.ts < mt.end_time
) m ON TRUE;

CREATE OR REPLACE VIEW vw_monthly_summary AS
SELECT
    DATE_TRUNC('month', o.ts)::date AS month,
    u.code AS unit_code,
    SUM(o.planned_ton)    AS planned_ton,
    SUM(o.production_ton) AS production_ton,
    SUM(o.elec_mwh)       AS elec_mwh,
    SUM(o.gas_km3)        AS gas_km3,
    ROUND(1000 * SUM(o.elec_mwh) / NULLIF(SUM(o.production_ton), 0), 1) AS kwh_per_ton,
    ROUND(1000 * SUM(o.gas_km3)  / NULLIF(SUM(o.production_ton), 0), 1) AS m3_per_ton
FROM unit_operation o
JOIN production_unit u USING (unit_id)
GROUP BY 1, 2;
