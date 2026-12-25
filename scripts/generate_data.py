"""Generate the EnergiTrack synthetic dataset (standard library only).

Cause chain: weather/season -> energy limits -> (with maintenance and
feedstock) production -> energy consumption.
All process numbers are modelling assumptions, not plant data.
"""
import csv
import math
import random
from datetime import datetime, timedelta
from pathlib import Path

SEED = 1404
START, END = datetime(2023, 1, 1), datetime(2026, 1, 1)
OUT = Path(__file__).resolve().parent.parent / "data"

# id, code, name, capacity t/h, min load, kWh/t, m3/t, input ton per output ton
UNITS = [
    (1, "DRI", "Direct Reduction",           940, 0.55, 110, 290, None),
    (2, "EAF", "Steelmaking and Casting",    845, 0.35, 650,   3, 1.08),
    (3, "HSM", "Hot Strip Mill",             650, 0.40, 110,  45, 1.03),
    (4, "CRC", "Cold Rolling and Coating",   250, 0.40, 180,  35, 1.05),
]
EQUIPMENT = [  # unit, code, name, share of unit capacity lost while down
    (1, "DRI-REF", "Reformer", 0.35), (1, "DRI-CMP", "Process Gas Compressor", 0.25),
    (2, "EAF-FUR", "Arc Furnace", 0.25), (2, "EAF-CCM", "Continuous Caster", 0.30),
    (3, "HSM-RHF", "Reheating Furnace", 0.40), (3, "HSM-MIL", "Finishing Mill", 1.00),
    (4, "CRC-MIL", "Tandem Cold Mill", 0.70), (4, "CRC-LIN", "Coating Line", 0.30),
]
# Initial and maximum feedstock, tons (index = unit id)
STOCK0 = {2: 60000, 3: 80000, 4: 30000}
STOCK_MAX = {2: 150000, 3: 200000, 4: 80000}
# Who gets scarce energy first
ELEC_PRIORITY = [4, 3, 1, 2]   # the arc furnace takes what is left
GAS_PRIORITY = [2, 4, 3, 1]    # direct reduction takes what is left
FIXED_SHARE = 0.15             # energy used regardless of load

# Monthly mean temperature, Isfahan-like (deg C)
TEMP = [4, 7, 12, 17, 22, 28, 31, 29, 25, 18, 11, 6]
# Share of full-load electricity the grid allows, by month
ELEC_SUPPLY = [1.10, 1.10, 1.10, 1.05, 0.90, 0.72, 0.65, 0.68, 0.80, 1.00, 1.08, 1.10]


def hours():
    t = START
    while t < END:
        yield t
        t += timedelta(hours=1)


def make_maintenance(rng):
    rows = []
    for eq_id, (unit, code, _, _) in enumerate(EQUIPMENT, 1):
        # Preventive: about every 75 days, pulled towards the summer shortage
        t = START + timedelta(days=rng.uniform(5, 70))
        while t < END:
            start = t.replace(hour=6, minute=0, second=0, microsecond=0)
            long_stop = start.month in (6, 7, 8)
            dur = rng.randint(36, 96) if long_stop else rng.randint(8, 30)
            rows.append((eq_id, start, start + timedelta(hours=dur), "Preventive"))
            t += timedelta(days=rng.uniform(55, 95))
        # Corrective: random failures
        t = START + timedelta(days=rng.expovariate(1 / 80))
        while t < END:
            start = t.replace(minute=0, second=0, microsecond=0)
            rows.append((eq_id, start, start + timedelta(hours=rng.randint(3, 24)), "Corrective"))
            t += timedelta(days=rng.expovariate(1 / 80) + 3)
    rows.sort(key=lambda r: r[1])
    return [(i, *r) for i, r in enumerate(rows, 1)]


def full_load(unit, idx):
    return unit[3] * unit[idx] / 1000   # MWh or thousand m3 per hour


def main():
    rng = random.Random(SEED)
    OUT.mkdir(exist_ok=True)
    units = {u[0]: u for u in UNITS}
    maint = make_maintenance(rng)

    down = {}  # (hour, unit) -> (lost share, lost share that was planned)
    for _, eq_id, start, end, kind in maint:
        unit, _, _, impact = EQUIPMENT[eq_id - 1]
        t = start
        while t < end:
            total, planned = down.get((t, unit), (0, 0))
            down[(t, unit)] = (min(1, total + impact),
                               min(1, planned + (impact if kind == "Preventive" else 0)))
            t += timedelta(hours=1)

    elec_full = sum(full_load(u, 5) for u in UNITS)
    gas_full = sum(full_load(u, 6) for u in UNITS)
    stock = dict(STOCK0)
    last_service = {u: START for u in units}
    day_temp = day_elec = day_gas = 0.0
    noise = {u: 0.0 for u in units}
    plant_rows, op_rows = [], []

    for t in hours():
        if t.hour == 0:  # weather and supply shocks persist from day to day
            day_temp = 0.7 * day_temp + rng.gauss(0, 2.0)
            day_elec = 0.6 * day_elec + rng.gauss(0, 0.05)
            day_gas = 0.6 * day_gas + rng.gauss(0, 0.04)
        m = t.month - 1
        temp = TEMP[m] + day_temp + 6 * math.sin((t.hour - 9) / 24 * 2 * math.pi) + rng.gauss(0, 0.5)

        supply_e = ELEC_SUPPLY[m] + day_elec
        if supply_e < 1.05:  # shortage months: peak hours are worse, nights better
            supply_e += -0.10 if 12 <= t.hour <= 22 else 0.08
            supply_e -= 0.008 * max(0, temp - 30)
        if t.year == 2025:
            supply_e -= 0.04
        cold = max(0, 10 - temp)   # households take more gas when it is cold
        supply_g = 1.12 - 0.045 * cold + day_gas
        elec_limit = round(elec_full * min(1.15, max(0.30, supply_e)), 1)
        gas_limit = round(gas_full * min(1.15, max(0.30, supply_g)), 1)
        plant_rows.append((t, round(temp, 1), elec_limit, gas_limit))

        # 1) capacity left after maintenance and feedstock
        target, reason, plan, stock_before = {}, {}, {}, dict(stock)
        for uid, u in units.items():
            cap = u[3]
            lost, lost_planned = down.get((t, uid), (0, 0))
            plan[uid] = cap * 0.95 * (1 - lost_planned)
            rate = cap * 0.95 * (1 - lost) * rng.uniform(0.97, 1.03)
            why = "maintenance" if lost > 0 else "none"
            if u[7] is not None and stock[uid] / u[7] < rate:
                rate, why = stock[uid] / u[7], "feedstock"
            target[uid], reason[uid] = rate, why

        # 2) share out limited gas and electricity
        for limit, priority, idx, label, weather in (
                (gas_limit, GAS_PRIORITY, 6, "gas", 1 + 0.004 * max(0, 15 - temp)),
                (elec_limit, ELEC_PRIORITY, 5, "electricity", 1 + 0.003 * max(0, temp - 20))):
            left = limit
            for uid in priority:
                u = units[uid]
                full = full_load(u, idx) * weather
                need = full * (FIXED_SHARE + (1 - FIXED_SHARE) * target[uid] / u[3])
                if need > left:
                    load = max(0.0, (left / full - FIXED_SHARE) / (1 - FIXED_SHARE))
                    target[uid] = load * u[3] if load >= u[4] else 0.0
                    reason[uid] = label
                    need = full * (FIXED_SHARE + (1 - FIXED_SHARE) * target[uid] / u[3])
                left = max(0.0, left - need)

        # 3) consumption follows what was actually produced
        for uid, u in units.items():
            prod = max(0.0, target[uid])
            lost, lost_planned = down.get((t, uid), (0, 0))
            if lost_planned > 0:
                last_service[uid] = t
            wear = 1 + min(0.05, (t - last_service[uid]).days * 0.0004)
            noise[uid] = 0.8 * noise[uid] + rng.gauss(0, 0.008)
            share = FIXED_SHARE + (1 - FIXED_SHARE) * prod / u[3]
            elec = full_load(u, 5) * share * wear * (1 + 0.003 * max(0, temp - 20)) * (1 + noise[uid])
            gas = full_load(u, 6) * share * wear * (1 + 0.004 * max(0, 15 - temp)) * (1 + noise[uid])
            op_rows.append((t, uid, round(plan[uid], 2), round(prod, 2), round(elec, 2),
                            round(gas, 3),
                            "" if u[7] is None else round(stock_before[uid], 2), reason[uid]))

        # 4) move material down the chain
        for uid in (2, 3, 4):
            used = op_rows[-4 + uid - 1][3] * units[uid][7]
            made_upstream = op_rows[-4 + uid - 2][3]
            stock[uid] = max(0.0, stock[uid] + made_upstream - used)
        # part of slabs and hot coil is sold directly, as is any yard overflow
        for uid, rate in ((3, 0.10), (4, 0.55)):
            stock[uid] = max(0.0, stock[uid] - rate * op_rows[-4 + uid - 2][3])
        for uid in (2, 3, 4):
            stock[uid] = min(stock[uid], STOCK_MAX[uid])

    tariffs = []
    for source, base, step in (("ELEC", 0.085, 0.005), ("GAS", 0.32, 0.015)):
        q = 0
        for year in range(START.year, END.year):
            for a, b in (("01-01", "03-31"), ("04-01", "06-30"), ("07-01", "09-30"), ("10-01", "12-31")):
                tariffs.append((source, f"{year}-{a}", f"{year}-{b}", round(base + q * step, 4)))
                q += 1

    tables = {
        "production_unit": [u[:7] for u in UNITS],
        "equipment": [(i, *e) for i, e in enumerate(EQUIPMENT, 1)],
        "maintenance": maint,
        "plant_hour": plant_rows,
        "unit_operation": op_rows,
        "energy_tariff": tariffs,
    }
    for name, rows in tables.items():
        with open(OUT / f"{name}.csv", "w", newline="") as f:
            csv.writer(f).writerows(rows)
        print(f"{name:16} {len(rows):>7} rows")


if __name__ == "__main__":
    main()
