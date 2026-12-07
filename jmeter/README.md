# 🧪 CardWiki JMeter tests

Load, stress, spike and soak tests that simulate users searching for decks and
opening one. Results and comparison are in the
[JMeter comparison](../sse-reports/sse-improvements/jmeter/jmeter-comparison.md).

## 🛠️ Requirements

JDK 11, Maven, Python 3 and JMeter 5.6.3 (or a compatible newer version). The
frontend is not needed.

## ▶️ Prepare

In one terminal, start the backend with the `dev` profile (see the
[backend README](../backend/README.md)):

```sh
cd backend
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

In a second terminal, from the repository root, record the commit of the
running backend and describe the dataset:

```sh
APP_COMMIT=$(git rev-parse HEAD)
DATASET="Database dev; input from jmeter/data/varied.csv"
```

`git rev-parse HEAD` is correct only if the backend was started from this
checkout and the code has not changed since.

The input file [`data/varied.csv`](data/varied.csv) contains 15 search/deck
pairs across five decks; see [`data/README.md`](data/README.md). Before each
test, the runner checks that they match the running database. Without
`--data-file`, the tests use the fixed search `Haupt` and deck `1`.

<a id="run-the-tests"></a>

## 🚦 Run the tests

First check the setup with a 15-second run, saved outside the project:

```sh
bash jmeter/run_jmeter.sh load baseline varied-smoke01 \
  --app-commit "$APP_COMMIT" --dataset "$DATASET" \
  --data-file jmeter/data/varied.csv \
  --purpose validation --output-root /tmp/cardwiki-checks \
  --users 2 --ramp-up 1 --duration 15 --warmup 0
```

Then run each test **one at a time**, letting the backend recover in between.
Every test uses the same command, with the values from the table:

```sh
bash jmeter/run_jmeter.sh <scenario> baseline <run-id> \
  --app-commit "$APP_COMMIT" --dataset "$DATASET" \
  --data-file jmeter/data/varied.csv <options>
```

| Scenario | Run ID | Options | Users | Duration |
| --- | --- | --- | --- | --- |
| `load` | `run02-varied-u050` | `--users 50` | 50 | ≈ 5 min |
| `load` | `run02-varied-u200` | `--users 200` | 200 | ≈ 5 min |
| `load` | `run02-varied-u500` | `--users 500` | 500 | ≈ 5 min |
| `stress` | `run02-varied-u2000` | `--base-users 20 --users 2000` | 20 → 2,000 → 20 | ≈ 5 min |
| `spike` | `run02-varied-u200` | `--base-users 20 --users 200` | 20 → 200 → 20 | ≈ 2.5 min |
| `spike` | `run02-varied-u500` | `--base-users 20 --users 500` | 20 → 500 → 20 | ≈ 2.5 min |
| `soak` | `run02-varied-u100` | `--users 100` | 100 | ≈ 1 hour |

Each simulated user waits 500 ms before every request. Durations include the
ramp-up but not the report generation. Keep the computer awake during the soak
test (on macOS, prefix the command with `caffeinate -i`).

* Existing result directories are never overwritten: to repeat a test, use a
  new run ID such as `run03-varied-u050`.
* To measure the optimized version, start its backend, update `APP_COMMIT` and
  replace `baseline` with `sse-improvements`. This argument only chooses where
  results are saved; it does not change the running backend.
* For all options, run `bash jmeter/run_jmeter.sh --help`.

## 📊 Results

Each test saves its files in
`sse-reports/<baseline|sse-improvements>/jmeter/<scenario>_test/<run-id>/`:

* `summary.json`: response times, p95, requests per second, errors and active
  users;
* `report/index.html`: JMeter dashboard with charts (archived as `report.zip`
  in the repository);
* `results.jtl`: every request;
* `metadata.json` and `plans/`: configuration, environment and input copies.

Check errors and active users as well as response times: a completed test is
not necessarily a good result. The p95 is the time within which 95 % of the
requests finished.
