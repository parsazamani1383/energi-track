# EnergiTrack

A PostgreSQL database and simulator for studying **energy shortages (electricity and gas imbalance) in an integrated steel plant**, inspired by Mobarakeh Steel.

> All data is synthetic. Process figures are modelling assumptions informed by public information; this is not data from Mobarakeh Steel or any company.

## Model

    DRI -> EAF + casting -> Hot strip mill -> Cold rolling and coating

    weather -> electricity/gas limits --+
    maintenance ------------------------+-> hourly production -> energy use
    feedstock stock --------------------+

| Table | Content |
|---|---|
| `production_unit` | capacity, minimum load, energy intensity |
| `equipment` | share of unit capacity lost when down |
| `maintenance` | preventive and corrective stops |
| `plant_hour` | temperature, electricity limit, gas limit |
| `unit_operation` | planned and actual production, energy use, limiting factor |
| `energy_tariff` | fictional quarterly prices |

## Run

    python3 scripts/generate_data.py          # writes data/*.csv (2023-2025, hourly)
    createdb energitrack
    psql -d energitrack -v ON_ERROR_STOP=1 -f scripts/load.sql

The same seed gives the same data.

## Machine learning

Extract the dataset from psql:

    \copy (SELECT * FROM vw_ml_dataset ORDER BY ts, unit_code) TO 'ml_dataset.csv' CSV HEADER

- **Targets:** `production_ton` (achievable production), `elec_mwh`, `gas_km3`.
- **Inputs:** `unit_code`, time, temperature, energy limits, `planned_ton`, `maintenance_impact`, `input_stock_ton`.
- **Never use as inputs:** `limiting_factor` or any other target (leakage).
- **Split by time:** train on 2023-2024, test on 2025.

## Limitations

- The model can only learn the rules written in `generate_data.py`, so high scores do not show it would work on a real plant.
- `maintenance_impact` includes unplanned failures and the energy limits are the actual ones. For day-ahead forecasting, replace both with what would be known in advance.
