# EnergiBridge: energy measurements (baseline)

CPU energy of the **baseline** version of CardWiki under the JMeter `load` and
`stress` workloads, measured with
[EnergiBridge](https://github.com/tdurieux/EnergiBridge). These results are the
reference for the Blue Angel criterion: an update must not increase energy
consumption by more than 10 %.

## Scenarios

| Scenario | Input | `load` | `stress` | Folders |
| --- | --- | --- | --- | --- |
| 1 – fixed input | search `Haupt`, deck `1` | 20 users, 300 s | 5 → 50 → 5 users (60 + 180 + 60 s) | `baseline/load/`, `baseline/stress/` |
| 2 – varied input | 15 search/deck pairs from [`varied.csv`](../../../jmeter/data/varied.csv) | 200 users, 300 s | 20 → 2,000 → 20 users (60 + 180 + 60 s) | `baseline/load-varied-u200/`, `baseline/stress-varied-u2000/` |

Both use the JMeter plans in `jmeter/` with a 500 ms think time. **Scenario 2**,
aligned with the updated JMeter tests (PR #27), is the one used to compare the
baseline with the improved version.

## Version and environment

| Item | Value |
| --- | --- |
| Commit | Scenario 1: `7f3462b`. Scenario 2: `8c2524d` (only reports and tooling added; application code identical to `7f3462b` and to `4cd6c67`, used in the JMeter reports) |
| Date | Scenario 1: 2026-11-03. Scenario 2: 2026-11-08 |
| Backend | `dev` profile, persistent H2 file database, not reset between series |
| Machine | Laptop, AMD Ryzen 5 7520U, Windows 11 Home 10.0.26300, Balanced power scheme |
| Tools | EnergiBridge 0.0.7 (1000 ms sampling), OpenJDK 11.0.32.1, JMeter 5.6.3 in non-GUI mode on the same machine |

Other applications were closed, OneDrive and Windows Update paused, and sleep
disabled. In scenario 2 the laptop was on mains power with a full battery. The
exact values of each series are in its `environment.txt`.

## Procedure

[`energibridge_run.ps1`](energibridge_run.ps1) runs each series from the
repository root, in an administrator PowerShell:

```powershell
# Scenario 2 (default)
.\sse-reports\baseline\energibridge\energibridge_run.ps1 -Plan load
.\sse-reports\baseline\energibridge\energibridge_run.ps1 -Plan stress
# Scenario 1
.\sse-reports\baseline\energibridge\energibridge_run.ps1 -Plan load -Data "" -MaxBinWatts 5.5
```

Add `-Label improved` for the optimized version, or `-Smoke -Runs 1` for a
short setup check. For each series, the script checks the backend and the CSV
data, runs one unmeasured JMeter warm-up, measures 310 s of idle (`idle_start`),
10 runs wrapped by EnergiBridge, and a final idle (`idle_end`).

Quality control:

- **Scenario 1:** a run is repeated if any 30 s window exceeds 5.5 W.
- **Scenario 2:** each run starts only after a 30 s cool-down averaging
  ≤ 2.5 W (`cooldown.txt`); the peak power of each run is in `quality.txt`.

No measurement was rejected. Each run also records the 8 busiest processes
(`*.procs.txt`).

## Analysis

[`analyze_energibridge.py`](analyze_energibridge.py) computes, for each run:

- **total energy**, from the cumulative `CPU_ENERGY (J)` counter;
- **incremental energy**, i.e. total energy minus the mean idle power × duration;
- **energy per request**, using the successful requests in the run's `.jtl`.

A run is invalid if the counter resets, the output is incomplete, or more than
0.1 % of requests fail.

```bash
python analyze_energibridge.py baseline/load-varied-u200 --out baseline/load-varied-u200/analysis.md
```

The `.jtl` files are stored as `jtl.zip` in each series folder. **Extract them
before re-running the analysis**, otherwise every run is reported as invalid.

## Results

Medians over 10 valid runs per series, with no failed requests. Full tables
are in each series' `analysis.md`.

| Metric | S1 `load` | S1 `stress` | S2 `load` | S2 `stress` |
| --- | ---: | ---: | ---: | ---: |
| Total energy per run (J) | 657.0 | 767.5 | **1,597.3** | **3,662.2** |
| CV of total energy | 3.4 % | 3.0 % | 1.1 % | 1.4 % |
| Mean power (W) | 2.16 | 2.52 | 5.24 | 11.66 |
| Incremental energy per run (J) | 182.2 | 266.9 | 1,109.7 | 3,082.1 |
| Successful requests per run | 11,500 | 18,138 | 115,188 | 268,822 |
| Total energy per request (mJ) | 57.04 | 42.32 | **13.87** | **13.74** |
| Incremental energy per request (mJ) | 15.82 | 14.71 | 9.64 | 11.56 |

- **Stable measurements.** The CV of total energy is at most 3.4 %, well
  below the 10 % Blue Angel margin; scenario 2 is the most stable.
- **S2 `load` is limited by think time.** Throughput stays at ≈ 383
  requests/s, so an optimization should appear as lower energy per run.
- **S2 `stress` saturates the CPU** at its ≈ 18 W power limit, with response
  times of ≈ 850 ms. Energy per run is capped, so compare **energy per request**.
- **More load, less energy per request.** From scenario 1 to 2, energy per
  request falls by 68–76 %, mainly because idle power is shared by more
  requests (65–72 % of the energy in S1, 16–31 % in S2). This compares
  workloads on the same code, not an optimization.
- The S2 `stress` `idle_start` contains a background burst (Microsoft
  Defender). It affects only incremental energy, by ≈ 2 %.

## Comparing with the improved version

Use the same machine, scenario, CSV, database, number of runs, and script with
`-Label improved`, then run:

```bash
python analyze_energibridge.py baseline/load-varied-u200 --compare ../../sse-improvements/energibridge/improved/load-varied-u200
python analyze_energibridge.py baseline/stress-varied-u2000 --compare ../../sse-improvements/energibridge/improved/stress-varied-u2000
```

The results are in the
[improvements report](../../sse-improvements/energibridge/energibridge-comparison.md).

## Limitations

- **CPU only.** Only the CPU package counter is measured, on the whole machine,
  including JMeter. Background activity is reduced but not eliminated.
- **Windows driver.** EnergiBridge on Windows uses the WinRing0 driver, which
  Microsoft Defender flags as vulnerable. It was installed only for the
  measurements. The course material covers macOS and Linux only.
- **Sampling.** 1000 ms is used because 200 ms made EnergiBridge crash under
  load. Totals come from the cumulative counter and are not affected.
- **Relative reference.** The results apply to this laptop and these workloads,
  not to a production deployment.
- Earlier attempts with background bursts (8–12 W) or high idle power were
  discarded and are not included.
