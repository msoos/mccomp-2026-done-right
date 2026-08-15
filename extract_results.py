#!/usr/bin/env python3
"""Extract MC2026 solver logs into an SQLite DB. Usage: ./extract_results.py [ROOT] [-o results.db]"""

import argparse
import os
import re
import sqlite3
import sys

SOL_RE = re.compile(
    r"^(?P<cpu>\d+(?:\.\d+)?)/(?P<wall>\d+(?:\.\d+)?)\t"
    r"c s (?P<kind>exact|approx) (?P<stype>.+?) (?P<val>\S+)\s*$"
)
RUN_RE = re.compile(r"^solver-(?P<solver_id>\d+)-(?P<stamp>\d+)$")

SCHEMA = """
CREATE TABLE IF NOT EXISTS results (
    id             INTEGER PRIMARY KEY,
    solver_type    TEXT    NOT NULL,
    solver_subtype TEXT,
    solver_name    TEXT,
    id_solver      INTEGER,
    solver_id      INTEGER NOT NULL,
    run_stamp      TEXT    NOT NULL,
    track          TEXT    NOT NULL,
    instance       TEXT    NOT NULL,
    solution_idx   INTEGER,
    cpu_time       REAL,
    wall_time      REAL,
    exactness      TEXT,
    solution_type  TEXT,
    solution       TEXT,
    timeout        INTEGER,
    memout         INTEGER,
    exit_status    INTEGER,
    max_vm_kib     INTEGER,
    log_path       TEXT    NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_res_lookup ON results(track, solver_type, instance);
CREATE INDEX IF NOT EXISTS idx_res_solver ON results(solver_type, solver_subtype);
CREATE INDEX IF NOT EXISTS idx_res_inst   ON results(instance);
"""

COLS = [
    "solver_type", "solver_subtype", "solver_name", "id_solver", "solver_id",
    "run_stamp", "track", "instance", "solution_idx", "cpu_time", "wall_time",
    "exactness", "solution_type", "solution", "timeout", "memout",
    "exit_status", "max_vm_kib", "log_path",
]


def parse_launcher(path):
    out: dict[str, object] = {"solver_subtype": None, "solver_name": None, "id_solver": None}
    try:
        with open(path, errors="replace") as f:
            for n, line in enumerate(f):
                if n > 60:
                    break
                line = line.rstrip("\n")
                if line.startswith("COMMAND LINE="):
                    cmd = line.split("=", 1)[1].strip()
                    if cmd:
                        out["solver_subtype"] = os.path.basename(cmd.split()[0])
                elif line.startswith("SOLVER NAME="):
                    out["solver_name"] = line.split("=", 1)[1].strip().rstrip("-").strip()
                elif line.startswith("IDSOLVER="):
                    try:
                        out["id_solver"] = int(line.split("=", 1)[1].strip())
                    except ValueError:
                        pass
    except OSError:
        pass
    return out


def parse_vars(path):
    out: dict[str, object] = {"timeout": None, "memout": None,
                              "exit_status": None, "max_vm_kib": None}
    keys = {"TIMEOUT": "timeout", "MEMOUT": "memout",
            "EXITSTATUS": "exit_status", "MAXVM": "max_vm_kib"}
    try:
        with open(path, errors="replace") as f:
            for line in f:
                if line.startswith("#") or "=" not in line:
                    continue
                k, v = line.strip().split("=", 1)
                if k not in keys:
                    continue
                if k in ("TIMEOUT", "MEMOUT"):
                    out[keys[k]] = 1 if v.strip().lower() == "true" else 0
                else:
                    try:
                        out[keys[k]] = int(v)
                    except ValueError:
                        pass
    except OSError:
        pass
    return out


def parse_solutions(path):
    sols = []
    with open(path, errors="replace") as f:
        for line in f:
            if "c s " not in line:
                continue
            m = SOL_RE.match(line)
            if m:
                sols.append((
                    float(m["cpu"]), float(m["wall"]),
                    m["kind"], m["stype"].strip(), m["val"],
                ))
    return dedup(sols)


# gpmc prints one answer in two formats (int+frac, or frac+prec-sci/float).
# Keep the most exactly-representable one so there is a single row per run.
TYPE_RANK = {"arb int": 0, "arb frac": 1}


def dedup(sols):
    if len(sols) < 2:
        return sols
    return [min(sols, key=lambda s: TYPE_RANK.get(s[3], 2))]


def walk(root):
    for dirpath, _, filenames in os.walk(root):
        for fn in filenames:
            m = RUN_RE.match(fn)
            if m:
                yield dirpath, fn, m


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("root", nargs="?", default=".")
    ap.add_argument("-o", "--out", default="results.db")
    args = ap.parse_args()

    root = os.path.abspath(args.root)
    if os.path.exists(args.out):
        os.remove(args.out)
    db = sqlite3.connect(args.out)
    db.executescript(SCHEMA)

    rows, n_logs, n_nosol = [], 0, 0
    for dirpath, fn, m in walk(root):
        rel = os.path.relpath(dirpath, root)
        parts = rel.split(os.sep)
        if len(parts) < 3:
            print(f"skip (unexpected layout): {rel}/{fn}", file=sys.stderr)
            continue
        solver_type, track, instance = parts[0], parts[-2], parts[-1]
        suffix = fn[len("solver-"):]

        base = dict(
            solver_type=solver_type, track=track, instance=instance,
            solver_id=int(m["solver_id"]), run_stamp=m["stamp"],
            log_path=os.path.join(rel, fn),
        )
        base.update(parse_launcher(os.path.join(dirpath, "launcher-" + suffix)))
        base.update(parse_vars(os.path.join(dirpath, "vars-" + suffix)))

        sols = parse_solutions(os.path.join(dirpath, fn))
        n_logs += 1
        if not sols:
            n_nosol += 1
            sols_rows = [dict(base, solution_idx=None, cpu_time=None, wall_time=None,
                              exactness=None, solution_type=None, solution=None)]
        else:
            sols_rows = [
                dict(base, solution_idx=i, cpu_time=c, wall_time=w,
                     exactness=k, solution_type=t, solution=v)
                for i, (c, w, k, t, v) in enumerate(sols)
            ]
        rows.extend(tuple(r[c] for c in COLS) for r in sols_rows)

    db.executemany(
        f"INSERT INTO results ({','.join(COLS)}) VALUES ({','.join('?' * len(COLS))})",
        rows,
    )
    db.commit()
    print(f"{n_logs} logs -> {len(rows)} rows ({n_nosol} logs with no solution) in {args.out}")
    db.close()


if __name__ == "__main__":
    main()
