# MC2026 results: extraction, verification, graphs

Tooling to turn the raw Model Counting Competition 2026 solver logs into an SQLite
database, verify every solver's answers against ganak-exact, and plot CDFs.

## Requirements

Python 3, `gnuplot` for the plots, `unzip` and `bzip2` to unpack the logs,
and `aha` plus `perl` for the HTML report.

```bash
sudo apt install python3 gnuplot unzip bzip2 aha perl
```

## Getting the data

Download the per-solver log archives from
<https://mccompetition.org/2026/mc_description> into `zip/`, unpack them here, then
decompress the logs (every file inside arrives bzip2'd):

```bash
unzip -d zip '*.zip'
for f in zip/*.tar.gz; do tar xzf "$f"; done
find . -name '*.bz2' -exec bunzip2 {} +
```

That yields one directory per solver, each laid out as:

```
<solver>/MC26/<track>/<instance>.cnf/{launcher,solver,vars,watcher}-<jobid>-<stamp>
```

`solver-*` holds the solver's stdout, `vars-*` the runsolver stats, and `launcher-*`
the job metadata — including `COMMAND LINE=`, which is the **only** place recording
which variant of a solver produced a run (several solvers submitted more than once).

## Scripts

### `extract_results.py` — logs to SQLite

```bash
./extract_results.py . -o results.db
```

Walks every `solver-<jobid>-<stamp>` file and writes one row per run to the `results`
table. Rows come from lines of the form

```
780.77/783.77	c s exact arb int 5848421472136374072252733940796113175033762965600974...
```

taking the CPU/wall times from the prefix and the type and value from the rest. Runs
that produced no such line still get a row, with NULL time and solution. gpmc prints
its answer twice per instance (int+frac, or frac plus a rounded prec-sci/float form);
only the most exactly-representable line is kept, so every run is exactly one row.

**Values are always stored as TEXT** — counts run to ~80,000 digits and weighted
answers can be `a/b` fractions or have exponents past float range.

A solver run is identified by `(solver_type, solver_subtype, id_solver)` — solver type
alone is not unique.

Columns of table `results`:

| column | meaning |
| --- | --- |
| `id` | row number, autoincrement |
| `solver_type` | top-level solver directory name |
| `solver_subtype` | script from `COMMAND LINE=`, the variant |
| `solver_name` | `SOLVER NAME=` from launcher |
| `id_solver` | `IDSOLVER=` from launcher |
| `solver_id` | job id in the filename |
| `run_stamp` | unix timestamp in the filename |
| `track` | competition track, e.g. `track1-mc` |
| `instance` | CNF filename |
| `solution_idx` | index of answer, 0 or NULL |
| `cpu_time` | CPU seconds from the answer line |
| `wall_time` | wall seconds from the answer line |
| `exactness` | `exact` or `approx`, solver's own claim |
| `solution_type` | e.g. `arb int`, `double prec-sci` |
| `solution` | the count, always TEXT |
| `timeout` | 1 if runsolver timed out |
| `memout` | 1 if runsolver hit memory limit |
| `exit_status` | process exit code |
| `max_vm_kib` | peak virtual memory, KiB |
| `log_path` | path to the `solver-*` file |

### `check_wrong.py` — verify against ganak-exact

```bash
./check_wrong.py [-t track1-mc] [--tolerance 1]
```

Treats `mccomp-ganak-appmc-2026/mccomp_run_exact.sh` as ground truth and checks every
other run against it. Each value is parsed into an exact `Fraction`; no float is used
anywhere. Tracks 1 and 3 (`EXACT_TRACKS`) require an exact match; the weighted tracks
allow 1% relative error. A mismatch on a line the solver itself labelled `approx` is
reported separately, not counted as a miscount. Exits 1 if anything is wrong.

Reference coverage bounds what can be checked: the `no ref` column counts answers
ganak-exact never produced, so nothing can be compared against.

### `create_graphs.py` — CDF plots and stats tables

```bash
./create_graphs.py [-t track1-mc] [-o tmp]
```

Runs `check_wrong.analyze()` per track, **drops miscounting solvers from the plots**
(they stay in the table with a red `WRONG (n)` flag), and writes into `tmp/`:

- `<track>.csv` — combined `track,solver,num_solved,cpu_time`
- `<track>-<solver>.cdf` — per-series gnuplot data
- `cdf-<track>.{png,pdf}` — log x, full range
- `cdf-<track>-tail.{png,pdf}` — linear x from 500s, where solvers separate

PNGs print inline in terminals supporting the iTerm2 image protocol. PDFs are the
high-resolution version. Curves are held flat to the timeout, so a solver whose last
solve predates the tail plot's start still shows.

Knobs at the top: `SKIP_TRACKS` (track5B-amc, only one entrant), `SKIP_SERIES`
(ganak's `approx`, indistinguishable from `approx-128`), `TAIL_START`, `TIMEOUT`.

### `make_report.sh` — everything as one HTML file

```bash
./make_report.sh [out.html] [shared args, e.g. -t track1-mc]
```

Runs both Python scripts and converts the coloured output and inline graphs into a
self-contained `tmp/report.html` (colours via `aha`, images as `data:` URIs). Args are
passed to both scripts, so only their shared flags (`-d`, `-t`) work here.

## Regenerating everything

```bash
./extract_results.py . -o results.db
./make_report.sh
```

`create_graphs.py` clears stale `.cdf` files for each track it regenerates, but if
solvers are added or removed it is cleanest to `rm -rf tmp` first.
