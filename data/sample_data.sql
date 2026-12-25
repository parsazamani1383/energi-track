-- Same seed, same data
SET max_parallel_workers_per_gather = 0;
SELECT setseed(0.42);

-- EnergiTrack
-- Sample Data - Part 1: Base Data
-- PostgreSQL

-- =========================================================
-- 1. Production Units
-- =========================================================

INSERT INTO production_unit
(name, code, description, capacity, status, location)
VALUES
(
'Hot Rolling Unit',
'HRU-01',
'Production unit for manufacturing hot rolled steel sheets.',
120.00,
'Active',
'Production Hall A'
),
(
'Galvanizing Unit',
'GLV-01',
'Production unit for manufacturing galvanized steel sheets.',
80.00,
'Active',
'Production Hall B'
),
(
'Color Coating Unit',
'CCU-01',
'Production unit for manufacturing color-coated steel sheets.',
60.00,
'Active',
'Production Hall C'
)
ON CONFLICT DO NOTHING;

-- =========================================================
-- 2. Products
-- =========================================================

INSERT INTO product
(name, code, type, unit_of_measure, description)
VALUES
(
'Hot Rolled Sheet',
'PRD-HR',
'Hot Rolled',
'ton',
'Hot rolled steel sheet.'
),
(
'Galvanized Sheet',
'PRD-GV',
'Galvanized',
'ton',
'Zinc-coated steel sheet.'
),
(
'Color-Coated Sheet',
'PRD-CC',
'Color Coated',
'ton',
'Color-coated steel sheet.'
)
ON CONFLICT DO NOTHING;

-- =========================================================
-- 3. Production Unit - Product
-- =========================================================

INSERT INTO production_unit_product
(production_unit_id, product_id, capacity)
SELECT pu.production_unit_id, p.product_id, v.capacity
FROM (VALUES
    ('HRU-01', 'PRD-HR', 120.00::NUMERIC),
    ('GLV-01', 'PRD-GV', 80.00::NUMERIC),
    ('CCU-01', 'PRD-CC', 60.00::NUMERIC)
) AS v(unit_code, product_code, capacity)
JOIN production_unit pu ON pu.code = v.unit_code
JOIN product p ON p.code = v.product_code
ON CONFLICT (production_unit_id, product_id) DO NOTHING;

-- =========================================================
-- 4. Equipment
-- =========================================================

INSERT INTO equipment
(
production_unit_id,
name,
code,
type,
rated_power,
capacity,
installation_date,
status,
description
)
VALUES

-- Hot Rolling Unit
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'HRU-01'),
    'Reheating Furnace',
    'HRU-FUR-01',
    'Furnace',
    2500.00,
    120.00,
    '2022-03-15',
    'Active',
    'Main furnace used for heating steel before rolling.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'HRU-01'),
    'Roughing Mill',
    'HRU-RM-01',
    'Rolling Mill',
    3200.00,
    120.00,
    '2022-04-10',
    'Active',
    'Roughing mill for initial reduction of steel thickness.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'HRU-01'),
    'Finishing Mill',
    'HRU-FM-01',
    'Rolling Mill',
    3500.00,
    120.00,
    '2022-04-20',
    'Active',
    'Finishing mill for final rolling operations.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'HRU-01'),
    'Hydraulic Pump',
    'HRU-PMP-01',
    'Pump',
    180.00,
    120.00,
    '2022-05-02',
    'Active',
    'Hydraulic pump used in the rolling system.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'HRU-01'),
    'Air Compressor',
    'HRU-CMP-01',
    'Compressor',
    220.00,
    120.00,
    '2022-05-05',
    'Active',
    'Compressed air supply for the production unit.'
),

-- Galvanizing Unit
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01'),
    'Galvanizing Furnace',
    'GLV-FUR-01',
    'Furnace',
    1800.00,
    80.00,
    '2023-01-12',
    'Active',
    'Heating system used in the galvanizing process.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01'),
    'Galvanizing Line Motor',
    'GLV-MTR-01',
    'Motor',
    900.00,
    80.00,
    '2023-02-01',
    'Active',
    'Main drive motor of the galvanizing line.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01'),
    'Zinc Coating Pump',
    'GLV-PMP-01',
    'Pump',
    160.00,
    80.00,
    '2023-02-08',
    'Active',
    'Pump used in the coating system.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01'),
    'Air Compressor',
    'GLV-CMP-01',
    'Compressor',
    200.00,
    80.00,
    '2023-02-15',
    'Active',
    'Compressed air supply for the galvanizing line.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01'),
    'Cooling System Pump',
    'GLV-PMP-02',
    'Pump',
    140.00,
    80.00,
    '2023-02-20',
    'Active',
    'Pump used in the cooling system.'
),

-- Color Coating Unit
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01'),
    'Pre-Treatment Motor',
    'CCU-MTR-01',
    'Motor',
    450.00,
    60.00,
    '2023-06-10',
    'Active',
    'Drive motor for the surface preparation section.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01'),
    'Coating Line Motor',
    'CCU-MTR-02',
    'Motor',
    700.00,
    60.00,
    '2023-06-15',
    'Active',
    'Main drive motor of the color coating line.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01'),
    'Drying Furnace',
    'CCU-FUR-01',
    'Furnace',
    1200.00,
    60.00,
    '2023-06-20',
    'Active',
    'Drying system for coated steel sheets.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01'),
    'Cooling Pump',
    'CCU-PMP-01',
    'Pump',
    120.00,
    60.00,
    '2023-06-25',
    'Active',
    'Cooling pump for the coating line.'
),
(
    (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01'),
    'Air Compressor',
    'CCU-CMP-01',
    'Compressor',
    180.00,
    60.00,
    '2023-06-28',
    'Active',
    'Compressed air supply for the color coating line.'
)
ON CONFLICT DO NOTHING;

-- =========================================================
-- 5. Raw Materials
-- =========================================================

INSERT INTO raw_material
(name, code, type, unit_of_measure, description)
VALUES
(
'Steel Slab',
'RM-SLAB',
'Steel',
'ton',
'Steel slab used as the primary input for hot rolling.'
),
(
'Hot Rolled Coil',
'RM-HRC',
'Steel',
'ton',
'Hot rolled coil used as input material for downstream processing.'
),
(
'Zinc',
'RM-ZINC',
'Coating',
'ton',
'Zinc used for galvanizing steel sheets.'
),
(
'Paint',
'RM-PAINT',
'Coating',
'ton',
'Coating material used for color-coated steel sheets.'
),
(
'Cleaning Chemical',
'RM-CLEAN',
'Chemical',
'ton',
'Material used for surface cleaning and preparation.'
),
(
'Protective Coating',
'RM-PROTECT',
'Coating',
'ton',
'Protective coating material used in downstream processing.'
)
ON CONFLICT DO NOTHING;

-- =========================================================
-- 6. Energy Sources
-- =========================================================

INSERT INTO energy_source
(name, code, unit_of_measure, description)
VALUES
(
'Electricity',
'ELEC',
'kWh',
'Electrical energy consumed by industrial equipment.'
),
(
'Natural Gas',
'GAS',
'm3',
'Natural gas consumed by furnaces and other applicable equipment.'
)
ON CONFLICT DO NOTHING;

-- =========================================================
-- Upstream units: the largest gas (DRI) and electricity (EAF) users
-- =========================================================

INSERT INTO production_unit (name, code, description, capacity, status, location) VALUES
('Direct Reduction Unit', 'DRI-01', 'Produces sponge iron using natural gas.', 160.00, 'Active', 'Production Hall D'),
('Steelmaking Unit', 'SMU-01', 'Electric arc furnace and continuous casting.', 140.00, 'Active', 'Production Hall E');

INSERT INTO product (name, code, type, unit_of_measure, description) VALUES
('Sponge Iron', 'PRD-DRI', 'Sponge Iron', 'ton', 'Direct reduced iron.'),
('Steel Slab', 'PRD-SL', 'Slab', 'ton', 'Cast steel slab.');

INSERT INTO production_unit_product (production_unit_id, product_id, capacity)
SELECT pu.production_unit_id, p.product_id, pu.capacity
FROM (VALUES ('DRI-01', 'PRD-DRI'), ('SMU-01', 'PRD-SL')) AS v(unit_code, product_code)
JOIN production_unit pu ON pu.code = v.unit_code
JOIN product p ON p.code = v.product_code;

INSERT INTO equipment
(production_unit_id, name, code, type, rated_power, capacity, installation_date, status, description)
SELECT pu.production_unit_id, v.name, v.code, v.type, v.power, pu.capacity, v.installed::date, 'Active', v.description
FROM (VALUES
    ('DRI-01', 'Reformer', 'DRI-REF-01', 'Furnace', 9000, '2021-05-10', 'Produces reducing gas.'),
    ('DRI-01', 'Shaft Furnace', 'DRI-FUR-01', 'Furnace', 6000, '2021-05-20', 'Reduces iron ore pellets.'),
    ('DRI-01', 'Process Gas Compressor', 'DRI-CMP-01', 'Compressor', 5000, '2021-06-01', 'Circulates process gas.'),
    ('SMU-01', 'Electric Arc Furnace', 'SMU-EAF-01', 'Furnace', 80000, '2021-08-15', 'Melts sponge iron.'),
    ('SMU-01', 'Ladle Furnace', 'SMU-LF-01', 'Furnace', 8000, '2021-08-20', 'Secondary steelmaking.'),
    ('SMU-01', 'Continuous Caster', 'SMU-CCM-01', 'Other', 4000, '2021-09-01', 'Casts slabs.')
) AS v(unit_code, name, code, type, power, installed, description)
JOIN production_unit pu ON pu.code = v.unit_code;

-- Gas intensity (m3 per ton of unit output) of the gas-fired equipment
UPDATE equipment e SET gas_per_ton = v.gas
FROM (VALUES ('DRI-REF-01', 290), ('SMU-EAF-01', 3), ('HRU-FUR-01', 45),
             ('GLV-FUR-01', 30), ('CCU-FUR-01', 20)) AS v(code, gas)
WHERE e.code = v.code;

INSERT INTO raw_material (name, code, type, unit_of_measure, description) VALUES
('Iron Ore Pellet', 'RM-PELLET', 'Iron Ore', 'ton', 'Input of direct reduction.'),
('Sponge Iron', 'RM-DRI', 'Iron', 'ton', 'Input of steelmaking.');

-- EnergiTrack
-- Sample Data - Part 2: Energy Tariffs
-- PostgreSQL

-- =========================================================
-- Energy Tariffs
-- =========================================================

INSERT INTO energy_tariff
(energy_source_id, start_date, end_date, price_per_unit)
VALUES
-- Electricity
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2024-01-01', '2024-03-31', 0.0850),
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2024-04-01', '2024-06-30', 0.0900),
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2024-07-01', '2024-09-30', 0.0950),
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2024-10-01', '2024-12-31', 0.1000),

((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2025-01-01', '2025-03-31', 0.1050),
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2025-04-01', '2025-06-30', 0.1100),
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2025-07-01', '2025-09-30', 0.1150),
((SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'), '2025-10-01', '2025-12-31', 0.1200),

-- Natural Gas
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2024-01-01', '2024-03-31', 0.3200),
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2024-04-01', '2024-06-30', 0.3350),
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2024-07-01', '2024-09-30', 0.3500),
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2024-10-01', '2024-12-31', 0.3650),

((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2025-01-01', '2025-03-31', 0.3800),
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2025-04-01', '2025-06-30', 0.3950),
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2025-07-01', '2025-09-30', 0.4100),
((SELECT energy_source_id FROM energy_source WHERE code = 'GAS'), '2025-10-01', '2025-12-31', 0.4250);

-- EnergiTrack
-- Sample Data - Part 3: Maintenance
-- PostgreSQL

-- =========================================================
-- Maintenance Records
-- =========================================================

INSERT INTO maintenance
(equipment_id, start_time, end_time, type, cost, description)
VALUES

-- =========================================================
-- Hot Rolling Unit
-- =========================================================

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-01-08 08:00', '2024-01-08 13:00', 'Preventive', 1850.00, 'Routine inspection and cleaning of reheating furnace.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-01-15 14:00', '2024-01-15 20:00', 'Preventive', 2400.00, 'Inspection and lubrication of roughing mill components.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-01-22 07:00', '2024-01-22 15:00', 'Corrective', 4200.00, 'Replacement of worn finishing mill bearings.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-02-03 09:00', '2024-02-03 12:00', 'Preventive', 950.00, 'Hydraulic pump inspection and filter replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-02-11 10:00', '2024-02-11 15:00', 'Preventive', 1100.00, 'Compressor inspection and air filter replacement.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-02-19 06:00', '2024-02-19 16:00', 'Corrective', 6800.00, 'Repair of furnace burner control system.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-02-27 13:00', '2024-02-27 18:00', 'Preventive', 2100.00, 'Rolling mill alignment inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-03-06 08:00', '2024-03-06 14:00', 'Preventive', 2300.00, 'Inspection and lubrication of finishing stands.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-03-14 11:00', '2024-03-14 15:00', 'Corrective', 1750.00, 'Hydraulic pressure issue correction.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-03-23 07:00', '2024-03-23 13:00', 'Preventive', 1250.00, 'Compressor valve and pressure inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-04-04 06:00', '2024-04-04 14:00', 'Preventive', 1950.00, 'Furnace burner and temperature sensor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-04-12 09:00', '2024-04-12 17:00', 'Corrective', 5100.00, 'Replacement of damaged coupling.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-04-20 07:00', '2024-04-20 12:00', 'Preventive', 2200.00, 'Finishing mill lubrication and inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-04-28 10:00', '2024-04-28 16:00', 'Preventive', 1150.00, 'Pump seal inspection and replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-05-05 08:00', '2024-05-05 14:00', 'Corrective', 2600.00, 'Compressor pressure regulator repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-05-13 06:00', '2024-05-13 15:00', 'Preventive', 2050.00, 'Furnace refractory inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-05-21 12:00', '2024-05-21 19:00', 'Preventive', 2450.00, 'Roughing mill gearbox inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-05-29 07:00', '2024-05-29 15:00', 'Corrective', 5900.00, 'Repair of finishing mill drive system.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-06-07 09:00', '2024-06-07 13:00', 'Preventive', 1000.00, 'Hydraulic system inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-06-15 08:00', '2024-06-15 13:00', 'Preventive', 1200.00, 'Compressor cooling system inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-06-24 06:00', '2024-06-24 18:00', 'Corrective', 7200.00, 'Furnace fuel control system repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-07-03 10:00', '2024-07-03 16:00', 'Preventive', 2300.00, 'Roll inspection and lubrication.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-07-11 07:00', '2024-07-11 13:00', 'Preventive', 2150.00, 'Finishing mill bearing inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-07-20 09:00', '2024-07-20 14:00', 'Corrective', 1850.00, 'Hydraulic leakage repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-07-28 11:00', '2024-07-28 17:00', 'Preventive', 1350.00, 'Compressor maintenance and cleaning.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-08-06 06:00', '2024-08-06 14:00', 'Preventive', 2150.00, 'Furnace temperature control inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-08-14 08:00', '2024-08-14 15:00', 'Corrective', 4700.00, 'Replacement of damaged rolling component.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-08-23 07:00', '2024-08-23 16:00', 'Preventive', 2500.00, 'Finishing mill alignment and lubrication.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-08-31 10:00', '2024-08-31 14:00', 'Preventive', 1050.00, 'Pump inspection and filter replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-09-08 09:00', '2024-09-08 15:00', 'Corrective', 2900.00, 'Compressor motor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-09-16 06:00', '2024-09-16 15:00', 'Preventive', 2250.00, 'Furnace inspection and burner cleaning.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-09-24 11:00', '2024-09-24 18:00', 'Preventive', 2350.00, 'Gearbox lubrication and inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-10-02 07:00', '2024-10-02 13:00', 'Corrective', 5300.00, 'Finishing mill drive repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-10-10 08:00', '2024-10-10 13:00', 'Preventive', 1100.00, 'Hydraulic pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-10-18 10:00', '2024-10-18 16:00', 'Preventive', 1300.00, 'Compressor pressure system inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-10-27 06:00', '2024-10-27 17:00', 'Corrective', 6400.00, 'Furnace burner replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-11-04 09:00', '2024-11-04 15:00', 'Preventive', 2200.00, 'Roughing mill preventive maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-11-12 07:00', '2024-11-12 14:00', 'Preventive', 2400.00, 'Finishing mill inspection and lubrication.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-11-21 10:00', '2024-11-21 15:00', 'Corrective', 1950.00, 'Hydraulic valve replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-11-29 08:00', '2024-11-29 14:00', 'Preventive', 1250.00, 'Compressor maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2024-12-07 06:00', '2024-12-07 14:00', 'Preventive', 2300.00, 'Annual furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2024-12-15 10:00', '2024-12-15 18:00', 'Corrective', 4900.00, 'Repair of rolling mill gearbox.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2024-12-23 07:00', '2024-12-23 13:00', 'Preventive', 2150.00, 'Finishing mill inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2024-12-27 09:00', '2024-12-27 14:00', 'Preventive', 1050.00, 'Hydraulic system inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2024-12-30 11:00', '2024-12-30 17:00', 'Corrective', 2800.00, 'Compressor motor repair.'),

-- =========================================================
-- Galvanizing Unit
-- =========================================================

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-01-12 07:00', '2024-01-12 15:00', 'Preventive', 1700.00, 'Galvanizing furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-01-25 09:00', '2024-01-25 14:00', 'Preventive', 1450.00, 'Main line motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-02-08 10:00', '2024-02-08 14:00', 'Corrective', 2100.00, 'Zinc coating pump seal replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-02-17 08:00', '2024-02-17 14:00', 'Preventive', 1200.00, 'Compressor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-02-28 09:00', '2024-02-28 13:00', 'Preventive', 950.00, 'Cooling pump maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-03-09 06:00', '2024-03-09 15:00', 'Corrective', 5600.00, 'Furnace temperature control repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-03-18 10:00', '2024-03-18 16:00', 'Preventive', 1500.00, 'Motor bearing inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-03-27 08:00', '2024-03-27 13:00', 'Preventive', 1100.00, 'Coating pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-04-06 09:00', '2024-04-06 15:00', 'Corrective', 2400.00, 'Compressor valve repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-04-15 11:00', '2024-04-15 15:00', 'Preventive', 1000.00, 'Cooling system pump inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-04-24 07:00', '2024-04-24 16:00', 'Preventive', 1850.00, 'Furnace burner inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-05-03 09:00', '2024-05-03 15:00', 'Corrective', 3200.00, 'Motor coupling replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-05-12 10:00', '2024-05-12 14:00', 'Preventive', 1050.00, 'Zinc pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-05-20 08:00', '2024-05-20 14:00', 'Preventive', 1250.00, 'Compressor cooling inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-05-29 11:00', '2024-05-29 16:00', 'Corrective', 1900.00, 'Cooling pump motor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-06-08 06:00', '2024-06-08 15:00', 'Corrective', 6100.00, 'Furnace burner control repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-06-17 09:00', '2024-06-17 15:00', 'Preventive', 1550.00, 'Main drive motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-06-26 08:00', '2024-06-26 13:00', 'Preventive', 1150.00, 'Coating pump filter replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-07-05 10:00', '2024-07-05 16:00', 'Corrective', 2700.00, 'Compressor pressure system repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-07-14 09:00', '2024-07-14 13:00', 'Preventive', 950.00, 'Cooling pump inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-07-23 07:00', '2024-07-23 16:00', 'Preventive', 1900.00, 'Furnace refractory inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-08-01 10:00', '2024-08-01 17:00', 'Corrective', 3500.00, 'Main motor bearing replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-08-10 08:00', '2024-08-10 13:00', 'Preventive', 1100.00, 'Zinc pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-08-19 09:00', '2024-08-19 15:00', 'Preventive', 1300.00, 'Compressor maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-08-28 11:00', '2024-08-28 16:00', 'Corrective', 2000.00, 'Cooling pump seal repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-09-06 06:00', '2024-09-06 15:00', 'Corrective', 5800.00, 'Galvanizing furnace repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-09-15 09:00', '2024-09-15 15:00', 'Preventive', 1500.00, 'Motor lubrication and inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-09-24 08:00', '2024-09-24 13:00', 'Preventive', 1050.00, 'Coating pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-10-03 10:00', '2024-10-03 16:00', 'Corrective', 2550.00, 'Compressor motor repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-10-12 09:00', '2024-10-12 14:00', 'Preventive', 1000.00, 'Cooling pump inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-10-21 07:00', '2024-10-21 16:00', 'Preventive', 1950.00, 'Furnace burner inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-10-30 10:00', '2024-10-30 17:00', 'Corrective', 3300.00, 'Motor coupling repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-11-08 08:00', '2024-11-08 14:00', 'Preventive', 1150.00, 'Coating pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-11-17 09:00', '2024-11-17 15:00', 'Preventive', 1250.00, 'Compressor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-11-26 11:00', '2024-11-26 16:00', 'Corrective', 1850.00, 'Cooling pump repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2024-12-05 06:00', '2024-12-05 15:00', 'Corrective', 5900.00, 'Furnace control system repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2024-12-14 09:00', '2024-12-14 15:00', 'Preventive', 1550.00, 'Main motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2024-12-23 08:00', '2024-12-23 13:00', 'Preventive', 1100.00, 'Coating pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2024-12-27 10:00', '2024-12-27 16:00', 'Corrective', 2650.00, 'Compressor valve repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2024-12-30 09:00', '2024-12-30 14:00', 'Preventive', 950.00, 'Cooling pump maintenance.'),

-- =========================================================
-- Color Coating Unit
-- =========================================================

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-01-10 08:00', '2024-01-10 13:00', 'Preventive', 1000.00, 'Pre-treatment motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-01-20 09:00', '2024-01-20 15:00', 'Preventive', 1500.00, 'Coating line motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-01-29 07:00', '2024-01-29 14:00', 'Corrective', 3400.00, 'Drying furnace temperature control repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-02-09 10:00', '2024-02-09 14:00', 'Preventive', 850.00, 'Cooling pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-02-18 08:00', '2024-02-18 14:00', 'Preventive', 1100.00, 'Air compressor maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-02-27 09:00', '2024-02-27 14:00', 'Corrective', 1800.00, 'Motor bearing replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-03-07 10:00', '2024-03-07 17:00', 'Preventive', 1650.00, 'Coating line motor lubrication.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-03-16 07:00', '2024-03-16 16:00', 'Preventive', 1900.00, 'Drying furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-03-25 09:00', '2024-03-25 13:00', 'Corrective', 1550.00, 'Cooling pump seal repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-04-04 08:00', '2024-04-04 14:00', 'Preventive', 1150.00, 'Compressor inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-04-13 10:00', '2024-04-13 15:00', 'Preventive', 1050.00, 'Pre-treatment motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-04-22 09:00', '2024-04-22 16:00', 'Corrective', 2800.00, 'Coating motor coupling repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-05-01 07:00', '2024-05-01 15:00', 'Preventive', 1950.00, 'Drying furnace burner inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-05-10 11:00', '2024-05-10 15:00', 'Preventive', 900.00, 'Cooling pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-05-19 08:00', '2024-05-19 14:00', 'Corrective', 2200.00, 'Compressor pressure valve repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-05-28 09:00', '2024-05-28 14:00', 'Preventive', 1050.00, 'Motor lubrication and inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-06-06 10:00', '2024-06-06 17:00', 'Preventive', 1700.00, 'Coating line drive inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-06-15 07:00', '2024-06-15 16:00', 'Corrective', 4100.00, 'Drying furnace control repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-06-24 09:00', '2024-06-24 13:00', 'Preventive', 900.00, 'Cooling pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-07-03 08:00', '2024-07-03 14:00', 'Preventive', 1200.00, 'Compressor maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-07-12 10:00', '2024-07-12 15:00', 'Corrective', 1950.00, 'Pre-treatment motor repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-07-21 09:00', '2024-07-21 16:00', 'Preventive', 1750.00, 'Coating motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-07-30 07:00', '2024-07-30 15:00', 'Preventive', 2000.00, 'Drying furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-08-08 11:00', '2024-08-08 15:00', 'Corrective', 1450.00, 'Cooling pump seal replacement.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-08-17 08:00', '2024-08-17 14:00', 'Preventive', 1150.00, 'Compressor inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-08-26 09:00', '2024-08-26 14:00', 'Preventive', 1050.00, 'Motor inspection and lubrication.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-09-04 10:00', '2024-09-04 17:00', 'Corrective', 3100.00, 'Coating line motor bearing repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-09-13 07:00', '2024-09-13 16:00', 'Preventive', 1900.00, 'Drying furnace maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-09-22 09:00', '2024-09-22 13:00', 'Preventive', 900.00, 'Cooling pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-10-01 08:00', '2024-10-01 14:00', 'Corrective', 2350.00, 'Compressor motor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-10-10 10:00', '2024-10-10 15:00', 'Preventive', 1050.00, 'Pre-treatment motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-10-19 09:00', '2024-10-19 16:00', 'Preventive', 1800.00, 'Coating line motor maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-10-28 07:00', '2024-10-28 15:00', 'Corrective', 3900.00, 'Drying furnace burner repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-11-06 11:00', '2024-11-06 15:00', 'Preventive', 950.00, 'Cooling pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-11-15 08:00', '2024-11-15 14:00', 'Preventive', 1200.00, 'Compressor maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2024-11-24 09:00', '2024-11-24 14:00', 'Corrective', 1850.00, 'Pre-treatment motor bearing repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2024-12-03 10:00', '2024-12-03 17:00', 'Preventive', 1750.00, 'Coating motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2024-12-12 07:00', '2024-12-12 16:00', 'Preventive', 2050.00, 'Annual drying furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2024-12-21 09:00', '2024-12-21 13:00', 'Corrective', 1500.00, 'Cooling pump repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2024-12-29 08:00', '2024-12-29 14:00', 'Preventive', 1250.00, 'Compressor annual inspection.'),

-- =========================================================
-- Additional Maintenance Records - 2025
-- =========================================================

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2025-01-07 06:00', '2025-01-07 14:00', 'Preventive', 2400.00, 'Annual reheating furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2025-01-16 09:00', '2025-01-16 16:00', 'Corrective', 5200.00, 'Roughing mill drive repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2025-01-25 07:00', '2025-01-25 15:00', 'Preventive', 2450.00, 'Finishing mill maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2025-02-03 10:00', '2025-02-03 15:00', 'Preventive', 1100.00, 'Hydraulic pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2025-02-12 08:00', '2025-02-12 14:00', 'Corrective', 2850.00, 'Compressor motor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2025-02-21 06:00', '2025-02-21 15:00', 'Preventive', 2000.00, 'Galvanizing furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2025-03-02 09:00', '2025-03-02 16:00', 'Preventive', 1600.00, 'Main drive motor maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2025-03-11 08:00', '2025-03-11 13:00', 'Corrective', 2250.00, 'Zinc coating pump repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2025-03-20 10:00', '2025-03-20 16:00', 'Preventive', 1350.00, 'Compressor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2025-03-29 09:00', '2025-03-29 14:00', 'Preventive', 1000.00, 'Cooling pump maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2025-04-07 08:00', '2025-04-07 14:00', 'Preventive', 1100.00, 'Pre-treatment motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2025-04-16 09:00', '2025-04-16 17:00', 'Corrective', 3200.00, 'Coating motor drive repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2025-04-25 07:00', '2025-04-25 16:00', 'Preventive', 2100.00, 'Drying furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2025-05-04 10:00', '2025-05-04 14:00', 'Preventive', 950.00, 'Cooling pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2025-05-13 08:00', '2025-05-13 15:00', 'Corrective', 2450.00, 'Compressor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2025-05-22 06:00', '2025-05-22 16:00', 'Corrective', 7100.00, 'Reheating furnace control system repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2025-06-01 09:00', '2025-06-01 15:00', 'Preventive', 2350.00, 'Roughing mill inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2025-06-10 07:00', '2025-06-10 14:00', 'Preventive', 2500.00, 'Finishing mill lubrication.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2025-06-19 10:00', '2025-06-19 15:00', 'Corrective', 1800.00, 'Hydraulic system repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2025-06-28 08:00', '2025-06-28 14:00', 'Preventive', 1300.00, 'Compressor maintenance.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2025-07-07 06:00', '2025-07-07 16:00', 'Corrective', 6200.00, 'Galvanizing furnace burner repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2025-07-16 09:00', '2025-07-16 15:00', 'Preventive', 1650.00, 'Main motor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2025-07-25 08:00', '2025-07-25 14:00', 'Preventive', 1200.00, 'Zinc pump inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2025-08-03 10:00', '2025-08-03 16:00', 'Corrective', 2750.00, 'Compressor valve repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2025-08-12 09:00', '2025-08-12 13:00', 'Preventive', 1050.00, 'Cooling pump inspection.'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2025-08-21 08:00', '2025-08-21 14:00', 'Preventive', 1150.00, 'Pre-treatment motor maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2025-08-30 09:00', '2025-08-30 17:00', 'Corrective', 3400.00, 'Coating line motor repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2025-09-08 07:00', '2025-09-08 16:00', 'Preventive', 2150.00, 'Drying furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2025-09-17 10:00', '2025-09-17 14:00', 'Preventive', 950.00, 'Cooling pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2025-09-26 08:00', '2025-09-26 15:00', 'Corrective', 2550.00, 'Compressor motor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2025-10-05 06:00', '2025-10-05 15:00', 'Preventive', 2500.00, 'Furnace annual inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2025-10-14 09:00', '2025-10-14 17:00', 'Corrective', 5400.00, 'Roughing mill gearbox repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2025-10-23 07:00', '2025-10-23 14:00', 'Preventive', 2550.00, 'Finishing mill inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2025-11-01 10:00', '2025-11-01 15:00', 'Preventive', 1150.00, 'Hydraulic pump maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2025-11-10 08:00', '2025-11-10 14:00', 'Corrective', 2950.00, 'Compressor repair.'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2025-11-19 06:00', '2025-11-19 15:00', 'Preventive', 2050.00, 'Galvanizing furnace inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2025-11-28 09:00', '2025-11-28 16:00', 'Preventive', 1700.00, 'Main motor maintenance.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2025-12-07 08:00', '2025-12-07 14:00', 'Corrective', 2300.00, 'Zinc coating pump repair.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2025-12-16 10:00', '2025-12-16 16:00', 'Preventive', 1400.00, 'Compressor inspection.'),
((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2025-12-25 09:00', '2025-12-25 14:00', 'Preventive', 1050.00, 'Cooling pump maintenance.');

INSERT INTO maintenance
    (equipment_id, start_time, end_time, type, cost, description)
VALUES

-- Additional Maintenance Records

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2025-01-18 02:00:00', '2025-01-18 08:00:00',
 'Preventive', 18500.00,
 'Reheating furnace inspection and burner cleaning'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-RM-01'), '2025-02-07 22:00:00', '2025-02-08 06:00:00',
 'Corrective', 32000.00,
 'Roughing mill hydraulic system repair'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2025-02-21 01:00:00', '2025-02-21 07:00:00',
 'Preventive', 21000.00,
 'Finishing mill inspection and roller alignment'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-PMP-01'), '2025-03-12 03:00:00', '2025-03-12 07:00:00',
 'Preventive', 9500.00,
 'Hydraulic pump inspection and filter replacement'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-CMP-01'), '2025-03-28 23:00:00', '2025-03-29 05:00:00',
 'Corrective', 14500.00,
 'Air compressor pressure system repair'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-FUR-01'), '2025-04-16 02:00:00', '2025-04-16 09:00:00',
 'Preventive', 15200.00,
 'Galvanizing furnace burner inspection'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2025-05-03 00:00:00', '2025-05-03 06:00:00',
 'Corrective', 19800.00,
 'Galvanizing line motor bearing replacement'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-01'), '2025-05-19 01:00:00', '2025-05-19 05:00:00',
 'Preventive', 7800.00,
 'Zinc coating pump inspection'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-CMP-01'), '2025-06-08 22:00:00', '2025-06-09 04:00:00',
 'Preventive', 11200.00,
 'Air compressor maintenance and valve inspection'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-PMP-02'), '2025-06-24 02:00:00', '2025-06-24 07:00:00',
 'Corrective', 12500.00,
 'Cooling system pump repair'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-01'), '2025-07-15 23:00:00', '2025-07-16 05:00:00',
 'Preventive', 8500.00,
 'Pre-treatment motor inspection'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-MTR-02'), '2025-08-02 01:00:00', '2025-08-02 06:00:00',
 'Corrective', 17600.00,
 'Coating line motor electrical repair'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2025-08-17 22:00:00', '2025-08-18 06:00:00',
 'Preventive', 13800.00,
 'Drying furnace inspection and cleaning'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-PMP-01'), '2025-09-05 02:00:00', '2025-09-05 05:00:00',
 'Preventive', 6200.00,
 'Cooling pump inspection'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-CMP-01'), '2025-09-23 23:00:00', '2025-09-24 05:00:00',
 'Corrective', 10900.00,
 'Air compressor motor repair'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FUR-01'), '2025-10-11 01:00:00', '2025-10-11 07:00:00',
 'Preventive', 19200.00,
 'Reheating furnace preventive maintenance'),

((SELECT equipment_id FROM equipment WHERE code = 'HRU-FM-01'), '2025-10-29 22:00:00', '2025-10-30 05:00:00',
 'Corrective', 27500.00,
 'Finishing mill drive system repair'),

((SELECT equipment_id FROM equipment WHERE code = 'GLV-MTR-01'), '2025-11-14 02:00:00', '2025-11-14 08:00:00',
 'Preventive', 13400.00,
 'Galvanizing line motor inspection'),

((SELECT equipment_id FROM equipment WHERE code = 'CCU-FUR-01'), '2025-12-06 23:00:00', '2025-12-07 06:00:00',
 'Corrective', 22100.00,
 'Drying furnace temperature control repair');

-- Maintenance of the upstream equipment (about every 75 days, some corrective)
INSERT INTO maintenance (equipment_id, start_time, end_time, type, cost, description)
SELECT x.equipment_id, x.start_time, x.start_time + x.hours * INTERVAL '1 hour', x.type,
       ROUND((x.hours * CASE WHEN x.type = 'Corrective' THEN 2500 ELSE 1500 END)::numeric, 2),
       x.type || ' maintenance of ' || x.name
FROM (
    SELECT e.equipment_id, e.name,
           g.d + (e.equipment_id % 6) * INTERVAL '11 days' + INTERVAL '6 hours' AS start_time,
           6 + FLOOR(RANDOM() * 14)::int AS hours,
           CASE WHEN RANDOM() < 0.25 THEN 'Corrective' ELSE 'Preventive' END AS type
    FROM equipment e
    JOIN production_unit pu USING (production_unit_id)
    CROSS JOIN generate_series(TIMESTAMP '2024-01-05', TIMESTAMP '2025-10-25', INTERVAL '75 days') AS g(d)
    WHERE pu.code IN ('DRI-01', 'SMU-01')
    ORDER BY e.equipment_id, g.d
) x;

-- EnergiTrack
-- Sample Data - Part 4: Weather, Energy Limits and Production
-- PostgreSQL
--
-- weather/season -> energy limits -> (with maintenance) production -> energy use

-- =========================================================
-- Hourly weather and energy limits (Isfahan-like seasons)
-- =========================================================

WITH demand AS (          -- hourly demand of the whole plant at full load
    SELECT SUM(e.rated_power * 0.88) AS elec, SUM(e.gas_per_ton * pu.capacity) AS gas
    FROM equipment e JOIN production_unit pu USING (production_unit_id)
),
days AS MATERIALIZED (    -- day-to-day variation
    SELECT d::date AS day, RANDOM() - 0.5 AS temp_shift,
           RANDOM() - 0.5 AS elec_shift, RANDOM() - 0.5 AS gas_shift
    FROM generate_series(TIMESTAMP '2024-01-01', TIMESTAMP '2025-12-31', INTERVAL '1 day') AS d
),
weather AS MATERIALIZED (
    SELECT t.ts, d.elec_shift, d.gas_shift,
           EXTRACT(MONTH FROM t.ts)::int AS month,
           EXTRACT(HOUR FROM t.ts)::int AS hour,
           EXTRACT(YEAR FROM t.ts)::int AS year,
           (ARRAY[4,7,12,17,22,28,31,29,25,18,11,6])[EXTRACT(MONTH FROM t.ts)::int]
             + 8 * d.temp_shift
             + 6 * SIN((EXTRACT(HOUR FROM t.ts) - 9) / 24.0 * 2 * PI()) AS temp
    FROM generate_series(TIMESTAMP '2024-01-01 00:00', TIMESTAMP '2025-12-31 23:00', INTERVAL '1 hour') AS t(ts)
    JOIN days d ON d.day = t.ts::date
    ORDER BY t.ts
)
INSERT INTO plant_hour (timestamp, temperature_c, electricity_limit_kwh, natural_gas_limit_m3)
SELECT w.ts,
       ROUND(w.temp::numeric, 1),
       ROUND((demand.elec * LEAST(1.15,
             -- electricity is short in summer, mostly at peak hours
             (ARRAY[1.10,1.10,1.10,1.05,0.90,0.72,0.65,0.68,0.80,1.00,1.08,1.10])[w.month]
             + 0.2 * w.elec_shift
             + CASE WHEN w.month BETWEEN 5 AND 9
                    THEN CASE WHEN w.hour BETWEEN 12 AND 22 THEN -0.10 ELSE 0.08 END
                    ELSE 0 END
             - CASE WHEN w.year = 2025 THEN 0.04 ELSE 0 END))::numeric, 2),
       -- gas is short when homes need heating
       ROUND((demand.gas * LEAST(1.15, 1.12 - 0.045 * GREATEST(0, 10 - w.temp)
                                        + 0.15 * w.gas_shift))::numeric, 2)
FROM weather w CROSS JOIN demand
ORDER BY w.ts;

-- =========================================================
-- Hourly production of every unit
-- =========================================================

WITH unit AS (
    SELECT pu.production_unit_id, pu.code, pup.product_id, pu.capacity, v.min_load,
           v.elec_priority, v.gas_priority,
           SUM(e.rated_power) * 0.88 AS elec_full,
           SUM(e.gas_per_ton) * pu.capacity AS gas_full
    FROM (VALUES
        -- code, minimum load, who gets scarce electricity / gas first
        ('CCU-01', 0.40, 1, 2),
        ('GLV-01', 0.40, 2, 3),
        ('HRU-01', 0.40, 3, 4),
        ('DRI-01', 0.55, 4, 5),
        ('SMU-01', 0.35, 5, 1)
    ) AS v(code, min_load, elec_priority, gas_priority)
    JOIN production_unit pu ON pu.code = v.code
    JOIN production_unit_product pup USING (production_unit_id)
    JOIN equipment e USING (production_unit_id)
    GROUP BY pu.production_unit_id, pu.code, pup.product_id, pu.capacity,
             v.min_load, v.elec_priority, v.gas_priority
),
critical_stop AS MATERIALIZED (   -- maintenance on equipment that limits the line
    SELECT e.production_unit_id, m.type, m.start_time, m.end_time
    FROM maintenance m
    JOIN equipment e USING (equipment_id)
    JOIN production_unit pu USING (production_unit_id)
    WHERE CASE pu.code
              WHEN 'HRU-01' THEN e.type IN ('Furnace', 'Rolling Mill')
              WHEN 'DRI-01' THEN e.type IN ('Furnace', 'Compressor')
              WHEN 'SMU-01' THEN e.type IN ('Furnace', 'Other')
              ELSE e.type IN ('Furnace', 'Motor')
          END
),
base AS MATERIALIZED (
    SELECT h.timestamp, u.*,
           u.capacity * CASE
               WHEN u.code IN ('DRI-01', 'SMU-01') THEN 0.90 + RANDOM() * 0.07
               WHEN EXTRACT(HOUR FROM h.timestamp) BETWEEN 0 AND 5 THEN 0.58 + RANDOM() * 0.07
               WHEN EXTRACT(HOUR FROM h.timestamp) BETWEEN 6 AND 21 THEN 0.79 + RANDOM() * 0.16
               ELSE 0.67 + RANDOM() * 0.08
           END AS planned,
           EXISTS (SELECT 1 FROM critical_stop c
                   WHERE c.production_unit_id = u.production_unit_id AND c.type = 'Corrective'
                     AND c.start_time <= h.timestamp AND c.end_time > h.timestamp) AS corrective,
           EXISTS (SELECT 1 FROM critical_stop c
                   WHERE c.production_unit_id = u.production_unit_id AND c.type = 'Preventive'
                     AND c.start_time <= h.timestamp AND c.end_time > h.timestamp) AS preventive,
           RANDOM() AS r_maint, RANDOM() AS r_scrap,
           h.electricity_limit_kwh, h.natural_gas_limit_m3,
           1 + 0.003 * GREATEST(0, h.temperature_c - 20) AS elec_temp,
           1 + 0.004 * GREATEST(0, 15 - h.temperature_c) AS gas_temp
    FROM plant_hour h CROSS JOIN unit u
    ORDER BY h.timestamp, u.production_unit_id
),
wanted AS (
    SELECT b.*,
           CASE WHEN corrective THEN 0
                WHEN preventive THEN planned * (0.65 + r_maint * 0.15)
                ELSE LEAST(capacity, planned * (0.96 + r_maint * 0.07)) END AS qty
    FROM base b
),
need AS (
    SELECT w.*,
           elec_full * (0.12 + 0.76 * qty / capacity) / 0.88 * elec_temp AS elec_need,
           gas_full * (qty / capacity + 0.05) * gas_temp AS gas_need
    FROM wanted w
),
shared AS (          -- energy already taken by units with higher priority
    SELECT n.*,
           COALESCE(SUM(elec_need) OVER (PARTITION BY timestamp ORDER BY elec_priority
                    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) AS elec_before,
           COALESCE(SUM(gas_need) OVER (PARTITION BY timestamp ORDER BY gas_priority
                    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) AS gas_before
    FROM need n
),
possible AS (        -- highest output each energy source allows
    SELECT s.*,
           capacity * GREATEST(0, ((0.95 * electricity_limit_kwh - elec_before) / (elec_full * elec_temp) * 0.88 - 0.12) / 0.76) AS by_elec,
           CASE WHEN gas_full = 0 THEN capacity
                ELSE capacity * GREATEST(0, (0.95 * natural_gas_limit_m3 - gas_before) / (gas_full * gas_temp) - 0.05) END AS by_gas
    FROM shared s
),
result AS (
    SELECT p.*,
           LEAST(qty, by_elec, by_gas) AS limited,
           CASE WHEN LEAST(by_elec, by_gas) < qty
                THEN CASE WHEN by_elec <= by_gas THEN 'Electricity' ELSE 'Gas' END
                WHEN corrective OR preventive THEN 'Maintenance'
                ELSE 'Normal' END AS factor
    FROM possible p
),
final AS (           -- a unit below its minimum load has to stop
    SELECT r.*, CASE WHEN limited < min_load * capacity THEN 0 ELSE limited END AS produced
    FROM result r
)
INSERT INTO production_record
    (production_unit_id, product_id, timestamp, production_quantity,
     scrap_quantity, planned_quantity, limiting_factor)
SELECT production_unit_id, product_id, timestamp,
       ROUND(produced::numeric, 2),
       -- scrap rises when the line is disturbed; sponge iron has none
       CASE WHEN code = 'DRI-01' THEN 0
            ELSE ROUND((produced * (0.008 + r_scrap * 0.012)
                        * CASE WHEN factor = 'Normal' THEN 1 ELSE 2.5 END)::numeric, 2) END,
       ROUND(planned::numeric, 2),
       factor
FROM final
ORDER BY timestamp, production_unit_id;

-- EnergiTrack
-- Sample Data - Part 5: Material Consumption
-- PostgreSQL

-- =========================================================
-- Material Consumption
-- =========================================================

-- ---------------------------------------------------------

-- Hot Rolled Sheet
-- Steel Slab consumption
-- Approximately 1.03 tons of slab per ton of production

-- ---------------------------------------------------------

INSERT INTO material_consumption
(
production_record_id,
raw_material_id,
quantity
)
SELECT
production_record_id,
(SELECT raw_material_id FROM raw_material WHERE code = 'RM-SLAB') AS raw_material_id,
ROUND(
(
production_quantity
* (1.02 + RANDOM() * 0.04)
)::NUMERIC,
2
) AS quantity
FROM production_record
WHERE production_unit_id = (SELECT production_unit_id FROM production_unit WHERE code = 'HRU-01')
AND product_id = (SELECT product_id FROM product WHERE code = 'PRD-HR');

-- ---------------------------------------------------------

-- Galvanized Sheet
-- Hot Rolled Coil consumption

-- ---------------------------------------------------------

INSERT INTO material_consumption
(
production_record_id,
raw_material_id,
quantity
)
SELECT
production_record_id,
(SELECT raw_material_id FROM raw_material WHERE code = 'RM-HRC') AS raw_material_id,
ROUND(
(
production_quantity
* (1.01 + RANDOM() * 0.03)
)::NUMERIC,
2
) AS quantity
FROM production_record
WHERE production_unit_id = (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01')
AND product_id = (SELECT product_id FROM product WHERE code = 'PRD-GV');

-- ---------------------------------------------------------

-- Galvanized Sheet
-- Zinc consumption
-- Approximately 2% - 4% of production

-- ---------------------------------------------------------

INSERT INTO material_consumption
(
production_record_id,
raw_material_id,
quantity
)
SELECT
production_record_id,
(SELECT raw_material_id FROM raw_material WHERE code = 'RM-ZINC') AS raw_material_id,
ROUND(
(
production_quantity
* (0.02 + RANDOM() * 0.02)
)::NUMERIC,
2
) AS quantity
FROM production_record
WHERE production_unit_id = (SELECT production_unit_id FROM production_unit WHERE code = 'GLV-01')
AND product_id = (SELECT product_id FROM product WHERE code = 'PRD-GV');

-- ---------------------------------------------------------

-- Color-Coated Sheet
-- Hot Rolled Coil as base material

-- ---------------------------------------------------------

INSERT INTO material_consumption
(
production_record_id,
raw_material_id,
quantity
)
SELECT
production_record_id,
(SELECT raw_material_id FROM raw_material WHERE code = 'RM-HRC') AS raw_material_id,
ROUND(
(
production_quantity
* (1.01 + RANDOM() * 0.03)
)::NUMERIC,
2
) AS quantity
FROM production_record
WHERE production_unit_id = (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01')
AND product_id = (SELECT product_id FROM product WHERE code = 'PRD-CC');

-- ---------------------------------------------------------

-- Color-Coated Sheet
-- Paint consumption
-- Approximately 1% - 3% of production

-- ---------------------------------------------------------

INSERT INTO material_consumption
(
production_record_id,
raw_material_id,
quantity
)
SELECT
production_record_id,
(SELECT raw_material_id FROM raw_material WHERE code = 'RM-PAINT') AS raw_material_id,
ROUND(
(
production_quantity
* (0.01 + RANDOM() * 0.02)
)::NUMERIC,
2
) AS quantity
FROM production_record
WHERE production_unit_id = (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01')
AND product_id = (SELECT product_id FROM product WHERE code = 'PRD-CC');

-- ---------------------------------------------------------

-- Color-Coated Sheet
-- Protective Coating consumption
-- Approximately 0.5% - 1.5% of production

-- ---------------------------------------------------------

INSERT INTO material_consumption
(
production_record_id,
raw_material_id,
quantity
)
SELECT
production_record_id,
(SELECT raw_material_id FROM raw_material WHERE code = 'RM-PROTECT') AS raw_material_id,
ROUND(
(
production_quantity
* (0.005 + RANDOM() * 0.01)
)::NUMERIC,
2
) AS quantity
FROM production_record
WHERE production_unit_id = (SELECT production_unit_id FROM production_unit WHERE code = 'CCU-01')
AND product_id = (SELECT product_id FROM product WHERE code = 'PRD-CC');

-- =========================================================
-- Verification
-- =========================================================

SELECT COUNT(*) AS total_material_consumption_records
FROM material_consumption;

-- Check material consumption by material
SELECT
rm.name AS raw_material,
COUNT(mc.material_consumption_id) AS records,
ROUND(SUM(mc.quantity), 2) AS total_quantity
FROM material_consumption mc
JOIN raw_material rm
ON mc.raw_material_id = rm.raw_material_id
GROUP BY rm.raw_material_id, rm.name
ORDER BY rm.raw_material_id;

-- Upstream materials: pellet for sponge iron, sponge iron for slabs
INSERT INTO material_consumption (production_record_id, raw_material_id, quantity)
SELECT pr.production_record_id, rm.raw_material_id,
       ROUND((pr.production_quantity * (v.ratio + RANDOM() * 0.04))::numeric, 2)
FROM (VALUES ('DRI-01', 'RM-PELLET', 1.40), ('SMU-01', 'RM-DRI', 1.06)) AS v(unit_code, material_code, ratio)
JOIN production_unit pu ON pu.code = v.unit_code
JOIN production_record pr ON pr.production_unit_id = pu.production_unit_id
JOIN raw_material rm ON rm.code = v.material_code
ORDER BY pr.production_record_id;

-- EnergiTrack
-- Sample Data - Part 6: Energy Consumption
-- PostgreSQL
--
-- Consumption follows the unit's real production, its maintenance,
-- the temperature and a little measurement noise.

-- =========================================================
-- Daily efficiency of each unit: slow drift + wear since the
-- last preventive maintenance
-- =========================================================

CREATE TEMP TABLE unit_efficiency AS
WITH days AS MATERIALIZED (
    SELECT pu.production_unit_id, d::date AS day, RANDOM() - 0.5 AS shock
    FROM production_unit pu
    CROSS JOIN generate_series(TIMESTAMP '2024-01-01', TIMESTAMP '2025-12-31', INTERVAL '1 day') AS d
    ORDER BY pu.production_unit_id, d
),
drift AS (
    SELECT production_unit_id, day,
           AVG(shock) OVER (PARTITION BY production_unit_id ORDER BY day
                            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS drift
    FROM days
)
SELECT d.production_unit_id, d.day,
       1 + 0.06 * d.drift
         + LEAST(0.03, 0.0005 * (d.day - COALESCE((
               SELECT MAX(m.end_time)::date
               FROM maintenance m JOIN equipment e USING (equipment_id)
               WHERE e.production_unit_id = d.production_unit_id
                 AND m.type = 'Preventive' AND m.end_time < d.day
           ), DATE '2024-01-01'))) AS factor
FROM drift d;

-- =========================================================
-- Electricity: fixed share + share proportional to load
-- =========================================================

INSERT INTO energy_consumption (equipment_id, energy_source_id, timestamp, consumption_amount)
SELECT e.equipment_id,
       (SELECT energy_source_id FROM energy_source WHERE code = 'ELEC'),
       pr.timestamp,
       ROUND((e.rated_power
              * CASE WHEN m.equipment_id IS NOT NULL THEN 0.02
                     ELSE (0.12 + 0.76 * pr.production_quantity / pu.capacity)
                          * (1 + 0.003 * GREATEST(0, h.temperature_c - 20))
                          * eff.factor
                          * (0.98 + RANDOM() * 0.04) END)::numeric, 2)
FROM production_record pr
JOIN production_unit pu ON pu.production_unit_id = pr.production_unit_id
JOIN equipment e ON e.production_unit_id = pr.production_unit_id
JOIN plant_hour h ON h.timestamp = pr.timestamp
JOIN unit_efficiency eff ON eff.production_unit_id = pr.production_unit_id AND eff.day = pr.timestamp::date
LEFT JOIN LATERAL (
    SELECT mt.equipment_id FROM maintenance mt
    WHERE mt.equipment_id = e.equipment_id
      AND mt.start_time <= pr.timestamp AND mt.end_time > pr.timestamp
    LIMIT 1
) m ON TRUE
ORDER BY pr.timestamp, e.equipment_id;

-- =========================================================
-- Natural gas: only gas-fired equipment
-- =========================================================

INSERT INTO energy_consumption (equipment_id, energy_source_id, timestamp, consumption_amount)
SELECT e.equipment_id,
       (SELECT energy_source_id FROM energy_source WHERE code = 'GAS'),
       pr.timestamp,
       ROUND((e.gas_per_ton
              * (pr.production_quantity + 0.05 * pu.capacity)   -- keeping the furnace hot
              * (1 + 0.004 * GREATEST(0, 15 - h.temperature_c))
              * eff.factor
              * (0.98 + RANDOM() * 0.04))::numeric, 2)
FROM production_record pr
JOIN production_unit pu ON pu.production_unit_id = pr.production_unit_id
JOIN equipment e ON e.production_unit_id = pr.production_unit_id AND e.gas_per_ton > 0
JOIN plant_hour h ON h.timestamp = pr.timestamp
JOIN unit_efficiency eff ON eff.production_unit_id = pr.production_unit_id AND eff.day = pr.timestamp::date
ORDER BY pr.timestamp, e.equipment_id;

-- =========================================================
-- Verification
-- =========================================================

SELECT
es.name AS energy_source,
COUNT(ec.energy_consumption_id) AS record_count,
ROUND(SUM(ec.consumption_amount), 2) AS total_consumption
FROM energy_consumption ec
JOIN energy_source es
ON ec.energy_source_id = es.energy_source_id
GROUP BY es.energy_source_id, es.name
ORDER BY es.energy_source_id;

-- =========================================================
-- Consumption by Equipment
-- =========================================================

SELECT
e.name AS equipment,
es.name AS energy_source,
COUNT(ec.energy_consumption_id) AS record_count,
ROUND(SUM(ec.consumption_amount), 2) AS total_consumption
FROM energy_consumption ec
JOIN equipment e
ON ec.equipment_id = e.equipment_id
JOIN energy_source es
ON ec.energy_source_id = es.energy_source_id
GROUP BY
e.equipment_id,
e.name,
es.energy_source_id,
es.name
ORDER BY
e.equipment_id,
es.energy_source_id;
