-- Run from the repository root: psql -d energitrack -v ON_ERROR_STOP=1 -f scripts/load.sql
\i database/schema.sql
\copy production_unit FROM 'data/production_unit.csv' WITH (FORMAT csv)
\copy equipment FROM 'data/equipment.csv' WITH (FORMAT csv)
\copy maintenance FROM 'data/maintenance.csv' WITH (FORMAT csv)
\copy plant_hour FROM 'data/plant_hour.csv' WITH (FORMAT csv)
\copy unit_operation FROM 'data/unit_operation.csv' WITH (FORMAT csv)
\copy energy_tariff FROM 'data/energy_tariff.csv' WITH (FORMAT csv)
\i database/views.sql
