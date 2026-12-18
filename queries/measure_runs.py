import argparse
import csv
import json
import os
import re
import statistics
import sys

import psycopg2

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WARMUPS = 2
RUNS = 5
SETTINGS = [
    "shared_buffers",
    "work_mem",
    "maintenance_work_mem",
    "effective_cache_size",
    "max_connections",
    "random_page_cost",
    "max_parallel_workers_per_gather",
]


def queries_dir(root):
    for name in ("queries", "queties"):
        path = os.path.join(root, name)
        if os.path.isdir(path):
            return path
    sys.exit("Не найден каталог queries (или queties) рядом со скриптом")


def read_query(path):
    with open(path, encoding="utf-8") as f:
        lines = f.read().replace("\r\n", "\n").split("\n")
    body = [l for l in lines if not l.startswith('"') and not re.match(r"\s*EXPLAIN\b", l, re.I)]
    return "\n".join(body).strip().rstrip(";")


def connect(args, dbname):
    conn = psycopg2.connect(
        dbname=dbname, host=args.host, port=args.port, user=args.user, password=args.password
    )
    conn.autocommit = True
    return conn


def explain(conn, sql):
    with conn.cursor() as cur:
        cur.execute(f"EXPLAIN (ANALYZE, FORMAT JSON) {sql}")
        return cur.fetchone()[0]


def walk(node, nodes, indexes):
    nodes.append(node["Node Type"])
    if "Index Name" in node:
        indexes.add(node["Index Name"])
    for child in node.get("Plans", []):
        walk(child, nodes, indexes)


def save_plan(out_dir, name, plan):
    path = os.path.join(out_dir, "plans", name)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(plan, f, ensure_ascii=False, indent=1)
    return f"plans/{name}"


def measure(args, variant, dbname, qdir, out_dir, only):
    results = []
    folder = os.path.join(qdir, variant.lower())
    numbers = sorted(int(os.path.splitext(f)[0]) for f in os.listdir(folder) if f.endswith(".sql"))
    for number in numbers:
        if only and number not in only:
            continue
        sql = read_query(os.path.join(folder, f"{number}.sql"))
        conn = connect(args, dbname)
        rows = []
        plan = explain(conn, sql)
        rows.append(("cold", plan, f"{variant.lower()}_query_{number}_cold.json"))
        for _ in range(WARMUPS):
            explain(conn, sql)
        for run in range(1, RUNS + 1):
            rows.append((str(run), explain(conn, sql), f"{variant.lower()}_query_{number}_run_{run}.json"))
        conn.close()
        measurements = []
        for run, plan, name in rows:
            top = plan[0]["Plan"]
            measurements.append(
                {
                    "run": run,
                    "time_ms": plan[0]["Execution Time"],
                    "rows": top.get("Actual Rows", 0) * top.get("Actual Loops", 1),
                    "plan_file": save_plan(out_dir, name, plan),
                }
            )
        nodes, indexes = [], set()
        walk(rows[-1][1][0]["Plan"], nodes, indexes)
        timed = [m["time_ms"] for m in measurements[1:]]
        print(
            f"запрос {number} {variant}: строк {measurements[-1]['rows']}, "
            f"min {min(timed):.2f}, median {statistics.median(timed):.2f}, max {max(timed):.2f} мс, "
            f"cold {measurements[0]['time_ms']:.2f} мс, индексы: {', '.join(sorted(indexes)) or 'нет'}"
        )
        results.append(
            {"query_id": number, "variant": variant, "measurements": measurements,
             "nodes": list(dict.fromkeys(nodes)), "indexes": sorted(indexes)}
        )
    return results


def write_settings(args, out_dir):
    lines = []
    for label, dbname in (("GEO", args.geo_db), ("NOGEO", args.nogeo_db)):
        conn = connect(args, dbname)
        with conn.cursor() as cur:
            cur.execute("SELECT version()")
            lines.append(f"[{label}] {cur.fetchone()[0]}")
            if label == "GEO":
                cur.execute("SELECT postgis_full_version()")
                lines.append(f"[{label}] {cur.fetchone()[0]}")
            cur.execute("SELECT pg_size_pretty(pg_database_size(current_database()))")
            lines.append(f"[{label}] размер БД: {cur.fetchone()[0]}")
            cur.execute("SELECT name, setting, COALESCE(unit, '') FROM pg_settings WHERE name = ANY(%s) ORDER BY name", (SETTINGS,))
            for name, setting, unit in cur.fetchall():
                lines.append(f"[{label}] {name} = {setting}{unit}")
        conn.close()
    lines.append("Холодный запуск: первое выполнение запроса в новом соединении; кэш операционной системы и shared_buffers не сбрасывались.")
    lines.append(f"Прогрев: {WARMUPS} запуска, затем {RUNS} замеров; время — Execution Time из EXPLAIN ANALYZE.")
    with open(os.path.join(out_dir, "settings.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")


def write_csv(out_dir, results):
    with open(os.path.join(out_dir, "measurements.csv"), "w", encoding="utf-8-sig", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["query_id", "variant", "run", "time_ms", "rows", "plan_file"])
        for r in results:
            for m in r["measurements"]:
                writer.writerow([r["query_id"], r["variant"], m["run"], f"{m['time_ms']:.3f}", m["rows"], m["plan_file"]])
    with open(os.path.join(out_dir, "summary.csv"), "w", encoding="utf-8-sig", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["query_id", "variant", "rows", "cold_ms", "min_ms", "median_ms", "max_ms", "plan_nodes", "indexes"])
        for r in results:
            timed = [m["time_ms"] for m in r["measurements"][1:]]
            writer.writerow(
                [r["query_id"], r["variant"], r["measurements"][-1]["rows"], f"{r['measurements'][0]['time_ms']:.3f}",
                 f"{min(timed):.3f}", f"{statistics.median(timed):.3f}", f"{max(timed):.3f}",
                 " > ".join(r["nodes"]), "; ".join(r["indexes"])]
            )


def main():
    parser = argparse.ArgumentParser(description="Замеры запросов GEO и NOGEO: cold, 2 прогрева, 5 замеров")
    parser.add_argument("--host", default=os.environ.get("PGHOST", "127.0.0.1"))
    parser.add_argument("--port", default=os.environ.get("PGPORT", "5432"))
    parser.add_argument("--user", default=os.environ.get("PGUSER", "postgres"))
    parser.add_argument("--password", default=os.environ.get("PGPASSWORD", ""))
    parser.add_argument("--geo-db", default="dataset_geo")
    parser.add_argument("--nogeo-db", default="dataset_nogeo")
    parser.add_argument("--only", type=int, nargs="*", default=None)
    args = parser.parse_args()
    qdir = queries_dir(ROOT)
    out_dir = os.path.join(ROOT, "results")
    os.makedirs(os.path.join(out_dir, "plans"), exist_ok=True)
    write_settings(args, out_dir)
    results = measure(args, "GEO", args.geo_db, qdir, out_dir, args.only)
    results += measure(args, "NOGEO", args.nogeo_db, qdir, out_dir, args.only)
    write_csv(out_dir, results)
    print(f"Готово: {os.path.join(out_dir, 'measurements.csv')}")


if __name__ == "__main__":
    main()
