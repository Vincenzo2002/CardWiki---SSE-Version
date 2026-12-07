# 🤝 Contributing to CardWiki

Write all documentation, README files and measurement reports in English.

For each improvement, create a temporary branch from `master` and open a pull
request back to `master`; never merge optimizations into `baseline`. See the
[branch workflow](README.md#branches-and-improvements) for details, and the
[reports guide](sse-reports/README.md) for how to save SSE results.

## ⚙️ Backend

We recommend [IntelliJ](https://www.jetbrains.com/idea/). The backend uses
[Lombok](https://projectlombok.org/) to generate getters and setters, so install
the [Lombok plugin for your IDE](https://projectlombok.org/setup/overview). For
setup, running and VS Code troubleshooting, see the
[backend README](backend/README.md).

### 🗄️ Database migrations

Database changes are managed with [Liquibase](https://www.liquibase.org/), in
`backend/src/main/resources/db/migration/`. Starting the application applies
all new migrations. To generate a changelog from changed entities:

1. Change the entities, keeping the database on the previous version.
2. From `backend/`, run `mvn compile` and `mvn liquibase:diff`. This creates
   `liquibase-diff-changeLog.xml`.
3. Check the changes, rename the file and include it in
   `db.changelog-master.xml`.
4. Optionally, run `mvn liquibase:updateSQL` to inspect the SQL statements
   (written under `target/`).
5. Start the application and check that the migration works, for example in
   the logs or in the H2 console (`/h2-console`).

## 🖥️ Frontend

We recommend IntelliJ or [VS Code](https://code.visualstudio.com/). For setup
and running, see the [frontend README](frontend/README.md). From `frontend/`,
check the code with `npm run lint` and fix what can be fixed automatically with
`npm run lint -- --fix`.

### 🧪 Cypress tests

End-to-end tests use [Cypress](https://docs.cypress.io). They run against the
real backend and all share the same database. Start the backend and the
frontend, then run `npm run cypress:open` to choose, watch and debug the tests.
Repeated runs may require erasing the database and restarting the backend.
