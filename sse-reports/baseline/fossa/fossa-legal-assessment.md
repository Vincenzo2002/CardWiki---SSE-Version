# Legal Assessment of CardWiki with FOSSA (Baseline)

It reviews the software licences used by CardWiki's external libraries, the licence of CardWiki itself, and user privacy during sign-in. Automated scanner results are kept separate from our manual review.

## Setup

| Item | Value |
| --- | --- |
| Date | 2026-12-01, 16:57 UTC |
| Commit | `a6cb3276` (`master`) |
| Tool | fossa-cli 3.21.2, FOSSA web app (free plan) |
| Policy | *Standard Bundle Distribution* (default) |
| Configuration | [`.fossa.yml`](../../../.fossa.yml) |

The scan only checks the code actually used to run the app: the `frontend` and the `backend` (excluding internal testing and benchmarking tools).

## Scanner Findings

![FOSSA summary](FOSSA-Overview.png)

| Project | Total Libraries (Direct) | Licence Alerts | Security Vulnerabilities (Critical) |
| --- | ---: | ---: | ---: |
| Frontend | 111 (25) | 0 | 36 (3) |
| Backend | 103 (18) | 36 | 195 (29) |
| **Total** | **214 (43)** | **36** | **231 (32)** |

FOSSA detected 37 different licences and 39 outdated libraries, resulting in **306 total alerts** (causing the automated check to fail). All 36 licence alerts come from 18 backend libraries. Most security vulnerabilities stem from outdated core frameworks (Spring Boot, Tomcat, Jackson, Spring Security, H2, and Liquibase).

**Detailed Exports & Screenshots:**
- **Exports:** [Licences](exports/CSV_Licensing_ISSUES_2026-12-01_172835437Z.csv.zip) | [Vulnerabilities](exports/CSV_Vulnerability_ISSUES_2026-12-01_172525366Z.csv.zip) | [Outdated Libraries](exports/CSV_Quality_ISSUES_2026-12-01_172820359Z.csv.zip) | [Full Licence Report](FOSSA-ReportLicensing.html)
- **Screenshots:** [Alerts](FOSSA-IssuesPage.png) | [Licences](FOSSA-LicensesPage.png) | [Libraries](FOSSA-DependenciesPage.png) | [Scan Details](FOSSA-ActivityPage.png)

## Manual Review of Licence Alerts

The FOSSA policy assumes that the software is distributed to others. In practice, the backend only runs as a service on our server, and none of the licences found requires sharing the source code of a network service (such as the AGPL). The frontend is sent to users' browsers through GitHub Pages, but it has no licence alerts.

| Libraries | FOSSA Alert | Manual Review Conclusion |
| --- | --- | --- |
| Jakarta APIs, JAXB, istack, FastInfoset, stax-ex, TXW2 | GPL-2.0 w/ Classpath Exception, CDDL, EPL-2.0 | **Low risk.** These offer multiple licence options or include exceptions that safely allow us to use them in our app. |
| H2 1.4.200 | MPL-2.0, EPL-1.0, LGPL-3.0+ | **Low risk.** Offers a choice of two weak-copyleft licences (MPL-2.0 or EPL-1.0). |
| Logback 1.2.3 | LGPL-2.1, LGPL-3.0 | **Low risk / False positive.** Offers EPL-1.0 or LGPL-2.1. FOSSA misread the unversioned licence name in the library's POM and falsely flagged LGPL-3.0. |
| `javax.mail`, `jaxb-api`, `javax.activation-api` | GPL-2.0-only | **False positive.** The actual library files include the Classpath Exception, meaning they do not restrict our code. |
| Hibernate Commons Annotations 5.1.0 | LGPL-2.1+ | **Low risk.** Requires keeping the original copyright notices; since we use the library unmodified, no further obligations apply. |
| Liquibase 4.0.0 | LGPL-3.0, CDDL-1.0, CPL-1.0 | **Low risk.** Uses an Apache-2.0 licence with a few bundled files; these alerts disappear in version 4.8.0. |

**Bottom line:** None of the 36 alerts prevent us from running CardWiki as we do today. Five are scanner errors (false positives), and the remaining rules only matter if we ever distribute the backend software directly to others.

## Project Licence and Privacy

- **Missing Project Licence:** Neither this repository nor the original [`cardwiki/cardwiki`](https://github.com/cardwiki/cardwiki) project includes a `LICENSE` file. Without one, no one has clear legal permission to reuse, modify, or share the code.
- **Hidden Legal Notices:** The frontend build creates a `3rdpartylicenses.txt` file listing third-party credits, but there is no link to it on the website.
- **Privacy Concerns:** Users log in via GitHub, GitLab, or Google. CardWiki stores their account ID, username, profile description, content, and study progress. While users can export their data, only an admin can delete an account. We identified five privacy and security risks:
  1. **No Privacy Policy:** There is no page explaining what user data is collected and why (required by GDPR Art. 13).
  2. **Incomplete Account Deletion:** Deleting an account only hides it ("soft delete"); the username and content remain in the database without informing the user.
  3. **Exposed Database Console:** The H2 database web console is turned on in production (`application.yml`) and is only protected by a password.
  4. **Insecure Login Tokens:** The frontend stores the user's login token in browser storage (`localStorage`), making it vulnerable to malicious scripts (XSS), and logs the user's account ID in the browser console.
  5. **Outdated Libraries:** Known security flaws in older libraries put user data at risk (GDPR Art. 32).

## Recommended Improvements

| Issue | Recommended Action |
| --- | --- |
| No project licence | Add a `LICENSE` file (e.g., MIT) and declare it in `package.json` and the Maven POM files. |
| Hidden third-party notices | Link `3rdpartylicenses.txt` in the website footer, and add a `NOTICE` file for backend libraries using FOSSA's report. |
| Liquibase alerts & security flaw | Upgrade `liquibase-core` to version 4.8.0 or newer. |
| Scanner false positives | Mark the five false positives as "ignored" in FOSSA with a brief explanation. |
| No privacy policy | Add a privacy page explaining data collection, retention, user rights, and account deletion, linked from the login page and footer. |
| Exposed database console | Disable the H2 console in production (`spring.h2.console.enabled: false` in `application-prod.yml`). |
| Insecure login tokens | Delete the login cookie right after reading it, remove `console.log` statements, add a Content Security Policy, and eventually switch to secure `HttpOnly` cookies. |
| Outdated libraries | Upgrade Spring Boot, H2, and Angular, and automate FOSSA checks (`fossa analyze && fossa test`) in our CI pipeline. |

## Limitations

- **Free Plan Limits:** FOSSA's free tier limits scan and browsing depth, so some deeply nested dependencies may be missing.
- **Production Only:** Tools used only for development and testing were excluded from the scan.

These results serve as our baseline for future scans using the same `.fossa.yml` configuration.
