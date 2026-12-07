# 🚀 JMH benchmarks

Maven module with the [JMH](https://github.com/openjdk/jmh) microbenchmarks of
the CardWiki backend. It depends on the backend's `plain` JAR and is built with
it from the parent POM at the repository root. Results and limitations are in
the [JMH overview](../sse-reports/sse-improvements/jmh/jmh-overview.md).

| Benchmark | Report |
| --- | --- |
| `CategoryMapperBenchmark`, `CategoryDetailedMapperBenchmark` | [Category mapper](../sse-reports/sse-improvements/jmh/category-mapper/category-mapper-comparison.md) |
| `ImageMapperBenchmark` | [Image mapper](../sse-reports/sse-improvements/jmh/image-mapper/image-mapper-comparison.md) |
| `RevisionMapperBenchmark` | [Revision mapper](../sse-reports/sse-improvements/jmh/revision-mapper/revision-mapper-comparison.md) |
| `SimpleImageServiceBenchmark` | [Image hash conversion](../sse-reports/sse-improvements/jmh/simple-image-service/bytes-to-hex-comparison.md) |
| `SimpleLearnServiceBenchmark` | [Learning attempts](../sse-reports/sse-improvements/jmh/simple-learn-service/save-attempt-comparison.md) |
| `SimpleDeckServiceBenchmark` | [Deck copy](../sse-reports/sse-improvements/jmh/simple-deck-service/deck-copy-comparison.md) |

## 🛠️ Build

Use **JDK 11**, as for the [backend](../backend/README.md). From the
repository root:

```sh
mvn -pl benchmarks -am clean package -DskipTests
```

`-am` also builds the backend; omit `-DskipTests` to run its tests too.

<a id="run"></a>

## ▶️ Run

```sh
# List the benchmarks
java -jar benchmarks/target/benchmarks.jar -l

# Quick check that a benchmark runs (not a valid measurement)
java -jar benchmarks/target/benchmarks.jar 'CategoryMapperBenchmark' \
  -wi 1 -i 1 -w 100ms -r 100ms -f 1 -t 1 -foe true

# Full measurement, saving JSON and log
set -o pipefail
java -jar benchmarks/target/benchmarks.jar 'CategoryMapperBenchmark' \
  -t 1 -foe true -rf json \
  -rff sse-reports/baseline/jmh/category-mapper/category-mapper-run02.json \
  2>&1 | tee sse-reports/baseline/jmh/category-mapper/category-mapper-run02.log
```

By default each benchmark runs 3 warmup and 5 measurement iterations of one
second, with 2 JVM forks per input.

* Save results of the original code under `sse-reports/baseline/jmh/` and of
  the optimized code under `sse-reports/sse-improvements/jmh/`. The output path
  does not select the code version: rebuild the intended version first.
* Use a new run number each time, because JMH overwrites existing files.

## ➕ Add a benchmark

Add a class to `src/main/java/at/ac/tuwien/sepm/groupphase/benchmarks/` with
public `@Benchmark` methods. Prepare inputs in `@Setup`, outside the measured
method, and return the result or pass it to a `Blackhole`. Record each run as
described in the [reports guide](../sse-reports/README.md) and follow the
[branch workflow](../README.md#branches-and-improvements).
