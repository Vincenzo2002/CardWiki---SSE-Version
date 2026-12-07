# EnergiBridge: energy before and after the improvements

## Summary

We measured the energy use of the CardWiki backend after the improvements from
issue #29 and compared it with baseline scenario 2 (varied input, higher load),
described in
[`../../baseline/energibridge/energibridge-baseline.md`](../../baseline/energibridge/energibridge-baseline.md).

With the same machine, workload, data, database, configuration and number of
runs, the improved version uses:

- **36.6 % less CPU energy** in the `load` test;
- **44.4 % less energy per request** in the `stress` test.

Both results are well within the Blue Angel criterion (at most +10 %). API
responses are unchanged.

## 1. Problems found in the baseline

The measured workload searches for decks (`GET /api/v1/decks?name=…`) and opens
one (`GET /api/v1/decks/{id}`). We found three sources of waste on this path.

1. **One log line per request.** Every endpoint logged each access at `INFO`,
   to the console and to `./log/backend.log`. Together with problem 2, this
   gave about 1.5 lines (about 260 bytes) per request: about 400,000 lines
   (70 MB) per `stress` run, with log rotation and compression every few
   minutes. The terminal showing the output (`WindowsTerminal`, `OpenConsole`)
   and the window compositor (`dwm`) used 63–79 s of CPU time per run.
2. **Search paging in memory.** The search query also fetched the categories
   (`fetch join`) while paging. Hibernate therefore loaded every matching deck,
   paged in memory and logged a `WARN` (`HHH000104`) on every search. The query
   also joined the `users` table, which is not needed.
3. **Read-write transactions for plain reads.** `findOneOrThrow` and
   `searchByName` used default transactions, so Hibernate checked and flushed
   the entities even though nothing had changed.

## 2. Changes

Branch `perf/debug-access-logs`, created from `master` (`8c7d10e`) and later
merged into `master`.

| Commit | Change |
|---|---|
| `fa3796c` | Endpoint access logs move from `INFO` to `DEBUG` (42 calls in 7 endpoints). With the default `INFO` level they are no longer written, but they can be re-enabled per package. Error logs are unchanged. This also stops logging the user's token at `INFO` in `UserEndpoint`. |
| `9d4291c` | The search no longer fetches the categories in the query: paging runs in SQL and the `users` join disappears. The categories are loaded afterwards, in one query per page (`@BatchSize(size = 100)`). Both lookups use `@Transactional(readOnly = true)`. |
| `c3402d3` | The measurement script accepts custom labels (`-Label improved`). Measurement tooling only. |

**Functional check.** We compared 21 responses (the 15 CSV searches, one paged
search and decks 1–5) between `master` and the branch: they are **identical**,
categories included. For these 21 requests `master` wrote 37 log lines and the
branch none. The backend tests pass, except two (`ImageMappingTest`,
`RevisionMappingTest`) that also fail on `master` because of a Windows path
issue and are unrelated to these changes.

## 3. How we measured

Same procedure and configuration as baseline scenario 2:

- script [`energibridge_run.ps1`](../../baseline/energibridge/energibridge_run.ps1)
  with `-Label improved`, 10 runs per test plan;
- each measurement starts only when the CPU is idle (≤ 2.5 W, "calm gate");
- EnergiBridge 0.0.7, sampling every 1000 ms;
- same laptop (AMD Ryzen 5 7520U, Windows 11, Balanced plan, mains power), same
  input CSV and same H2 database;
- backend started with `mvn spring-boot:run` (no Docker), as in the baseline.

| Item | Value |
|---|---|
| Commit measured | `9d4291c86a845450ef9118174a714c1280b28a8b` |
| Dates | 2026-11-12: `load` from 01:52, `stress` from 07:43 (CET) |
| Results | `improved/load-varied-u200/`, `improved/stress-varied-u2000/` |

All 20 runs are valid, with no failed requests. Only the initial idle
measurement of `load` was postponed three times (4.3–8.5 W) until background
activity stopped.

## 4. Results

Medians over 10 runs. Confidence intervals (bootstrap) and p-values
(permutation test) come from `analyze_energibridge.py --compare`; the full
tables are in the `comparison.md` files.

### `load`: 200 users for 5 minutes

| Metric | Baseline | Improved | Change | 95 % CI |
|---|---|---|---|---|
| CPU energy per run | 1,597.3 J | **1,012.7 J** | **−36.6 %** | [−37.4, −35.0] |
| Mean power | 5.24 W | 3.32 W | −36.6 % | [−37.4, −35.0] |
| Successful requests | 115,188 | 114,648 | −0.5 % | |
| Total energy per request | 13.87 mJ | **8.83 mJ** | **−36.3 %** | [−37.1, −34.7] |
| Incremental energy per request | 9.64 mJ | 4.25 mJ | −55.9 % | [−56.9, −53.6] |
| CPU time: `java` / terminal + `dwm` | 372 s / 63 s | 304 s / 4 s | | |

In `load` the number of requests depends on the think time of the simulated
users, so both versions do the same work (about 383 requests per second). The
whole difference is saved energy.

### `stress`: 20 to 2,000 users and back

| Metric | Baseline | Improved | Change | 95 % CI |
|---|---|---|---|---|
| CPU energy per run | 3,662.2 J | 3,574.4 J | −2.4 % | [−3.3, −2.2] |
| Mean power | 11.66 W | 11.03 W | −5.4 % | [−6.2, −5.2] |
| Successful requests | 268,822 | **468,042** | **+74 %** | |
| Mean response time at 2,000 users | ≈ 850 ms | ≈ 270 ms | | |
| Total energy per request | 13.74 mJ | **7.64 mJ** | **−44.4 %** | [−44.8, −43.7] |
| Incremental energy per request | 11.56 mJ | 6.49 mJ | −43.8 % | [−44.3, −43.1] |
| CPU time: `java` / terminal + `dwm` | 1,087 s / 79 s | 1,108 s / 5 s | | |

In `stress` the laptop is saturated and runs close to its power limit, so energy
per run barely changes. The saved CPU time is used instead to serve 74 % more
requests, with response times about three times shorter. Energy per request is
therefore the relevant metric.

## 5. Interpretation

- **Logging was the main cost.** The CPU time of the terminal and `dwm` falls
  from 63–79 s to 4–5 s per run, and the backend's own CPU time in `load` falls
  by 18 %. Writing, rotating, compressing and displaying the logs cost more than
  the database work of these simple requests.
- **The query and transaction changes remove unnecessary work.** With only five
  decks the direct saving is small, but it grows with the number of decks,
  because the old search loaded all of them to return one page.
- **Attribution.** The improved version also contains the team's earlier
  optimizations (#20, #24, #25). On the measured path these mainly add `final`
  modifiers and do not change queries or behaviour; the process logs show where
  the energy is saved. Without a measurement series of `master` before these
  changes, however, the saving cannot be split exactly between this PR and the
  earlier ones.

## 6. Limitations

The limitations of the baseline apply: only CPU package energy is measured, the
whole system is measured (JMeter included), the RAPL driver is Windows-only and
flagged by Defender, and a single machine is used. In addition:

- **Run duration in `stress`.** The improved runs last about 324 s instead of
  314 s (+3 %), probably because JMeter needs longer to stop after serving more
  requests. This slightly *increases* the measured energy of the improved
  version, so the reported saving is conservative.
- **`stress/run09`** served fewer requests (432,684, against 464,876–474,394 for
  the others) because of a temporary rise in response times. Its energy is in
  line with the other runs and it is kept as valid.
- **Idle power drift.** The reference idle power is 1.72 W (`load`) and 1.65 W
  (`stress`), against 1.60 W and 1.85 W in the baseline; in the `stress`
  baseline the drift between start and end exceeds the warning threshold
  (−20.2 %). This only affects the *incremental* metrics: total energy and total
  energy per request do not depend on it.
- **Logging in production.** Access logs are no longer written by default. If
  they are needed, a dedicated access log (e.g. Tomcat's) or `DEBUG` for the
  endpoint package can be enabled.

## 7. Files

```
sse-improvements/energibridge/
├── energibridge-comparison.md    this report
└── improved/
    ├── load-varied-u200/
    └── stress-varied-u2000/
        ├── environment.txt       machine, versions, parameters, commit
        ├── analysis.md           series report
        ├── comparison.md         baseline vs improved (CI, p-values, Blue Angel)
        ├── idle_*.*  runNN.*     EnergiBridge CSVs, summaries, process logs
        ├── input.csv  cooldown.txt  quality.txt
        └── jtl.zip               JMeter results (stress: jtl-part1.zip, jtl-part2.zip)
```

To re-run the analysis, first extract the `.jtl` archives into the series
folder:

```bash
python ../../baseline/energibridge/analyze_energibridge.py ../../baseline/energibridge/baseline/load-varied-u200 --compare improved/load-varied-u200
python ../../baseline/energibridge/analyze_energibridge.py ../../baseline/energibridge/baseline/stress-varied-u2000 --compare improved/stress-varied-u2000
```
