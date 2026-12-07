# 📊 SSE reports

Results of the sustainability analyses of CardWiki. `baseline/` holds the
results before the optimizations and `sse-improvements/` the results after
them; each contains one directory per tool. These names identify result sets,
not Git branches. The main report of each tool is listed in the
"Sustainability tools" table of the [main README](../README.md).

## 📁 Structure

```text
baseline/                  sse-improvements/
  jmh/                       jmh/
  jmeter/                    jmeter/
  energibridge/              energibridge/
  creedengo/                 creedengo/
  websitecarbon/             websitecarbon/
  ecoindex/                  ecoindex/
  greenit-analysis/          greenit-analysis/
  fossa/                     fossa/
  guido/                     guido/
```

## ➕ Adding results

* Save the original outputs and a short English report in the tool's
  directory, grouped by benchmark or test if needed (e.g. `jmh/category-mapper/`).
* For each run, record the date, the commit measured, the tool version, the
  procedure, the environment, the input data and the parameters. For a website
  analysis, also record the URL and the deployed version.
* Use the same tests and conditions for both versions, and use new file names
  instead of overwriting earlier results.
* A shorter execution time is not evidence of lower energy use: that needs an
  energy measurement or a clearly stated estimate.
* The `.gitkeep` files keep empty directories in Git.

Baseline tests and results can be added on the `baseline` branch. Each
optimization is developed on its own branch from `master`, and its results go
into `sse-improvements/`. See the
[branch workflow](../README.md#branches-and-improvements) for details.
