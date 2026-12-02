# JMH benchmarks

This Maven module contains the [JMH](https://github.com/openjdk/jmh)
microbenchmarks of CardWiki's backend. It depends on the backend's `plain` JAR
and is built together with it from the parent POM at the repository root.

The design, results, and limitations of each benchmark are described in the
reports under [`sse-reports/`](../sse-reports/sse-improvements/jmh/). Start from
the [JMH overview](../sse-reports/sse-improvements/jmh/jmh-overview.md).

| Benchmark | Report |
| --- | --- |
| `CategoryMapperBenchmark`, `CategoryDetailedMapperBenchmark` | [Category mapper](../sse-reports/sse-improvements/jmh/category-mapper/category-mapper-comparison.md) |
| `ImageMapperBenchmark` | [Image mapper](../sse-reports/sse-improvements/jmh/image-mapper/image-mapper-comparison.md) |
| `RevisionMapperBenchmark` | [Revision mapper](../sse-reports/sse-improvements/jmh/revision-mapper/revision-mapper-comparison.md) |
| `SimpleImageServiceBenchmark` | [Image hash conversion](../sse-reports/sse-improvements/jmh/simple-image-service/bytes-to-hex-comparison.md) |
| `SimpleLearnServiceBenchmark` | [Learning attempts](../sse-reports/sse-improvements/jmh/simple-learn-service/save-attempt-comparison.md) |
| `SimpleDeckServiceBenchmark` | [Deck copy](../sse-reports/sse-improvements/jmh/simple-deck-service/deck-copy-comparison.md) |

## Build

Use **JDK 11**, as required by the backend; see the
[backend setup](../backend/README.md) for JDK selection and build
troubleshooting. From the repository root:

```sh
mvn -pl benchmarks -am clean package -DskipTests
```

`-am` also builds the backend. Omit `-DskipTests` to run the backend tests too.

## Run

```sh
# List the benchmarks
java -jar benchmarks/target/benchmarks.jar -l

# Quick check that a benchmark runs (timings are not valid measurements)
java -jar benchmarks/target/benchmarks.jar 'CategoryMapperBenchmark' \
  -wi 1 -i 1 -w 100ms -r 100ms -f 1 -t 1 -foe true

# Full measurement with the default settings, saving JSON and log
set -o pipefail
java -jar benchmarks/target/benchmarks.jar 'CategoryMapperBenchmark' \
  -t 1 -foe true -rf json \
  -rff sse-reports/baseline/jmh/category-mapper/category-mapper-run02.json \
  2>&1 | tee sse-reports/baseline/jmh/category-mapper/category-mapper-run02.log
```

Each benchmark's default settings are 3 one-second warmup iterations, 5
one-second measurement iterations, and 2 JVM forks per input. Use an unused run
number for each run, as JMH overwrites existing files. Save results for the
original code under `sse-reports/baseline/jmh/` and for optimized code under
`sse-reports/sse-improvements/jmh/`. The output directory does not select the
code version: rebuild with the intended implementation first.

## Add a benchmark

Add a class to `src/main/java/at/ac/tuwien/sepm/groupphase/benchmarks/` with
public `@Benchmark` methods. Prepare inputs in `@Setup`, outside the measured
method, and return the result or consume it with a `Blackhole`. Record the
commit, command, and environment of each run as described in the
[reports guide](../sse-reports/README.md), and follow the
[branch workflow](../README.md#branches-and-improvements).
