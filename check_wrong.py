#!/usr/bin/env python3
"""Check every solver's counts against ganak-exact. Usage: ./check_wrong.py [-d results.db] [-t track1-mc]"""

import argparse
import os
import re
import sqlite3
import sys
from decimal import Decimal, getcontext, localcontext
from fractions import Fraction

BLUE = "\033[94m"
GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
RESET = "\033[0m"

REF_TYPE = "mccomp-ganak-appmc-2026"
REF_SUBTYPE = "mccomp_run_exact.sh"

# tracks whose answers are plain counts, so any difference at all is a miscount
EXACT_TRACKS = {"track1-mc", "track3-pmc"}
TOLERANCE = Fraction(1, 1000)  # relative, i.e. 0.1%

getcontext().prec = 60
sys.set_int_max_str_digits(0)  # counts here run to ~80k digits


class Unparseable(Exception):
    pass


def parse_value(sol, stype):
    """Every reported form -> an exact Fraction. Values run to thousands of
    digits and exponents past float range, so nothing here may touch float."""
    s = sol.strip()
    if not s:
        raise Unparseable("empty")
    if s.endswith("i"):
        raise Unparseable(f"complex value ({stype})")
    try:
        if "/" in s:
            return Fraction(s)
        if re.fullmatch(r"[+-]?\d+", s):
            return Fraction(int(s))
        with localcontext() as ctx:
            ctx.prec = max(60, len(s) + 10)
            return Fraction(Decimal(s))
    except (ValueError, ArithmeticError) as e:
        raise Unparseable(f"{stype}: {e}") from e


def rel_error(ref, got):
    """|got-ref|/|ref| as an exact Fraction; None when ref is 0 and got is not."""
    if ref == got:
        return Fraction(0)
    if ref == 0:
        return None
    return abs(got - ref) / abs(ref)


def fmt_frac(v, digits=6):
    """Percentage string for an arbitrarily large/small exact Fraction."""
    if v is None:
        return "inf"
    with localcontext() as ctx:
        ctx.prec = digits + 4
        pct = Decimal(v.numerator) / Decimal(v.denominator) * 100
    return f"{pct:.{digits}g}%"


def fmt_num(s, keep=48):
    if len(s) <= keep:
        return s
    return f"{s[:keep - 12]}...{s[-9:]}  [{len(s)} chars]"


def fmt_dec(v, digits=16):
    with localcontext() as ctx:
        ctx.prec = digits
        return f"{Decimal(v.numerator) / Decimal(v.denominator):.{digits}g}"


def show(tag, raw, val):
    print(f"      {tag} : {fmt_num(raw)}")
    if "/" in raw or len(raw) > 48:
        print(f"      {' ' * len(tag)} ~ {fmt_dec(val)}")


def load(con, track):
    """Candidates keyed by (solver_type, subtype, id_solver) -- the same key
    create_graphs.py uses -- plus the reference {instance: (Fraction, raw)}."""
    ref, cand, labels = {}, {}, {}
    rows = con.execute(
        "SELECT instance, solver_type, solver_subtype, id_solver, exactness, "
        "       solution_type, solution "
        "FROM results WHERE track=? AND solution IS NOT NULL "
        "ORDER BY instance, solver_type, solver_subtype",
        (track,),
    ).fetchall()

    ids = {}
    for _, st, sub, idsol, _, _, _ in rows:
        ids.setdefault((st, sub), set()).add(idsol)

    for inst, st, sub, idsol, exactness, stype, sol in rows:
        if (st, sub) == (REF_TYPE, REF_SUBTYPE):
            if inst in ref:
                continue
            try:
                ref[inst] = (parse_value(sol, stype), sol)
            except Unparseable as e:
                print(f"{RED}reference unparseable {inst}: {e}{RESET}", file=sys.stderr)
            continue

        label = st
        if len({k[1] for k in ids if k[0] == st}) > 1:
            label += "/" + re.sub(r"\.sh$", "", sub or "?")
        if len(ids[(st, sub)]) > 1:
            label += f"#{idsol}"
        key = (st, sub, idsol)
        labels[key] = label
        cand.setdefault(key, {}).setdefault(inst, []).append((exactness, stype, sol))
    return ref, cand, labels


def analyze(con, track, tolerance):
    """Report keyed by (solver_type, subtype, id_solver). No output."""
    ref, cand, labels = load(con, track)
    exact_mode = track in EXACT_TRACKS
    if not ref:
        return {}, 0

    report = {}
    for label in sorted(cand, key=lambda k: labels[k]):
        compared, insts, bad, soft, worst = 0, 0, [], [], Fraction(0)
        for inst in sorted(cand[label]):
            if inst not in ref:
                continue
            ref_val, ref_raw = ref[inst]
            insts += 1
            for exactness, stype, sol in cand[label][inst]:
                try:
                    got = parse_value(sol, stype)
                except Unparseable as e:
                    bad.append((inst, exactness, stype, sol, None, ref_raw, ref_val,
                                None, str(e)))
                    continue
                compared += 1
                err = rel_error(ref_val, got)
                if exact_mode:
                    wrong = got != ref_val
                else:
                    wrong = err is None or err > tolerance
                if wrong:
                    entry = (inst, exactness, stype, sol, got, ref_raw, ref_val,
                             err, None)
                    # the solver said up front this answer was approximate, so a
                    # deviation is its guarantee working, not a miscount
                    (soft if exactness == "approx" else bad).append(entry)
                if err is not None and err > worst:
                    worst = err
        report[label] = {"compared": compared, "insts": insts, "bad": bad,
                         "soft": soft, "worst": worst, "label": labels[label],
                         "solved": len(cand[label])}
    return report, len(ref)


def verdict_of(r):
    if not r["compared"]:
        return "no overlap", YELLOW
    if r["bad"]:
        return "WRONG", RED
    if r["soft"]:
        return "OK (approx dev.)", YELLOW
    return "OK", GREEN


def check_track(con, track, tolerance):
    exact_mode = track in EXACT_TRACKS
    mode = "exact match required" if exact_mode else f"tolerance {fmt_frac(tolerance, 3)}"
    print(f"\n{BLUE}{'=' * 78}{RESET}")
    print(f"{BLUE}{track}  --  {mode}{RESET}")
    print(f"{BLUE}{'=' * 78}{RESET}")

    report, nref = analyze(con, track, tolerance)
    if not report:
        print(f"  {YELLOW}no reference results ({REF_TYPE}/{REF_SUBTYPE}) -- skipping{RESET}")
        return {}
    print(f"  reference: {REF_TYPE}/{REF_SUBTYPE}, {nref} instances solved")

    w = max(len(r["label"]) for r in report.values())
    print(f"\n  {'solver':<{w}} {'solved':>7} {'checked':>8} {'no ref':>7} {'checks':>7}"
          f" {'wrong':>6} {'approx':>7} {'max rel.err':>14}  verdict")
    print("  " + "-" * (w + 76))
    for key in sorted(report, key=lambda k: (-len(report[k]["bad"]), report[k]["label"])):
        r = report[key]
        verdict, col = verdict_of(r)
        noref = r["solved"] - r["insts"]
        print(f"  {r['label']:<{w}} {r['solved']:>7} {r['insts']:>8} {noref:>7} "
              f"{r['compared']:>7} {len(r['bad']):>6} {len(r['soft']):>7} "
              f"{fmt_frac(r['worst']):>14}  {col}{verdict}{RESET}")

    for key in sorted(report, key=lambda k: report[k]["label"]):
        r = report[key]
        for kind, items in (("WRONG", r["bad"]), ("approx deviation", r["soft"])):
            if items:
                print_cases(r["label"], kind, items, r["compared"])
    return report


def print_cases(label, kind, items, compared):
    col = RED if kind == "WRONG" else YELLOW
    print(f"\n  {col}{kind}: {label} -- {len(items)} of {compared}{RESET}")
    for inst, exactness, stype, sol, got, ref_raw, ref_val, err, note in items:
        tag = f" [{exactness} {stype}]" if exactness == "approx" else f" [{stype}]"
        print(f"    {inst}{tag}")
        if note:
            print(f"      {RED}unparseable: {note}{RESET}")
            print(f"      got      : {fmt_num(sol)}")
            continue
        show("expected", ref_raw, ref_val)
        show("got     ", sol, got)
        print(f"      rel.err  : {fmt_frac(err)}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("-d", "--db", default="results.db")
    ap.add_argument("-t", "--track", action="append", default=[],
                    help="only these tracks (repeatable)")
    ap.add_argument("--tolerance", type=float, default=float(TOLERANCE * 100),
                    help="percent relative error allowed on weighted tracks "
                         f"(default {float(TOLERANCE * 100):g})")
    args = ap.parse_args()

    if not os.path.exists(args.db):
        sys.exit(f"no such DB: {args.db}")
    tol = Fraction(args.tolerance).limit_denominator(10**9) / 100
    con = sqlite3.connect(args.db)

    tracks = [r[0] for r in con.execute("SELECT DISTINCT track FROM results ORDER BY 1")]
    if args.track:
        tracks = [t for t in tracks if t in args.track]

    guilty = []
    for track in tracks:
        rep = check_track(con, track, tol)
        for r in rep.values():
            if r["bad"]:
                guilty.append((track, r["label"], len(r["bad"]), r["compared"]))
    con.close()

    print(f"\n{BLUE}{'=' * 78}{RESET}")
    if guilty:
        print(f"{RED}SUMMARY: {len(guilty)} solver/track pairs disagree with "
              f"{REF_TYPE}/{REF_SUBTYPE}{RESET}")
        for track, label, n, tot in guilty:
            print(f"  {RED}{track:<12} {label:<42} {n} of {tot}{RESET}")
    else:
        print(f"{GREEN}SUMMARY: no solver disagrees with "
              f"{REF_TYPE}/{REF_SUBTYPE}{RESET}")
    return 1 if guilty else 0


if __name__ == "__main__":
    sys.exit(main())
