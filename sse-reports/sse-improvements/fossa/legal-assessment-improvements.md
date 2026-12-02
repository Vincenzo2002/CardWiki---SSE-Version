# Legal Assessment of CardWiki: Improvements

This report describes the improvements made after the [baseline assessment](../../baseline/fossa/fossa-legal-assessment.md) (issue #12) and compares the FOSSA results. It covers licensing and notices, and the privacy and security risks found in the baseline.

## Changes

Each change refers to a risk from the baseline report. Paths are relative to the repository root.

### Licensing and Notices

**Project licence.** The repository had no licence. We cannot relicense the original CardWiki code without its authors' consent, so the new licence covers only the SSE changes.

- [`LICENSE`](../../../LICENSE): MIT licence, copyright "CardWiki SSE contributors", with a first paragraph limiting it to the SSE changes.
- [`NOTICE.md`](../../../NOTICE.md): states that the original code, written at TU Wien in 2020, has no licence and remains with its authors.
- `frontend/package.json`: `"license": "SEE LICENSE IN ../LICENSE"`.
- `pom.xml`: `<licenses>` element with the MIT licence and a comment pointing to `NOTICE.md`.

**Third-party notices.** The backend had no notice file, and `3rdpartylicenses.txt` was published but not linked.

- [`NOTICE.md`](../../../NOTICE.md): table of the dual-licensed backend libraries with the licence CardWiki uses (e.g. EPL-1.0 for Logback and H2, CDDL-1.1 for JAXB and JavaMail). The licences were checked against the libraries' POMs.
- `frontend/src/app/components/footer/footer.component.html`: the empty footer now links to the source code, `NOTICE.md` and `3rdpartylicenses.txt`.

**Liquibase.** `backend/pom.xml`: `liquibase-core` upgraded from 4.0.0 to 4.8.0. This removes three licensing issues and the critical vulnerability CVE-2022-0839. The Liquibase Maven plugin, used only at build time, was not changed.

**Reviewed findings.** In the FOSSA dashboard, the 33 remaining licensing issues were marked as _ignored_ (this project, selected versions, no expiry), with a note referring to the baseline review and `NOTICE.md`:

- 27 issues on dual-licensed components, used under the licence elected in `NOTICE.md`;
- 5 false positives: FOSSA reports GPL-2.0-only for `javax.mail`, `jaxb-api` and `javax.activation-api`, whose POMs declare CDDL-1.1 or GPL-2.0 _with_ Classpath Exception, and LGPL-3.0 for the two Logback modules, because their POM names the LGPL without a version while its URL points to LGPL-2.1;
- 1 issue on Hibernate Commons Annotations (LGPL-2.1+), a real obligation met by using the library unmodified and keeping its notice.

**Why ignore instead of fix.** These issues are not removed by a simple upgrade: newer versions of Logback, H2, the Jakarta APIs and JAXB declare the same licences, and the upgrades for which FOSSA reports some flags as fixed (Logback, H2) belong to the large framework migration described below. Otherwise, removing the flags would mean replacing core frameworks (Spring Boot, Hibernate, H2). That is not justified, because the licences are compatible with how CardWiki is used: the FOSSA policy assumes the software is distributed, but the backend only runs as a service, none of the licences is network copyleft (such as the AGPL), and for dual-licensed libraries we only need to follow the licence elected in `NOTICE.md`. Ignoring keeps this review visible in FOSSA, and the issues reappear if a library version changes.

### Privacy and Security

**Privacy policy.** Users signing in had no information about their data (GDPR Art. 13).

- `frontend/src/app/components/privacy/`: new `/privacy` page. It names the CardWiki SSE contributors as responsible, with contact through GitHub issues, and describes the data collected, its purpose and legal basis (Art. 6(1)(b) GDPR for the service, Art. 6(1)(f) for server logs), the recipients (login provider, hosting, GitHub Pages, public content), retention (as long as the account exists; public content stays after deletion) and users' rights. It reflects the current behaviour: data export from the profile, account deletion by an administrator on request.
- `app.module.ts`, `app-routing.module.ts`: register the page and its route.
- Footer and `login.component.html`: link to the page, so it is visible before logging in.
- `.github/workflows/deploy-pages.yml`: adds `privacy` to the routes served on GitHub Pages.

**H2 console.** The database web console was enabled in every profile and protected only by the database password.

- `backend/src/main/resources/application-prod.yml`: `spring.h2.console.enabled: false`.
- `backend/src/test/.../unittests/ProductionConfigTest.java`: new test that reads the production configuration and checks that the console stays disabled.

**Login token.** The `token` cookie stayed in the browser for the whole session and the login printed the account ID to the console.

- `SecurityConfig.java`: the cookie is created with `Max-Age=60`, enough for the redirect after login.
- `login.component.ts`: the frontend deletes the cookie right after storing the token, and `console.log(info)` was removed.

**Content Security Policy.** Nothing limited what a cross-site scripting flaw could load or run.

- `frontend/src/index.prod.html`: copy of `index.html` with a CSP meta tag: scripts only from the site itself, no plugins, styles with inline styles allowed (needed by Angular and KaTeX), images, fonts and connections limited to the site, HTTPS and the local backend.
- `frontend/angular.json`: the production configuration uses `index.prod.html`. Development builds keep `index.html`, because the CSP would block the live reload of `ng serve`.

## FOSSA Results

![FOSSA summary after the improvements](FOSSA-OverviewPage.png)

| Metric                     |             Baseline |             Improved |
| -------------------------- | -------------------: | -------------------: |
| Scan                       | 2026-12-01 16:57 UTC | 2026-12-01 19:05 UTC |
| Commit                     |           `a6cb3276` |           `f3765dcf` |
| Dependencies (npm / Maven) |            111 / 103 |            111 / 103 |
| Licences                   |                   37 |                   34 |
| Licensing issues flagged   |                   36 |                   33 |
| Licensing issues active    |                   36 |   **0** (33 ignored) |
| Vulnerabilities (critical) |             231 (32) |             230 (31) |
| Outdated dependencies      |                   39 |                   39 |
| **Active issues**          |              **306** |              **269** |

Both scans used fossa-cli 3.21.2, the _Standard Bundle Distribution_ policy and the same [`.fossa.yml`](../../../.fossa.yml). The privacy and security changes do not modify dependencies, so they do not affect these numbers.

The drop from 36 to 0 active licensing issues has two different causes. Only 3 issues were removed by changing the code (the Liquibase upgrade). The other 33 were accepted after the manual review and marked as ignored: their licences did not change, and FOSSA still lists them as flagged.

- Upgrading Liquibase removed its three licensing issues (LGPL-3.0, CDDL-1.0, CPL-1.0), three licences and the critical vulnerability CVE-2022-0839.
- No active licensing issue remains ([`FOSSA-IssuesLicenseIgnored.png`](FOSSA-IssuesLicenseIgnored.png)), so FOSSA did not generate a licensing CSV export.
- The other vulnerabilities and outdated dependencies remain. Fixing them requires upgrading Spring Boot (2.2 to 3.x, which moves from `javax` to Jakarta EE), H2 (1.4 to 2.x, with a new database file format) and Angular (9 to a supported version). These are large migrations that affect most of the backend and frontend and would need their own testing and measurements, so they were left out of this legal assessment and remain open.

Evidence: [vulnerabilities](exports/CSV_Vulnerability_ISSUES_2026-12-01_191525386Z.csv.zip), [outdated](exports/CSV_Quality_ISSUES_2026-12-01_191605372Z.csv.zip), [`fossa-analyze-output.json`](exports/fossa-analyze-output.json) (local paths made relative).

## Verification

- **Backend:** 458 tests with JDK 11, 0 failures, including the new `ProductionConfigTest`; Liquibase 4.8.0 applies the existing migrations.
- **Frontend:** lint and production build succeed; the built `index.html` contains the CSP and no inline scripts.
- **In the browser** (production build with the dev backend): the response to the login sets `token` with `Max-Age=60`; after login the cookie is gone, the token is stored and nothing about the account is logged. KaTeX formulas and fonts render without CSP errors. The privacy page and all footer links work.
- **Not run:** the frontend unit tests (Karma) and the end-to-end tests (Cypress), which need a headless browser setup that was not available.

## Status of the Baseline Risks

| Risk                                          | Status                                                                   |
| --------------------------------------------- | ------------------------------------------------------------------------ |
| No project licence                            | Partly solved: MIT for SSE changes; original code still unlicensed       |
| Hidden third-party notices                    | Solved                                                                   |
| Liquibase alerts & security flaw              | Solved                                                                   |
| Scanner false positives and accepted licences | Solved: 33 issues reviewed and ignored with reason                       |
| No privacy policy                             | Solved                                                                   |
| Incomplete account deletion                   | Explained in the privacy policy; deletion is still a soft delete         |
| Exposed database console                      | Solved                                                                   |
| Insecure login tokens                         | Reduced: cookie removed, CSP added; the token is still in `localStorage` |
| Outdated libraries                            | Open, apart from Liquibase                                               |

## Limitations and Next Steps

- The licence of the original code must be agreed with its authors.
- Upgrading Spring Boot, H2 and Angular is the main next step: it would remove most of the 230 vulnerabilities and some licence flags, which FOSSA reports as fixed in newer Logback and H2 versions.
- Moving the token to an `HttpOnly` cookie with CSRF protection would remove it from JavaScript entirely, but requires changing the login flow.
- The CSP allows connections and images from any HTTPS host and from `http://localhost:8080`, because the backend address depends on the deployment. This is a compromise: a deployment should restrict it to its own backend, together with `config.prod.ts`. Scripts are still limited to the site itself.
- Ignoring issues does not change the licences; FOSSA flags them again if a library version changes.
- Both scans keep the _Standard Bundle Distribution_ policy so that the results can be compared, although CardWiki's backend is not distributed.
- The privacy policy describes the current behaviour; it was not reviewed by a lawyer.
- The scan limits of the baseline still apply (free plan depth, production dependencies only).
