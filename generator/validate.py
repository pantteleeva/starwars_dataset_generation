import argparse
import csv
import os
import statistics
import sys
from collections import Counter

import yaml

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_OUT = os.path.join(ROOT, "data")
DEFAULT_SOURCE = os.path.join(ROOT, "data", "starwars.yaml")

CHECK_LAT = (59.5, 67.6)
CHECK_LON = (47.85, 64.15)
MIN_PER_SETTLEMENT = 100
MAX_DISTANCE_DEG = 0.5

OBJECTS = {
    "character": ("characters", "CH"),
    "starship": ("starships", "SH"),
    "transport": ("vehicles", "VH"),
    "artifact": ("artifacts", "AR"),
}

FOREIGN_KEYS = [
    ("settlement", "id_municipal_entity", "municipal_entity", False),
    ("character", "id_lightsaber_color", "lightsaber_color", True),
    ("character", "id_fraction", "fraction", False),
    ("character", "id_kind", "kind", False),
    ("character", "id_class", "character_class", False),
    ("character", "id_settlement", "settlement", False),
    ("starship", "id_class", "starship_class", False),
    ("starship", "id_fraction", "fraction", False),
    ("starship", "id_settlement", "settlement", False),
    ("starship", "id_manufacturer", "manufacturer", False),
    ("transport", "manufacturer", "manufacturer", False),
    ("transport", "id_class", "transport_class", False),
    ("transport", "id_settlement", "settlement", False),
    ("artifact", "id_era", "ers", False),
    ("artifact", "id_type", "artifact_type", False),
    ("artifact", "id_settlement", "settlement", False),
    ("weapon_character", "id_weapon", "weapon", False),
    ("weapon_character", "id_character", "character", False),
    ("weapon_transport", "id_weapon", "weapon", False),
    ("weapon_transport", "id_transport", "transport", False),
]


def read_table(out_dir, name):
    path = os.path.join(out_dir, "tables", f"{name}.csv")
    with open(path, encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def validate(out_dir, source_path, total):
    errors = []
    warnings = []
    with open(source_path, encoding="utf-8") as f:
        source = yaml.safe_load(f)
    bounds = source["metadata"]["bounds"]
    settlement_names = list(source["metadata"]["settlements"])

    names = [t for t in {fk[0] for fk in FOREIGN_KEYS} | {fk[2] for fk in FOREIGN_KEYS} | set(OBJECTS)]
    tables = {name: read_table(out_dir, name) for name in names}
    ids = {name: {row["id"] for row in rows} for name, rows in tables.items()}

    for name, rows in tables.items():
        if len(ids[name]) != len(rows):
            errors.append(f"{name}: повторяющиеся id")

    grand_total = sum(len(tables[k]) for k in OBJECTS)
    if grand_total != total:
        errors.append(f"Всего записей {grand_total}, ожидалось {total}")

    for table, column, ref, nullable in FOREIGN_KEYS:
        broken = 0
        empty = 0
        for row in tables[table]:
            value = row[column]
            if value == "":
                empty += 1
            elif value not in ids[ref]:
                broken += 1
        if broken:
            errors.append(f"FK {table}.{column} -> {ref}: {broken} битых ссылок")
        if empty and not nullable:
            errors.append(f"FK {table}.{column}: {empty} пустых значений при NOT NULL")

    settlements = {row["id"]: row for row in tables["settlement"]}
    municipalities = {row["id"]: row for row in tables["municipal_entity"]}
    centers = {row["id"]: (float(row["latitude"]), float(row["longitude"])) for row in settlements.values()}
    if sorted(r["name"] for r in settlements.values()) != sorted(settlement_names):
        errors.append("Список населённых пунктов не совпадает с metadata.settlements")
    for row in municipalities.values():
        if not float(row["min_latitude"]) < float(row["max_latitude"]):
            errors.append(f"Муниципальное образование {row['name']}: min_latitude >= max_latitude")
        if not float(row["min_longitude"]) < float(row["max_longitude"]):
            errors.append(f"Муниципальное образование {row['name']}: min_longitude >= max_longitude")
    for row in settlements.values():
        muni = municipalities.get(row["id_municipal_entity"])
        if muni is None:
            continue
        lat, lon = centers[row["id"]]
        if not (float(muni["min_latitude"]) <= lat <= float(muni["max_latitude"])
                and float(muni["min_longitude"]) <= lon <= float(muni["max_longitude"])):
            errors.append(f"Населённый пункт {row['name']} вне bbox своего муниципального образования")

    per_settlement = Counter()
    for kind, (section, prefix) in OBJECTS.items():
        rows = tables[kind]
        original = source[section]
        numbers = sorted(int(r["id"]) for r in rows)
        if numbers != list(range(1, len(rows) + 1)):
            errors.append(f"{kind}: id не образуют непрерывный ряд 1..{len(rows)}")
        by_id = {int(r["id"]): r for r in rows}
        for index, src in enumerate(original, 1):
            row = by_id.get(index)
            if row is None:
                errors.append(f"{kind}: потеряна исходная запись {src['id']}")
                continue
            if (
                row["name_rus"] != src["name"].strip()
                or row["name_origin"] != src["orig"].strip()
                or abs(float(row["latitude"]) - src["coords"][0]) > 1e-6
                or abs(float(row["longitude"]) - src["coords"][1]) > 1e-6
            ):
                errors.append(f"{kind}: исходная запись {src['id']} изменена")
        outside_strict = 0
        far = 0
        seen_names = set()
        for row in rows:
            number = int(row["id"])
            lat, lon = float(row["latitude"]), float(row["longitude"])
            if not (CHECK_LAT[0] <= lat <= CHECK_LAT[1] and CHECK_LON[0] <= lon <= CHECK_LON[1]):
                errors.append(f"{kind} id={number}: координаты ({lat}, {lon}) вне допустимых границ CHECK")
            inside = bounds["minlat"] <= lat <= bounds["maxlat"] and bounds["minlon"] <= lon <= bounds["maxlon"]
            if not inside:
                if number > len(original):
                    errors.append(f"{kind} id={number}: новая запись вне bounds ({lat}, {lon})")
                else:
                    outside_strict += 1
            center = centers.get(row["id_settlement"])
            if center and number > len(original):
                if abs(lat - center[0]) > MAX_DISTANCE_DEG or abs(lon - center[1]) > MAX_DISTANCE_DEG:
                    far += 1
            per_settlement[row["id_settlement"]] += 1
            if not row["name_rus"] or not row["name_origin"]:
                errors.append(f"{kind} id={number}: пустое название")
            if row["name_rus"] in seen_names:
                errors.append(f"{kind} id={number}: повторяющееся название {row['name_rus']}")
            seen_names.add(row["name_rus"])
            if "{" in row["description"] or "}" in row["description"]:
                errors.append(f"{kind} id={number}: в описании остались метки подстановки")
        if outside_strict:
            warnings.append(
                f"{kind}: {outside_strict} исходных записей лежат чуть за metadata.bounds (менять их нельзя)"
            )
        if far:
            errors.append(f"{kind}: {far} новых записей дальше {MAX_DISTANCE_DEG}° от своего населённого пункта")

    for sid, row in settlements.items():
        count = per_settlement[sid]
        if count < MIN_PER_SETTLEMENT:
            errors.append(f"Населённый пункт {row['name']}: {count} записей, нужно не менее {MIN_PER_SETTLEMENT}")

    for table, key in (("weapon_character", "id_character"), ("weapon_transport", "id_transport")):
        pairs = Counter((r["id_weapon"], r[key]) for r in tables[table])
        duplicates = sum(1 for v in pairs.values() if v > 1)
        if duplicates:
            errors.append(f"{table}: {duplicates} повторяющихся пар")

    counts = sorted(per_settlement.values())
    median = statistics.median(counts) if counts else 0
    warnings.append(
        f"Записей на населённый пункт: min {counts[0]}, медиана {median}, max {counts[-1]}"
        if counts
        else "Нет данных по населённым пунктам"
    )
    for kind in OBJECTS:
        warnings.append(f"{kind}: {len(tables[kind])} записей")
    return errors, warnings


def print_report(errors, warnings):
    for message in warnings:
        print(f"  [инфо] {message}")
    if errors:
        for message in errors[:50]:
            print(f"  [ОШИБКА] {message}")
        if len(errors) > 50:
            print(f"  ... и ещё {len(errors) - 50} ошибок")
        print(f"Валидация не пройдена: ошибок {len(errors)}")
    else:
        print("Валидация пройдена: координаты, внешние ключи, ID и распределение по НП в порядке")


def main():
    parser = argparse.ArgumentParser(description="Проверка сгенерированных CSV")
    parser.add_argument("--out", default=DEFAULT_OUT)
    parser.add_argument("--source", default=DEFAULT_SOURCE)
    parser.add_argument("--total", type=int, default=50000)
    args = parser.parse_args()
    errors, warnings = validate(args.out, args.source, args.total)
    print_report(errors, warnings)
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
