# ⚙️ CardWiki Backend

Spring Boot application of CardWiki. Run all commands from `backend/`.

## 🛠️ Requirements

Use **JDK 11** and Maven. No database server is needed: the application uses a
local H2 file. Check that `mvn -version` reports **Java 11**; the POM does not
select the JDK that runs Maven.

On macOS, select JDK 11 for the current terminal with:

```sh
export JAVA_HOME=$(/usr/libexec/java_home -v 11)
export PATH="$JAVA_HOME/bin:$PATH"
```

On Windows or Linux, set `JAVA_HOME` to your JDK 11 and add its `bin` directory
to `PATH`, then reopen the terminal.

## ▶️ Run

Start the backend with sample data (the `dev` profile):

```sh
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

On macOS/Linux, `./run-dev.sh` does the same. Sample data is inserted only into
an empty database. Open the frontend at `http://localhost:4200` and choose
**Test User** or **Test Admin** on the login page. Without a profile
(`mvn spring-boot:run`) the backend starts with no sample data.

Run the tests with:

```sh
mvn test
```

If build artifacts are stale, run `mvn clean test`.

<a id="vs-code-troubleshooting"></a>

## 🧩 VS Code troubleshooting

* **JDK:** run `Java: Configure Java Runtime` and select your JDK 11 for this
  project. Keep machine-specific paths in the local `.vscode/` settings.
* **`Flexible Constructor Bodies` on Lombok annotations:** this comes from Java
  extension 1.57.0. Use **Language Support for Java(TM) by Red Hat 1.56.0** and
  disable its automatic update
  ([upstream issue](https://github.com/redhat-developer/vscode-java/issues/4521)).
* **Unresolved imports in `target/generated-sources/annotations`** after a
  successful Maven build: run `Java: Force Java Compilation`, choose `Full` and
  wait for `Java: Ready`. Do not edit the generated mappers.
* **`NoClassDefFoundError: LImageMapper;` in tests, or `Unresolved compilation
  problems` in JMH:** VS Code overwrote Maven's generated classes during the
  build. Set `"java.autobuild.enabled": false` in `.vscode/settings.json`,
  reload the window and rerun `mvn clean package`.

## 🌍 SSE analyses

The JMH microbenchmarks are in the separate [`benchmarks` module](../benchmarks/README.md).
Save the results of other backend analyses under `sse-reports/`, as described
in the [reports guide](../sse-reports/README.md), and follow the
[branch workflow](../README.md#branches-and-improvements).

## 🚀 Deployment

Configure `src/main/resources/application-prod.yml` and run the backend with
`-Dspring-boot.run.profiles=prod`. To give a user admin rights, run:

```sh
mvn spring-boot:run -Dspring-boot.run.profiles=makeAdmin -Dspring-boot.run.arguments=--admin-username=<username>
```
