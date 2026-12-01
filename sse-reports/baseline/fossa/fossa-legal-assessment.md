# Legal assessment of CardWiki with FOSSA (baseline)

This report addresses issue #12. It reviews the licences of CardWiki's
dependencies, the licensing of the project itself and the privacy aspects of
sign-in. Scanner findings and conclusions from our manual review are kept
separate.

## Setup

| Item | Value |
| --- | --- |
| Date | 2026-12-01, 16:57 UTC |
| Commit | `a6cb3276` (`master`) |
| Tool | fossa-cli 3.21.2, FOSSA web app (free plan) |
| Policy | *Standard Bundle Distribution* (default) |
| Configuration | [`.fossa.yml`](../../../.fossa.yml) |

[`.fossa.yml`](../../../.fossa.yml) limits the scan to the deployed
application: the npm `frontend` and the Maven `backend` module. The JMH
`benchmarks` module and the parent POM are excluded. FOSSA analyses
production dependencies only (no npm `devDependencies` or Maven `test` scope).

Dependencies were installed with Node.js 24 and Java 22 instead of the pinned
Node.js 14 and JDK 11. This does not affect the result, because FOSSA reads
versions from `package-lock.json` and the Maven dependency tree. Absolute
local paths in [`fossa-analyze-output.json`](fossa-analyze-output.json) were
replaced with relative ones.

## Scanner findings

![FOSSA summary](FOSSA-Overview.png)

| Project | Dependencies (direct) | Licensing issues | Vulnerabilities (critical) |
| --- | ---: | ---: | ---: |
| Frontend (npm) | 111 (25) | 0 | 36 (3) |
| Backend (Maven) | 103 (18) | 36 | 195 (29) |
| **Total** | **214 (43)** | **36** | **231 (32)** |

FOSSA found 37 licences and 39 outdated dependencies, for a total of 306
issues; `fossa test` therefore fails. All licensing issues concern 18 backend
components. Most vulnerabilities come from libraries managed by the old Spring
Boot version (Tomcat 9.0.34, Jackson 2.9.10.3, Spring Security 5.3.2), H2 and
Liquibase.

Exports: [licensing](CSV_Licensing_ISSUES_2026-12-01_172835437Z.csv),
[vulnerabilities](CSV_Vulnerability_ISSUES_2026-12-01_172525366Z.csv),
[outdated](CSV_Quality_ISSUES_2026-12-01_172820359Z.csv),
[licence report](FOSSA-ReportLicensing.html). Screenshots:
[issues](FOSSA-IssuesPage.png), [licences](FOSSA-LicensesPage.png),
[dependencies](FOSSA-DependenciesPage.png), [scan](FOSSA-ActivityPage.png).

## Manual review of the licensing issues

The policy assumes that the software is distributed. In practice, the backend
runs as a service on the operator's server, and none of the licences found is
network-copyleft (e.g. AGPL). The frontend is distributed to the browser
through GitHub Pages, but has no licensing issues.

| Components | FOSSA flag | Conclusion |
| --- | --- | --- |
| Jakarta APIs, JAXB, istack, FastInfoset, stax-ex, TXW2 | GPL-2.0 w/ Classpath Exception, CDDL, EPL-2.0 | Dual licences; the Classpath Exception allows linking. Low risk. |
| H2 1.4.200 | MPL-2.0, EPL-1.0, LGPL-3.0+ | Dual licence MPL-2.0 or EPL-1.0. Low risk. |
| Logback 1.2.3 | LGPL-2.1, LGPL-3.0 | Dual licence EPL-1.0 or LGPL-2.1. **LGPL-3.0 is a false positive**: FOSSA reads the unversioned name "GNU Lesser General Public License" in the `logback-parent` POM as LGPL-3.0, although its URL points to LGPL-2.1. |
| `javax.mail`, `jaxb-api`, `javax.activation-api` | GPL-2.0-only | **False positive**: the POMs and licence files declare CDDL-1.1 or GPL-2.0 *with* Classpath Exception. |
| Hibernate Commons Annotations 5.1.0 | LGPL-2.1+ | Real weak copyleft; satisfied by using the library unmodified and keeping its notices. |
| Liquibase 4.0.0 | LGPL-3.0, CDDL-1.0, CPL-1.0 | Apache-2.0 project with bundled files under other licences; resolved in 4.8.0. |

**Result:** none of the 36 issues blocks the current use of CardWiki. Five are
false positives, and the remaining obligations (notices, LGPL) only become
relevant if the backend is distributed as a binary or Docker image.

## Project licence and privacy

**No licence.** Neither this repository nor the original
[`cardwiki/cardwiki`](https://github.com/cardwiki/cardwiki) has a `LICENSE`
file, and the package files declare none. Without a licence, others have no
explicit right to reuse, modify or redistribute the code. The original was a
TU Wien student project; who holds the rights is undocumented.

**Third-party notices.** The Angular build generates `3rdpartylicenses.txt`,
which is published on GitHub Pages but not linked from the application.

**Privacy.** Users sign in with GitHub, GitLab or Google. CardWiki stores the
provider account ID, a username and description, and the user's content and
learning progress. Users can already export their data and delete their
account. We found these risks:

- **No privacy notice** explains what data is collected and why, as required
  by GDPR (Art. 13).
- **Account deletion is a soft delete**: username and content remain, but
  users are not told.
- **The H2 web console is enabled in production** (`application.yml`) and is
  protected only by the database password.
- **The login token is readable by scripts**: the frontend reads it from a
  cookie and keeps it in `localStorage`, so an XSS flaw could steal it. The
  login code also prints the account ID to the browser console.
- **Vulnerable dependencies** weaken the security of personal data (GDPR
  Art. 32).

## Proposed improvements

| Risk | Improvement |
| --- | --- |
| No project licence | Add a `LICENSE` file (e.g. MIT) and licence fields in `package.json` and the POMs. |
| Notices not reachable | Link `3rdpartylicenses.txt` from the footer; add a `NOTICE` file for the backend from FOSSA's attribution report. |
| Liquibase findings and vulnerability | Upgrade `liquibase-core` to 4.8.0 or later. |
| False positives in FOSSA | Mark the five false positives as ignored in FOSSA, with the reason. |
| No privacy notice | Add a privacy page (data, purpose, retention, rights, soft deletion) linked from login and footer. |
| H2 console in production | Set `spring.h2.console.enabled: false` in `application-prod.yml`. |
| Token readable by scripts | Delete the cookie after reading it, remove the `console.log` and add a Content Security Policy; in the long term, use an `HttpOnly` cookie. |
| Vulnerable dependencies | Upgrade Spring Boot, H2 and Angular, and run `fossa analyze && fossa test` in CI. |

## Limitations

- The free plan limits scan and browsing depth; very deep dependencies may be
  missing.
- Development and test dependencies were not scanned.
- Automated licence detection can be wrong; our conclusions are an
  interpretation, not legal advice.
- The privacy review is based on code and configuration, not on a live
  deployment.

These results are the baseline for future scans with the same `.fossa.yml`.
