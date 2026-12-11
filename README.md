# 🌱 CardWiki — SSE Version

![CardWiki logo](frontend/src/assets/logo.png)

A flashcard learning web app where decks can be edited collaboratively (like in a wiki).

![Backend Tests](https://github.com/Vincenzo2002/CardWiki---SSE-Version/actions/workflows/maven.yml/badge.svg?branch=master)
![Frontend Tests](https://github.com/Vincenzo2002/CardWiki---SSE-Version/actions/workflows/node.js.yml/badge.svg?branch=master)
[![FOSSA license scan](https://app.fossa.com/api/projects/custom%2B65427%2Fcardwiki-sse.svg?type=shield&issueType=license)](sse-reports/sse-improvements/fossa/legal-assessment-improvements.md)

## 📌 Overview

This repository adapts [CardWiki](https://github.com/cardwiki/cardwiki), a
student project developed in 2020 at TU Wien (full credit to its original
authors), for the **Sustainable Software Engineering (SSE)** course.

The goal is to evaluate and improve the sustainability of CardWiki with the
tools introduced during the course. We measure the original application, apply
targeted changes, and compare the results under the same conditions. The
analysis covers performance, energy consumption, code quality, the
environmental footprint of the web pages, dependency licensing, and team
collaboration.

The frontend is deployed on GitHub Pages at
<https://vincenzo2002.github.io/CardWiki---SSE-Version/> and is used for the
Website Carbon and EcoIndex analyses. Only the frontend is deployed: its API
calls target a backend at `http://localhost:8080`, so data appears only when a
local backend is running.

## ✨ Features

* **Learn with spaced-repetition** (our algorithm is inspired by Anki & SuperMemo2)
* **Markdown, LaTeX, images**
* **Share & collaborate**: Decks are public and can be edited by anyone.
* **History**: Revisions can be easily reviewed and reverted.
* **Organize** cards into categories.
* **Remix**: both decks and cards can be easily copied.
* **No password**: Login with GitHub, GitLab or Google

## 🏛️ Architecture

See the [architecture and reverse engineering analysis](docs/architecture-cardwiki.md)
of the original CardWiki application.

## 🛠️ Setup

The backend is written in Java with [Spring Boot](https://spring.io/projects/spring-boot) and the [Hibernate ORM](https://hibernate.org/orm/). The frontend is written in TypeScript with [Angular](https://angular.io/).

For setup instructions refer to the READMEs in [backend](backend/README.md) and [frontend](frontend/README.md).

### 💻 Local development after cloning

Install **JDK 11**, **Maven**, and **Node.js 14.21.3 with npm 6.14.18**.
The `.nvmrc` pins the Node version used for local setup to the Node 14 series
already used by the deployment workflow. With nvm installed, run `nvm install`
and `nvm use` from the repository root. These are legacy project versions;
updating the application stack is a separate task.

Check `mvn -version`: it must report **Java 11**. Configure `JAVA_HOME` on your
machine if it selects a newer JDK; see the [backend setup](backend/README.md).

In one terminal, start the backend:

```sh
cd backend
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

In another terminal, install and start the frontend:

```sh
cd frontend
npm ci
npm start
```

Open **http://localhost:4200**. The backend runs on **http://localhost:8080**.
The `dev` profile creates sample data in an empty local H2 database and exposes
**Test User** and **Test Admin** login options, so local development needs no
external database or OAuth credentials. Stop each server with `Ctrl+C`.

VS Code settings in `.vscode/` are local and ignored by Git. Each developer must
select their own JDK 11 installation. See [VS Code troubleshooting](backend/README.md#vs-code-troubleshooting)
for extension compatibility and generated-source diagnostics.

### 🐳 Run locally with Docker Compose

Alternatively, install and start Docker with the Compose plugin (for example,
Docker Desktop). You do not need Java, Maven, or Node installed on the host.
From the repository root, run:

```sh
docker compose up --build -d
docker compose ps
```

The first build downloads the images and application dependencies. Open
**http://localhost:4200** once both services are healthy. The backend is available
at **http://localhost:8080**; the frontend waits for its health check before
starting. Stop any native development servers using these ports first.

The backend uses the `dev` profile, with sample data and **Test User** / **Test
Admin** login options. H2 runs inside the backend; it needs no separate database
container. Named volumes preserve the Docker database and uploaded images across
container rebuilds and shutdowns. These volumes are separate from the database
and images used when running the backend directly on your machine.

The frontend is compiled with the project's Node 14 toolchain and served by
Nginx, including support for refreshing Angular routes. The setup is for local
use at `localhost`, with ports bound to the local machine. Source changes require
another `docker compose up --build -d`; there is no automatic reload.

View logs and stop the application with:

```sh
docker compose logs -f
docker compose down
```

To start again with an empty Docker database and no uploaded images, run
`docker compose down --volumes`. This deletes the data in both Docker volumes.

## 🌍 Sustainable Software Engineering (SSE)

📘 The complete analysis, methodology, and results are described in the
[technical report](docs/Technical_Report_DiMicco_Fortunato_Lebedovych.pdf).

The frontend, backend, and measurement tools are maintained in one repository:

```text
frontend/                  Angular application
backend/                   Spring Boot application
benchmarks/                Configured JMH benchmarks
jmeter/                    JMeter test plans and runner
docs/                      Architecture analysis and technical report
sse-reports/
  baseline/                Results before optimization
  sse-improvements/        Results after optimization
```

Each tool has its own directory under `baseline/` and `sse-improvements/`,
with raw outputs, screenshots, and English notes. See the
[reports guide](sse-reports/README.md) for what each run must record.

### 🧰 Sustainability tools

| Tool | Dimension | What we analysed | Main report |
| --- | --- | --- | --- |
| 🚀 [JMH](https://github.com/openjdk/jmh) | Backend performance | Seven microbenchmarks of backend mappers and services | [JMH overview](sse-reports/sse-improvements/jmh/jmh-overview.md) |
| 🧪 [JMeter](https://jmeter.apache.org/) | Backend performance | Load, stress, spike, and soak tests of deck search and retrieval | [JMeter comparison](sse-reports/sse-improvements/jmeter/jmeter-comparison.md) |
| ⚡ [EnergiBridge](https://github.com/tdurieux/EnergiBridge) | Energy consumption | CPU energy of the backend under the JMeter load and stress tests | [Baseline](sse-reports/baseline/energibridge/energibridge-baseline.md), [improvements](sse-reports/sse-improvements/energibridge/energibridge-comparison.md) |
| ✅ Creedengo (SonarQube plugin) | Code quality | Energy-related code smells in the Java backend | [Review of the findings](sse-reports/sse-improvements/creedengo/creedengo-sonarqube-review.md) |
| 🌐 [Website Carbon](https://www.websitecarbon.com/) | Web footprint | Estimated emissions of the deployed frontend pages | Screenshots: [baseline](sse-reports/baseline/websitecarbon/), [improvements](sse-reports/sse-improvements/websitecarbon/) |
| 🍃 [EcoIndex](https://www.ecoindex.fr/) | Web footprint | Environmental score of the deployed frontend pages | Screenshots: [baseline](sse-reports/baseline/ecoindex/), [improvements](sse-reports/sse-improvements/ecoindex/) |
| 🖼️ GreenIT-Analysis | Web footprint | Six frontend pages, measured in a local production build | [GreenIT report](sse-reports/sse-improvements/greenit-analysis/greenit-report.md) |
| 🔐 [FOSSA](https://fossa.com/) | Legal | Licences of the backend and frontend dependencies | [Baseline](sse-reports/baseline/fossa/fossa-legal-assessment.md), [improvements](sse-reports/sse-improvements/fossa/legal-assessment-improvements.md) |
| 🧭 GUIDO | Social | Community smells in the team's collaboration | [Baseline](sse-reports/baseline/guido/guido-community-analysis.md) |

Shorter execution times alone do not show lower energy consumption; only
EnergiBridge measures energy directly.

<a id="branches-and-improvements"></a>

### 🔀 Branches and improvements

The two permanent branches are `master` and `baseline`:

* `baseline` preserves the application before SSE optimizations. New tests,
  measurement tools, and baseline results can be added to this branch.
* `master` contains accepted improvements and comparison results.

For each improvement, create a temporary branch from `master`, such as
`perf/category-query`. Implement the change, run the tests and measurements,
and open a pull request into `master`. Delete the temporary branch after merging.

If a test is missing, add it to `baseline`, run it, and save the result under
`sse-reports/baseline/`. Then create a temporary branch from `master`, merge
`baseline` into it with `git merge baseline`, resolve any conflicts, and run the
same test on the current application. Submit the tests and results to `master`
through a pull request. Do not merge `master` into `baseline`, as that would
also bring optimizations into the reference application.

## 👥 Credits

CardWiki was originally developed by its authors at TU Wien:
<https://github.com/cardwiki/cardwiki>. This repository extends their work for
the SSE course.

## 🤝 Contributing

Issues and pull requests are welcome!

For contributing code, check out our [contributions guide](CONTRIBUTING.md).

## 📄 License

The changes made by the CardWiki SSE contributors are licensed under the
[MIT License](LICENSE). The original CardWiki code does not specify a licence
and remains under the copyright of its authors; see [NOTICE.md](NOTICE.md).

CardWiki uses open source libraries under their own licences. [NOTICE.md](NOTICE.md)
lists the licence used for the dual-licensed backend libraries, and the
frontend production build generates `3rdpartylicenses.txt`, linked from the
site footer. The licence review with FOSSA is documented in the
[baseline](sse-reports/baseline/fossa/fossa-legal-assessment.md) and
[improvements](sse-reports/sse-improvements/fossa/legal-assessment-improvements.md)
reports.
