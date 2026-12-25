# EnergiTrack - Database Design

![ERD](erd.png)

Units: ton, MWh, thousand Nm3 of gas.

## Relationships
- `production_unit` 1-N `equipment`
- `equipment` 1-N `maintenance`
- `production_unit` 1-N `unit_operation`
- `plant_hour` 1-N `unit_operation`
- `energy_tariff` is joined by date range (no foreign key)

## Design decisions
- Energy is recorded per unit, not per equipment: shortage management decides how much each unit runs.
- Limits and temperature belong to the whole plant, so they are stored once per hour in `plant_hour`.
- Energy cost is derived from consumption and tariffs, not stored.
- `limiting_factor` records why a unit ran below capacity: electricity, gas, maintenance, feedstock or none.

## Simulation rules
- Scarce gas goes to steelmaking, cold rolling and hot rolling first; direct reduction takes the rest.
- Scarce electricity goes to rolling and reduction first; the arc furnace takes the rest.
- A unit stops if the available energy would put it below its minimum load.
- Energy use has a fixed share plus a share proportional to production, adjusted for temperature, wear and noise.
