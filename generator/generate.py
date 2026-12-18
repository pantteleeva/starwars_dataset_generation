import argparse
import csv
import os
import random
import statistics
import sys
from collections import Counter, OrderedDict

import yaml

import pools as pools_module
import validate as validator
from gigaChat_client import GigaChatClient

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_SOURCE = os.path.join(ROOT, "data", "starwars.yaml")
DEFAULT_OUT = os.path.join(ROOT, "data")
DEFAULT_SEED = 42
DEFAULT_TOTAL = 50000
MIN_PER_SETTLEMENT = 100
SIGMA_RANGE = (0.03, 0.08)
PLACEHOLDER_MARGIN = 0.25

SECTIONS = OrderedDict(
    [("character", "characters"), ("starship", "starships"), ("transport", "vehicles"), ("artifact", "artifacts")]
)
PREFIX = {"character": "CH", "starship": "SH", "transport": "VH", "artifact": "AR"}

DICTIONARY_TABLES = [
    "fraction",
    "kind",
    "character_class",
    "starship_class",
    "transport_class",
    "manufacturer",
    "ers",
    "artifact_type",
    "weapon",
    "lightsaber_color",
]
EXTENSIONS = {
    "fraction": "ext_faction",
    "kind": "ext_kind",
    "character_class": "ext_character_class",
    "starship_class": "ext_starship_class",
    "transport_class": "ext_transport_class",
    "manufacturer": "ext_manufacturer",
    "weapon": "ext_weapon",
    "artifact_type": "ext_artifact_type",
}

TABLE_COLUMNS = {
    "municipal_entity": ["id", "name", "max_latitude", "min_latitude", "max_longitude", "min_longitude"],
    "settlement": ["id", "name", "latitude", "longitude", "id_municipal_entity"],
    "character": [
        "id", "name_origin", "name_rus", "description", "latitude", "longitude", "image_url",
        "id_lightsaber_color", "id_fraction", "id_kind", "id_class", "id_settlement",
    ],
    "starship": [
        "id", "name_origin", "name_rus", "description", "latitude", "longitude", "image_url",
        "max_crew", "min_crew", "id_class", "id_fraction", "id_settlement", "id_manufacturer", "length",
    ],
    "transport": [
        "id", "name_origin", "name_rus", "description", "latitude", "longitude", "image_url",
        "crew", "manufacturer", "id_class", "id_settlement",
    ],
    "artifact": [
        "id", "name_origin", "name_rus", "description", "latitude", "longitude", "image_url",
        "owner", "crystal", "material", "id_era", "id_type", "id_settlement",
    ],
    "weapon_character": ["id", "id_weapon", "id_character"],
    "weapon_transport": ["id", "id_weapon", "id_transport"],
}

RECORD_COLUMNS = [
    "type", "code", "id", "is_original", "name_rus", "name_origin", "description", "latitude", "longitude",
    "image_url", "settlement", "faction", "kind", "class", "manufacturer", "saber_color", "crew_min",
    "crew_max", "length", "owner", "era", "artifact_type", "crystal", "material", "weapons",
]


class Dictionary:
    def __init__(self):
        self.ids = OrderedDict()
        self.lowered = set()
        self.usage = Counter()
        self.frozen_names = []
        self.frozen_weights = []

    def add(self, name, original=False):
        name = name.strip()
        if name not in self.ids and (original or name.lower() not in self.lowered):
            self.ids[name] = len(self.ids) + 1
            self.lowered.add(name.lower())
        if original:
            self.usage[name] += 1
        return self.ids.get(name)

    def freeze(self):
        self.frozen_names = list(self.ids)
        self.frozen_weights = [self.usage[n] + 1 for n in self.frozen_names]

    def pick(self, rng):
        return rng.choices(self.frozen_names, weights=self.frozen_weights)[0]

    def pick_used(self, rng):
        names = [n for n in self.ids if self.usage[n] > 0]
        return rng.choices(names, weights=[self.usage[n] for n in names])[0]


class NameFactory:
    def __init__(self):
        self.used = set()
        self.counter = {}

    def reserve(self, ru):
        self.used.add(ru)

    def unique(self, ru, en):
        if ru not in self.used:
            self.used.add(ru)
            return ru, en
        n = self.counter.get(ru, 2)
        while f"{ru}-{n}" in self.used:
            n += 1
        self.counter[ru] = n + 1
        self.used.add(f"{ru}-{n}")
        return f"{ru}-{n}", f"{en}-{n}"


def parse_crew(value):
    if isinstance(value, str) and "-" in value:
        low, high = value.split("-", 1)
        return int(low), int(high)
    number = int(value)
    return number, number


def weapon_list(value):
    if value is None:
        return []
    value = str(value).strip()
    return [] if not value or value.lower() == "нет" else [value]


def code_of(kind, number):
    return f"SW-{PREFIX[kind]}-{number:03d}"


def load_source(path):
    with open(path, encoding="utf-8") as f:
        return yaml.safe_load(f)


def load_originals(source, dicts):
    originals = OrderedDict((kind, []) for kind in SECTIONS)
    for kind, section in SECTIONS.items():
        for index, row in enumerate(source[section], 1):
            number = int(row["id"].split("-")[-1])
            if number != index or row["id"] != code_of(kind, number):
                raise ValueError(f"Нарушена нумерация исходных ID: {row['id']}")
            props = row.get("props") or {}
            rec = {
                "type": kind,
                "id": number,
                "original": True,
                "name_rus": row["name"].strip(),
                "name_origin": row["orig"].strip(),
                "description": (row.get("desc") or "").strip(),
                "latitude": round(float(row["coords"][0]), 6),
                "longitude": round(float(row["coords"][1]), 6),
                "image_url": row.get("img") or "",
                "settlement": row["place"].strip(),
                "faction": None, "kind": None, "class": None, "manufacturer": None, "saber": None,
                "crew_min": None, "crew_max": None, "length": None, "owner": None, "era": None,
                "artifact_type": None, "crystal": None, "material": None, "weapons": [],
            }
            if kind == "character":
                rec["faction"] = props["faction"]
                rec["kind"] = props["species"]
                rec["class"] = props["class"]
                rec["saber"] = props.get("saber")
                rec["weapons"] = weapon_list(props.get("weapon"))
                dicts["fraction"].add(rec["faction"], True)
                dicts["kind"].add(rec["kind"], True)
                dicts["character_class"].add(rec["class"], True)
                if rec["saber"]:
                    dicts["lightsaber_color"].add(rec["saber"], True)
            elif kind == "starship":
                rec["faction"] = props["faction"]
                rec["class"] = props["class"]
                rec["manufacturer"] = props["manufacturer"]
                rec["crew_min"], rec["crew_max"] = parse_crew(props["crew"])
                rec["length"] = round(float(props["length_m"]), 2)
                dicts["fraction"].add(rec["faction"], True)
                dicts["starship_class"].add(rec["class"], True)
                dicts["manufacturer"].add(rec["manufacturer"], True)
            elif kind == "transport":
                rec["class"] = props["class"]
                rec["manufacturer"] = props["manufacturer"]
                rec["crew_min"] = rec["crew_max"] = int(props["crew"])
                rec["weapons"] = weapon_list(props.get("weapon"))
                dicts["transport_class"].add(rec["class"], True)
                dicts["manufacturer"].add(rec["manufacturer"], True)
            else:
                rec["artifact_type"] = props["type"]
                rec["owner"] = props["owner"]
                rec["era"] = props["era"]
                rec["crystal"] = props.get("crystal")
                rec["material"] = props.get("material")
                dicts["artifact_type"].add(rec["artifact_type"], True)
                dicts["ers"].add(rec["era"], True)
            for weapon in rec["weapons"]:
                dicts["weapon"].add(weapon, True)
            originals[kind].append(rec)
    return originals


def read_municipalities(path):
    with open(path, encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def build_municipalities(out_dir, settlements, centers):
    path = os.path.join(out_dir, "municipalities.csv")
    if os.path.exists(path):
        rows = read_municipalities(path)
        result = []
        owner = {}
        for row in rows:
            result.append(
                {
                    "name": row["name"],
                    "min_latitude": float(row["min_latitude"]),
                    "max_latitude": float(row["max_latitude"]),
                    "min_longitude": float(row["min_longitude"]),
                    "max_longitude": float(row["max_longitude"]),
                }
            )
            for place in row["settlements"].split(";"):
                owner[place.strip()] = row["name"]
        missing = [s for s in settlements if s not in owner]
        if missing:
            raise ValueError(f"В municipalities.csv не указаны населённые пункты: {', '.join(missing)}")
        return result, owner, "municipalities.csv"
    result = []
    owner = {}
    for name in settlements:
        lat, lon = centers[name]
        title = f"МО {name}"
        result.append(
            {
                "name": title,
                "min_latitude": round(lat - PLACEHOLDER_MARGIN, 6),
                "max_latitude": round(lat + PLACEHOLDER_MARGIN, 6),
                "min_longitude": round(lon - PLACEHOLDER_MARGIN, 6),
                "max_longitude": round(lon + PLACEHOLDER_MARGIN, 6),
            }
        )
        owner[name] = title
    return result, owner, "placeholder"


def allocate(total, weights, floor):
    count = len(weights)
    spare = total - floor * count
    weight_sum = sum(weights)
    raw = [spare * w / weight_sum for w in weights]
    base = [floor + int(x) for x in raw]
    rest = total - sum(base)
    order = sorted(range(count), key=lambda i: raw[i] - int(raw[i]), reverse=True)
    for i in order[:rest]:
        base[i] += 1
    return base


def jitter(rng, center, sigma, bounds):
    for _ in range(2000):
        lat = rng.gauss(center[0], sigma)
        lon = rng.gauss(center[1], sigma)
        if bounds["minlat"] <= lat <= bounds["maxlat"] and bounds["minlon"] <= lon <= bounds["maxlon"]:
            return round(lat, 6), round(lon, 6)
    raise RuntimeError(f"Не удалось подобрать координаты внутри bounds около {center}")


class Context:
    def __init__(self, rng, pools, dicts, originals, centers, sigmas, bounds, settlement_names):
        self.rng = rng
        self.pools = pools
        self.dicts = dicts
        self.centers = centers
        self.sigmas = sigmas
        self.bounds = bounds
        self.settlement_names = settlement_names
        self.names = {kind: NameFactory() for kind in SECTIONS}
        for kind, rows in originals.items():
            for rec in rows:
                self.names[kind].reserve(rec["name_rus"])
        self.ship_stats = {}
        self.transport_stats = {}
        for rec in originals["starship"]:
            self.ship_stats.setdefault(rec["class"], []).append((rec["length"], rec["crew_min"], rec["crew_max"]))
        for rec in originals["transport"]:
            self.transport_stats.setdefault(rec["class"], []).append((rec["crew_min"],))
        self.all_ship_stats = [s for v in self.ship_stats.values() for s in v]
        self.all_transport_stats = [s for v in self.transport_stats.values() for s in v]
        self.saber_rate = self.rate_by_class(originals["character"], lambda r: bool(r["saber"]))
        self.char_weapon_rate = self.share(originals["character"], lambda r: bool(r["weapons"]))
        self.vehicle_weapon_rate = self.share(originals["transport"], lambda r: bool(r["weapons"]))
        self.crystal_rate = self.rate_by_type(originals["artifact"], "crystal")
        self.material_rate = self.rate_by_type(originals["artifact"], "material")
        self.crystals = [r["crystal"] for r in originals["artifact"] if r["crystal"]]
        self.materials = [r["material"] for r in originals["artifact"] if r["material"]]
        self.character_names = [r["name_rus"] for r in originals["character"]]

    @staticmethod
    def share(rows, predicate):
        return sum(1 for r in rows if predicate(r)) / len(rows)

    @staticmethod
    def rate_by_class(rows, predicate):
        totals, hits = Counter(), Counter()
        for r in rows:
            totals[r["class"]] += 1
            hits[r["class"]] += 1 if predicate(r) else 0
        return {k: hits[k] / totals[k] for k in totals}

    @staticmethod
    def rate_by_type(rows, field):
        totals, hits = Counter(), Counter()
        for r in rows:
            totals[r["artifact_type"]] += 1
            hits[r["artifact_type"]] += 1 if r[field] else 0
        return {k: hits[k] / totals[k] for k in totals}

    def coords(self, settlement):
        return jitter(self.rng, self.centers[settlement], self.sigmas[settlement], self.bounds)

    def describe(self, pool_keys, settlement, faction=None):
        text = " ".join(self.rng.choice(self.pools[key]) for key in pool_keys)
        text = text.replace("{place}", settlement)
        if faction:
            text = text.replace("{faction}", faction)
        return text

    def pick_weapons(self, rate):
        if self.rng.random() >= rate:
            return []
        weapons = [self.dicts["weapon"].pick(self.rng)]
        if self.rng.random() < 0.12:
            extra = self.dicts["weapon"].pick(self.rng)
            if extra not in weapons:
                weapons.append(extra)
        return weapons

    def base_record(self, kind, number, settlement):
        lat, lon = self.coords(settlement)
        return {
            "type": kind, "id": number, "original": False, "image_url": "", "settlement": settlement,
            "latitude": lat, "longitude": lon,
            "faction": None, "kind": None, "class": None, "manufacturer": None, "saber": None,
            "crew_min": None, "crew_max": None, "length": None, "owner": None, "era": None,
            "artifact_type": None, "crystal": None, "material": None, "weapons": [],
        }


def make_character(ctx, number, settlement):
    rng = ctx.rng
    rec = ctx.base_record("character", number, settlement)
    given = rng.choice(ctx.pools["char_given"])
    family = rng.choice(ctx.pools["char_family"])
    rec["name_rus"], rec["name_origin"] = ctx.names["character"].unique(
        f"{given['ru']} {family['ru']}", f"{given['en']} {family['en']}"
    )
    rec["faction"] = ctx.dicts["fraction"].pick(rng)
    rec["kind"] = ctx.dicts["kind"].pick(rng)
    rec["class"] = ctx.dicts["character_class"].pick(rng)
    if rng.random() < ctx.saber_rate.get(rec["class"], 0.0):
        rec["saber"] = ctx.dicts["lightsaber_color"].pick_used(rng)
    rec["weapons"] = ctx.pick_weapons(ctx.char_weapon_rate)
    rec["description"] = ctx.describe(
        ["desc_char_bio", "desc_char_skill", "desc_char_place"], settlement, rec["faction"]
    )
    ctx.character_names.append(rec["name_rus"])
    return rec


def make_starship(ctx, number, settlement):
    rng = ctx.rng
    rec = ctx.base_record("starship", number, settlement)
    base = rng.choice(ctx.pools["ship_name"])
    rec["name_rus"], rec["name_origin"] = ctx.names["starship"].unique(base["ru"], base["en"])
    rec["faction"] = ctx.dicts["fraction"].pick(rng)
    rec["class"] = ctx.dicts["starship_class"].pick(rng)
    rec["manufacturer"] = ctx.dicts["manufacturer"].pick(rng)
    length, crew_min, crew_max = rng.choice(ctx.ship_stats.get(rec["class"], ctx.all_ship_stats))
    scale = rng.uniform(0.85, 1.15)
    rec["length"] = max(0.5, round(length * scale, 2))
    rec["crew_min"] = int(round(crew_min * scale))
    rec["crew_max"] = max(rec["crew_min"], int(round(crew_max * scale)))
    rec["description"] = ctx.describe(
        ["desc_ship_role", "desc_ship_feature", "desc_ship_place"], settlement, rec["faction"]
    )
    return rec


def make_transport(ctx, number, settlement):
    rng = ctx.rng
    rec = ctx.base_record("transport", number, settlement)
    base = rng.choice(ctx.pools["vehicle_name"])
    rec["name_rus"], rec["name_origin"] = ctx.names["transport"].unique(base["ru"], base["en"])
    rec["class"] = ctx.dicts["transport_class"].pick(rng)
    rec["manufacturer"] = ctx.dicts["manufacturer"].pick(rng)
    (crew,) = rng.choice(ctx.transport_stats.get(rec["class"], ctx.all_transport_stats))
    rec["crew_min"] = rec["crew_max"] = int(round(crew * rng.uniform(0.85, 1.15)))
    rec["weapons"] = ctx.pick_weapons(ctx.vehicle_weapon_rate)
    rec["description"] = ctx.describe(["desc_vehicle_role", "desc_vehicle_place"], settlement)
    return rec


def make_artifact(ctx, number, settlement):
    rng = ctx.rng
    rec = ctx.base_record("artifact", number, settlement)
    base = rng.choice(ctx.pools["artifact_name"])
    rec["name_rus"], rec["name_origin"] = ctx.names["artifact"].unique(base["ru"], base["en"])
    rec["artifact_type"] = ctx.dicts["artifact_type"].pick(rng)
    rec["era"] = ctx.dicts["ers"].pick(rng)
    if rng.random() < 0.6:
        rec["owner"] = rng.choice(ctx.character_names)
    else:
        rec["owner"] = ctx.dicts["fraction"].pick(rng)
    if rng.random() < ctx.crystal_rate.get(rec["artifact_type"], 0.0):
        rec["crystal"] = rng.choice(ctx.crystals)
    if rng.random() < ctx.material_rate.get(rec["artifact_type"], 0.0):
        rec["material"] = rng.choice(ctx.materials)
    rec["description"] = ctx.describe(
        ["desc_artifact_origin", "desc_artifact_power", "desc_artifact_place"], settlement
    )
    return rec


MAKERS = {
    "character": make_character,
    "starship": make_starship,
    "transport": make_transport,
    "artifact": make_artifact,
}


def plan_generation(rng, originals, settlement_names, total):
    original_by_place = Counter(rec["settlement"] for rows in originals.values() for rec in rows)
    weights = [rng.lognormvariate(0, 0.6) for _ in settlement_names]
    per_place = allocate(total, weights, MIN_PER_SETTLEMENT)
    slots = []
    for name, wanted in zip(settlement_names, per_place):
        extra = wanted - original_by_place[name]
        if extra < 0:
            raise ValueError(f"В {name} исходных записей больше плановых: {wanted}")
        slots.extend([name] * extra)
    rng.shuffle(slots)
    original_counts = [len(originals[k]) for k in SECTIONS]
    type_totals = allocate(total, original_counts, 0)
    plan = {}
    cursor = 0
    for kind, type_total in zip(SECTIONS, type_totals):
        need = type_total - len(originals[kind])
        if need < 0:
            raise ValueError(f"Для типа {kind} плановое число меньше числа исходных записей")
        plan[kind] = slots[cursor:cursor + need]
        cursor += need
    if cursor != len(slots):
        raise RuntimeError("Число слотов не совпало с числом новых записей")
    return plan


def cell(value):
    return "" if value is None else value


def write_csv(path, columns, rows):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(columns)
        for row in rows:
            writer.writerow([cell(v) for v in row])


def write_outputs(out_dir, municipalities, owner, settlement_names, centers, dicts, records):
    tables = os.path.join(out_dir, "tables")
    muni_ids = {m["name"]: i for i, m in enumerate(municipalities, 1)}
    settlement_ids = {name: i for i, name in enumerate(settlement_names, 1)}
    write_csv(
        os.path.join(tables, "municipal_entity.csv"),
        TABLE_COLUMNS["municipal_entity"],
        [
            [muni_ids[m["name"]], m["name"], m["max_latitude"], m["min_latitude"], m["max_longitude"], m["min_longitude"]]
            for m in municipalities
        ],
    )
    write_csv(
        os.path.join(tables, "settlement.csv"),
        TABLE_COLUMNS["settlement"],
        [
            [settlement_ids[n], n, round(centers[n][0], 6), round(centers[n][1], 6), muni_ids[owner[n]]]
            for n in settlement_names
        ],
    )
    reference_rows = [["municipal_entity", muni_ids[m["name"]], m["name"]] for m in municipalities]
    reference_rows += [["settlement", settlement_ids[n], n] for n in settlement_names]
    for table in DICTIONARY_TABLES:
        header = "name_color" if table == "lightsaber_color" else "name"
        write_csv(
            os.path.join(tables, f"{table}.csv"),
            ["id", header],
            [[i, n] for n, i in dicts[table].ids.items()],
        )
        reference_rows += [[table, i, n] for n, i in dicts[table].ids.items()]
    write_csv(os.path.join(out_dir, "reference.csv"), ["table", "id", "name"], reference_rows)

    rows = {kind: [] for kind in SECTIONS}
    weapon_rows = {"character": [], "transport": []}
    flat = []
    for kind in SECTIONS:
        for rec in records[kind]:
            sid = settlement_ids[rec["settlement"]]
            common = [
                rec["id"], rec["name_origin"], rec["name_rus"], rec["description"],
                rec["latitude"], rec["longitude"], rec["image_url"],
            ]
            if kind == "character":
                rows[kind].append(
                    common
                    + [
                        dicts["lightsaber_color"].ids[rec["saber"]] if rec["saber"] else None,
                        dicts["fraction"].ids[rec["faction"]],
                        dicts["kind"].ids[rec["kind"]],
                        dicts["character_class"].ids[rec["class"]],
                        sid,
                    ]
                )
            elif kind == "starship":
                rows[kind].append(
                    common
                    + [
                        rec["crew_max"], rec["crew_min"],
                        dicts["starship_class"].ids[rec["class"]],
                        dicts["fraction"].ids[rec["faction"]],
                        sid,
                        dicts["manufacturer"].ids[rec["manufacturer"]],
                        rec["length"],
                    ]
                )
            elif kind == "transport":
                rows[kind].append(
                    common
                    + [
                        rec["crew_min"],
                        dicts["manufacturer"].ids[rec["manufacturer"]],
                        dicts["transport_class"].ids[rec["class"]],
                        sid,
                    ]
                )
            else:
                rows[kind].append(
                    common
                    + [
                        rec["owner"], rec["crystal"], rec["material"],
                        dicts["ers"].ids[rec["era"]],
                        dicts["artifact_type"].ids[rec["artifact_type"]],
                        sid,
                    ]
                )
            if kind in weapon_rows:
                for weapon in rec["weapons"]:
                    weapon_rows[kind].append([dicts["weapon"].ids[weapon], rec["id"]])
            flat.append(
                [
                    kind, code_of(kind, rec["id"]), rec["id"], 1 if rec["original"] else 0,
                    rec["name_rus"], rec["name_origin"], rec["description"], rec["latitude"], rec["longitude"],
                    rec["image_url"], rec["settlement"], rec["faction"], rec["kind"], rec["class"],
                    rec["manufacturer"], rec["saber"], rec["crew_min"], rec["crew_max"], rec["length"],
                    rec["owner"], rec["era"], rec["artifact_type"], rec["crystal"], rec["material"],
                    "; ".join(rec["weapons"]),
                ]
            )
        write_csv(os.path.join(tables, f"{kind}.csv"), TABLE_COLUMNS[kind], rows[kind])
    for kind, link_table in (("character", "weapon_character"), ("transport", "weapon_transport")):
        write_csv(
            os.path.join(tables, f"{link_table}.csv"),
            TABLE_COLUMNS[link_table],
            [[i, w, r] for i, (w, r) in enumerate(weapon_rows[kind], 1)],
        )
    write_csv(os.path.join(out_dir, "records.csv"), RECORD_COLUMNS, flat)


def main():
    parser = argparse.ArgumentParser(description="Генератор датасета «Звёздные войны» до 50 000 записей")
    parser.add_argument("--seed", type=int, default=DEFAULT_SEED)
    parser.add_argument("--total", type=int, default=DEFAULT_TOTAL)
    parser.add_argument("--source", default=DEFAULT_SOURCE)
    parser.add_argument("--out", default=DEFAULT_OUT)
    args = parser.parse_args()

    if not os.path.exists(args.source):
        sys.exit(f"Не найден исходный файл: {args.source}")
    source = load_source(args.source)
    bounds = source["metadata"]["bounds"]
    settlement_names = list(source["metadata"]["settlements"])

    dicts = {name: Dictionary() for name in DICTIONARY_TABLES}
    originals = load_originals(source, dicts)

    coords_by_place = {}
    for rows in originals.values():
        for rec in rows:
            coords_by_place.setdefault(rec["settlement"], []).append((rec["latitude"], rec["longitude"]))
    unknown = set(coords_by_place) - set(settlement_names)
    if unknown:
        sys.exit(f"Населённые пункты вне списка metadata.settlements: {sorted(unknown)}")
    centers = {
        name: (
            statistics.median(c[0] for c in coords_by_place[name]),
            statistics.median(c[1] for c in coords_by_place[name]),
        )
        for name in settlement_names
    }

    rng = random.Random(args.seed)
    sigmas = {name: rng.uniform(*SIGMA_RANGE) for name in settlement_names}

    pools_path = os.path.join(args.out, "pools.json")
    holder = {}

    def get_client():
        if "client" not in holder:
            holder["client"] = GigaChatClient()
        return holder["client"]

    print("Подготовка пулов текстов (GigaChat)")
    pool_data = pools_module.build_pools(pools_path, get_client)
    for table, pool_key in EXTENSIONS.items():
        for name in pool_data[pool_key]:
            dicts[table].add(name)
    for dictionary in dicts.values():
        dictionary.freeze()

    municipalities, owner, muni_source = build_municipalities(args.out, settlement_names, centers)
    plan = plan_generation(rng, originals, settlement_names, args.total)
    ctx = Context(rng, pool_data, dicts, originals, centers, sigmas, bounds, settlement_names)

    records = {}
    for kind in SECTIONS:
        rows = list(originals[kind])
        next_id = len(rows) + 1
        for settlement in plan[kind]:
            rows.append(MAKERS[kind](ctx, next_id, settlement))
            next_id += 1
        records[kind] = rows
        print(f"  {kind}: {len(rows)} (исходных {len(originals[kind])})")

    write_outputs(args.out, municipalities, owner, settlement_names, centers, dicts, records)
    print(f"Seed: {args.seed}. Муниципальные образования: {muni_source}. Файлы записаны в {args.out}")

    print("Валидация")
    errors, warnings = validator.validate(args.out, args.source, args.total)
    validator.print_report(errors, warnings)
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
