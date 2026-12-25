-- EnergiTrack v2: steel plant energy-shortage simulator (PostgreSQL)
-- Units: ton, MWh (= average MW over one hour), thousand Nm3 of gas (km3).

CREATE TABLE production_unit (
    unit_id        INT PRIMARY KEY,
    code           VARCHAR(10) UNIQUE NOT NULL,
    name           VARCHAR(60) NOT NULL,
    capacity_tph   NUMERIC(8,2) NOT NULL CHECK (capacity_tph > 0),
    min_load       NUMERIC(4,2) NOT NULL CHECK (min_load BETWEEN 0 AND 1),
    elec_kwh_per_t NUMERIC(8,2) NOT NULL,
    gas_m3_per_t   NUMERIC(8,2) NOT NULL
);

CREATE TABLE equipment (
    equipment_id    INT PRIMARY KEY,
    unit_id         INT NOT NULL REFERENCES production_unit,
    code            VARCHAR(20) UNIQUE NOT NULL,
    name            VARCHAR(60) NOT NULL,
    capacity_impact NUMERIC(4,2) NOT NULL CHECK (capacity_impact BETWEEN 0 AND 1)
);

CREATE TABLE maintenance (
    maintenance_id INT PRIMARY KEY,
    equipment_id   INT NOT NULL REFERENCES equipment,
    start_time     TIMESTAMP NOT NULL,
    end_time       TIMESTAMP NOT NULL CHECK (end_time > start_time),
    type           VARCHAR(20) NOT NULL CHECK (type IN ('Preventive','Corrective'))
);

-- Weather and the energy the plant is allowed to draw in each hour.
CREATE TABLE plant_hour (
    ts             TIMESTAMP PRIMARY KEY,
    temperature_c  NUMERIC(5,1) NOT NULL,
    elec_limit_mw  NUMERIC(8,1) NOT NULL CHECK (elec_limit_mw >= 0),
    gas_limit_km3  NUMERIC(8,1) NOT NULL CHECK (gas_limit_km3 >= 0)
);

CREATE TABLE unit_operation (
    ts              TIMESTAMP NOT NULL REFERENCES plant_hour,
    unit_id         INT NOT NULL REFERENCES production_unit,
    planned_ton     NUMERIC(10,2) NOT NULL CHECK (planned_ton >= 0),
    production_ton  NUMERIC(10,2) NOT NULL CHECK (production_ton >= 0),
    elec_mwh        NUMERIC(10,2) NOT NULL CHECK (elec_mwh >= 0),
    gas_km3         NUMERIC(10,3) NOT NULL CHECK (gas_km3 >= 0),
    input_stock_ton NUMERIC(12,2),          -- feedstock at start of hour (NULL for DRI)
    limiting_factor VARCHAR(20) NOT NULL
        CHECK (limiting_factor IN ('none','electricity','gas','maintenance','feedstock')),
    PRIMARY KEY (ts, unit_id)
);

CREATE TABLE energy_tariff (
    source     VARCHAR(4) NOT NULL CHECK (source IN ('ELEC','GAS')),
    start_date DATE NOT NULL,
    end_date   DATE NOT NULL CHECK (end_date >= start_date),
    price      NUMERIC(10,4) NOT NULL,      -- fictional: per kWh or per m3
    PRIMARY KEY (source, start_date)
);
