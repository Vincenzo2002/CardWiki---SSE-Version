# Baseline community analysis with GUIDO

Tracking issue: #13 (Baseline Community Analysis with GUIDO and Proposed
Mitigations).

GUIDO was run on 2026-12-06 (sections 3 and 4). Section 5 checks each finding
from the repository evidence against what GUIDO reports.

## 1. Scope

| Item | Value |
|---|---|
| Repositories | `Vincenzo2002/CardWiki---SSE-Version` (SSE fork) and `cardwiki/cardwiki` (original upstream) |
| Primary scope | The SSE team (3 members) working on the fork |
| Secondary scope | The original CardWiki community, as historical context only |
| SSE observation period | 2026-10-12 (first PR) to 2026-12-02 (last PR at data collection) |
| Upstream observation period | 2020-04-22 (first commit) to 2022-06 (last upstream activity before the fork) |
| Data collected | 2026-12-06 from the public GitHub REST API and `git log --all` |
| Raw evidence | [`sse-team-pull-requests.csv`](sse-team-pull-requests.csv) |

The analysis focuses on the SSE team because GUIDO assesses a team that can
answer for its own practices and act on the mitigations. The original community
is described for context; its members cannot be surveyed and most of its
communication is not available (see section 6).

## 2. Team context

### SSE team

| Member (GitHub) | Role in the project | Commits since 2026-10 | PRs opened | Issues opened |
|---|---|---|---|---|
| Vincenzo2002 | Coordinator: plans tasks, opens issues, sets up repository workflow; JMH, Creedengo, EcoIndex, Website Carbon, FOSSA | 75 | 18 | 10 |
| domenicofortunato2401 | JMeter, GreenIT, baseline sustainability analysis | 8 | 7 | 0 |
| varos151 | EnergiBridge, backend performance improvements, GUIDO | 13 | 3 | 0 |

Collaboration practices, as recorded in the repository:

- **Task allocation:** one GitHub issue per tool or analysis, created by the
  coordinator and assigned to one member (issues #9–#16, #21, #22, #29).
- **Workflow:** one branch per improvement from `master`, merged through a pull
  request ([CONTRIBUTING.md](../../../CONTRIBUTING.md),
  [README](../../../README.md#branches-and-improvements)).
- **Templates:** issue templates and a pull request template were added in the
  first two PRs (#1, #2).
- **Communication:** day-to-day coordination happens in a private group chat
  outside GitHub. It is not part of the analysed data.

### Original CardWiki community

Six developers built CardWiki as a TU Wien SEPM group project. Almost all of
the 740 upstream commits were made between May and June 2020 (670 commits).
After the course, two developers (Gittenburg, Otto-AA) kept maintaining it with
occasional commits until 2022, after which only Dependabot opened PRs. The
upstream GitHub repository records 21 issues and 29 PRs (excluding one 2026 PR from the SSE team), all from these two
developers or Dependabot; the course-period communication is not on GitHub.

## 3. GUIDO run

GUIDO (2024) is the successor of CADOCS presented in the course. It has two
web pages backed by two tools: the **Chatbot** runs csDetector on a GitHub
repository and returns the community smells it detects, and the **Culture
Inspector** computes the cultural dispersion of a team from the countries of
its members (Hofstede's six dimensions). GUIDO does not use a questionnaire:
its only inputs are the repository URL (with an optional start date) and the
team composition declared on the second page.

### Setup

| Item | Value |
|---|---|
| Date of the run | 2026-12-06, 14:45–15:50 CET |
| Images | `benedettoscala/guido-backend:1.0` (`sha256:3bb1fa76…`) and `benedettoscala/guido-frontend:1.0` (`sha256:12ccd53a…`), x86-64, published 2024-07-15 |
| Launcher | [`guido_run.ps1`](guido_run.ps1) (Docker Desktop 29.5.3, Windows 11) |
| GitHub token | Classic PAT of varos151 with the scopes `repo`, `write:discussion`, `project`, `user` (kept in a git-ignored `.env`) |
| Repository analysed | `https://github.com/Vincenzo2002/CardWiki---SSE-Version`, branch `master`, HEAD `c5bd28c5` (2026-12-02) |
| Operator | varos151, on behalf of the team |

```powershell
.\sse-reports\baseline\guido\guido_run.ps1 -Action start   # then open http://localhost:3000
.\sse-reports\baseline\guido\guido_run.ps1 -Action stop
```

The course material shows `docker pull benedettoscala/guido-backend` without a
tag. That fails: the x86 images have no `latest` tag, only `1.0`.

**Workaround applied.** In the 1.0 backend image, csDetector clones every
repository with `--branch=main` (`/app/repoLoader.py`). CardWiki's default
branch is `master`, so the first run failed with `git clone ... exit code 128`.
`guido_run.ps1` removes that argument from the container's copy of
`repoLoader.py` before starting it, so git clones the default branch. Nothing
else in GUIDO is changed.

### Inputs

| Page | Input |
|---|---|
| Chatbot, run 1 | `Which community smells are in the repository https://github.com/Vincenzo2002/CardWiki---SSE-Version?` (full history, 2020-04-22 → 2026-12-02) |
| Chatbot, run 2 | Same question `after 12/10/2026`, i.e. the SSE period only (from 2026-10-12). The date must be written day first; see [`chatbot-answers.md`](chatbot-answers.md#date-format) |
| Culture Inspector | Italy: 2 members, Spain: 1 member. Geographical dispersion: *"All members of the community work in the same location"* (the whole team works in Salerno). Request: [`culture-inspector/request.json`](culture-inspector/request.json) |

## 4. GUIDO outputs

### Chatbot (csDetector)

| Community smell reported | Full history | SSE period (from 2026-10-12) | GUIDO mitigation strategies (stars = GUIDO rating) |
|---|:-:|:-:|---|
| BCE Black-cloud Effect | ✔ | ✔ | Create communication plan ★★★; restructure the community ★★; social sanctioning mechanism ★★ |
| PDE Prima-donnas Effect | ✔ | ✔ | – |
| SV Sharing Villainy | ✔ | – | – |
| RS Radio Silence | – | ✔ | Create communication plan ★★★; restructure the community ★★; mentoring ★★; cohesion exercising ★★; social-rewarding mechanism ★★; monitoring ★ |
| TF Truck Factor Smell | ✔ | ✔ | – |
| UI Unhealthy Interaction | ✔ | ✔ | – |
| TC Toxic Communication | ✔ | ✔ | – |

csDetector only reports whether a smell is present; it gives no severity
score. The verdicts come from ten decision trees over the metrics below.

| Metric (csDetector) | Full history | SSE period |
|---|---|---|
| Commits / authors (e-mail identities) | 826 / 11 | 94 / 4 (3 people: Vincenzo2002 uses two e-mail addresses) |
| Commit communities / truck-factor coverage (`commitCentrality_TFC`) | 2 / 88.6 % | 1 / 100 % |
| PRs / PR comments (mean per PR) | 29 / 2 (0.07) | 29 / 2 (0.07) |
| Issues / issue comments | 10 / 0 | 10 / 0 |
| Toxicity of PR and issue comments | 0 % | 0 % |
| Commit message sentiment (mean, −1…+1; negative messages) | +0.006; 122 | −0.064; 16 |
| PR network betweenness | Vincenzo2002 0.58, domenicofortunato2401 0.08, others 0 | same |

PR and issue metrics are identical in both runs because the start date only
filters commits, and every PR and issue in the fork is from the SSE period.

Raw output: [`chatbot-answers.md`](chatbot-answers.md) (verbatim answers),
[`csdetector/full-history/`](csdetector/full-history/) and
[`csdetector/since-2026-10-12/`](csdetector/since-2026-10-12/) (`results_0.csv`
plus the metric files). Screenshots:
[`chatbot-full-history.jpg`](screenshots/chatbot-full-history.jpg),
[`chatbot-since-2026-10-12-1.jpg`](screenshots/chatbot-since-2026-10-12-1.jpg),
[`chatbot-since-2026-10-12-2.jpg`](screenshots/chatbot-since-2026-10-12-2.jpg).

### Culture Inspector

Hofstede scores used by GUIDO: Italy PDI 50, IDV 53, MAS 70, UAI 75, LTO 39,
IND 30; Spain PDI 57, IDV 67, MAS 42, UAI 86, LTO 47, IND 44. The dispersion is
the standard deviation of the members' scores (low below 25, high from 25).

| Dimension | Dispersion | Level | Smell named by GUIDO |
|---|---|---|---|
| Power Distance (PDI) | 3.3 | low | – |
| Individualism (IDV) | 6.6 | low | Radio Silence |
| Masculinity (MAS) | 13.2 | low | – |
| Uncertainty Avoidance (UAI) | 5.2 | low | – |
| Long Term Orientation (LTO) | 3.8 | low | – |
| Indulgence (IND) | 6.6 | low | – |
| Geographical dispersion | 0 | – | – |

Raw output: [`culture-inspector/response.json`](culture-inspector/response.json).
Screenshots: [`culture-inspector-input.jpg`](screenshots/culture-inspector-input.jpg),
[`culture-inspector-results-1.jpg`](screenshots/culture-inspector-results-1.jpg),
[`culture-inspector-results-2.jpg`](screenshots/culture-inspector-results-2.jpg).

The team is culturally homogeneous and co-located, so culture and geography
are unlikely sources of social debt. The Radio Silence note on the IDV card
does not depend on the dispersion level: GUIDO prints it at any level. The
2022 study behind these messages found *fewer* smells as IDV dispersion grows,
so this note does not indicate a cultural risk for this team (see the course
material, "GUIDO: From a Study to the Messages of the Tool").

## 5. Findings from repository evidence, checked against GUIDO

These findings come from the SSE fork's pull requests, reviews and issues
(collected before the GUIDO run). The **GUIDO** line under each one says
whether the tool confirms it.

### F1. Reviews leave no written trace

- 29 PRs, 2 conversation comments and 0 inline review comments in total.
- Of 25 merged PRs, 18 have at least one human approval; none of these
  approvals contains a comment or requested change.
- The only written review feedback came from the Copilot bot (#19, #33).

**GUIDO: confirmed.** csDetector measures 2 PR comments across 29 PRs and 0
comments on 10 issues, and reports **Unhealthy Interaction** (slow, light and
brief discussions) and **Black-cloud Effect** (no structured communication)
in both runs, plus **Sharing Villainy** over the full history.

**Impact.** Decisions and the reasons for changes are not visible on the
platform, so they are lost when the chat history is not at hand. Approvals
without comments may hide whether the change was actually reviewed. This is
consistent with weak knowledge sharing in the team.

**Proposed mitigation.** Require at least one comment per review that names
what was checked (for example, rerunning the measurement or reading the
report), by adding a "Reviewer checklist" section to the PR template.
Summarise in the PR any decision taken in the chat. This moves the reasoning to
where the code and results are.

### F2. Some PRs are merged without human review

- 7 of 25 merged PRs had no human approval: #6, #8, #11, #34, #35 and #39 had
  no review at all, #33 only a bot review. All were opened by the coordinator.
- Several merged within minutes of being opened: #8 (0.1 h), #34 (0.1 h),
  #39 (0.0 h).

**GUIDO: not measured directly.** csDetector does not read review approvals,
so no smell maps to this finding. The closest is **Prima-donnas Effect**
(collaboration that does not accept changes from other members), but its
metrics do not show that link, so it does not confirm the finding.

**Impact.** Changes to reports and documentation reach `master` without a
second reader. The rest of the team may not know what changed, which can lead
to inconsistencies in the final report.

**Proposed mitigation.** Enable branch protection on `master` that requires one
approval from another member. For urgent documentation fixes, agree on a short
review window (for example, 24 hours) instead of merging immediately.

### F3. Coordination and contribution are concentrated in one member (potential)

- The coordinator opened all 10 issues, 18 of 29 PRs and made about 78 % of the
  commits in the SSE period.
- Issues have no comments: assignments are created but not discussed on GitHub.

**GUIDO: confirmed.** In the SSE period csDetector reports **Truck Factor
Smell** and **Radio Silence** (one member mediates every formal
interaction). In the PR network, Vincenzo2002 is the only real bridge
between members (betweenness 0.58; domenicofortunato2401 0.08, the rest 0).
The commit network does not show this, since all three members are fully
connected there. The finding moves from *potential* to *reported by the
tool*. It still partly reflects a deliberate coordinator role.

**Impact.** The project depends on one person for planning and for a large
part of the work (truck-factor risk). If this member is unavailable, the
others lack the overview of open tasks and decisions. This partly reflects a
deliberate coordinator role and the different size of tasks, so it is a
potential issue rather than a confirmed smell.

**Proposed mitigation.** Rotate the creation and review of issues, and keep a
short shared status (for example, a GitHub Project board or a weekly note in an
issue) so that every member can see the state of all tasks.

### F4. The original community decayed after the course (context)

- 91 % of upstream commits (670 of 740) happened in two months; activity stopped after
  2022, apart from Dependabot.

**GUIDO: consistent.** Over the full history, csDetector finds two separate
commit communities (the original developers and the SSE team, 11 e-mail
identities in total) and reports **Truck Factor Smell** and **Sharing
Villainy**, which disappears when only the SSE period is analysed.

**Impact.** No maintainer is available to answer questions about the original
design, so the SSE team relies on reverse engineering (issue #9,
[architecture document](../../../docs/architecture-cardwiki.md)).

**Proposed mitigation.** Not applicable to the original community. For the
fork, keep architecture and measurement documentation up to date so that future
contributors do not depend on the current team.

### F5. Smells reported by GUIDO without supporting evidence

- **Toxic Communication** is reported in both runs, but the toxicity of PR and
  issue comments is 0 % and there are only 2 comments. Commit messages are
  close to neutral (mean sentiment −0.06 in the SSE period).
- **Prima-donnas Effect** is reported in both runs with no observable
  counterpart: no PR was rejected or reverted because of another member's
  change.

**Assessment.** Both are treated as likely false positives. csDetector's
decision trees were trained on large open-source projects. With 3 members and
almost no written discussion, many metrics are zero or undefined (csDetector
logs `No value for ... defaulting to 0`), and the trees may misclassify such
input. No mitigation is proposed for these two smells. They should be checked
again in the follow-up run.

### Summary of mitigations

GUIDO's top-rated strategy for both Black-cloud Effect and Radio Silence is a
**communication plan** (★★★). For this team it combines the mitigations of F1
and F3:

1. Record decisions on GitHub: one comment per review naming what was checked,
   and a summary in the PR or issue of any decision taken in the private chat
   (F1).
2. Require one approval from another member before merging into `master` (F2).
3. Rotate issue creation and reviews, and keep a shared status board or weekly
   status issue so that coordination does not go through one person (F3; GUIDO:
   *restructure the community*, *monitoring*).

## 6. Limitations

- Most team communication happens in a private chat that is not analysed.
  Repository data therefore underestimates discussion; the findings concern
  what is visible on the platform.
- The team has three members working for about seven weeks, so statistics
  about distribution of work are not meaningful beyond description.
- Differences in commit and PR counts also reflect task size and personal
  commit style, not only participation.
- The upstream course-period communication (May–June 2020) is not on GitHub.
- GUIDO is a research prototype: its verdicts are those of csDetector, which
  was validated on large GitHub projects, not on a three-person student team.
  It reports presence only, without severity or confidence.
- csDetector identifies authors by e-mail address, so Vincenzo2002 counts as two
  authors. Bots (fossabot, Copilot) appear as nodes in the PR network.
- csDetector's two "time zones" are winter and summer time in Italy
  (UTC+1 / UTC+2), not geographical distribution.
- The Culture Inspector uses national scores as a stand-in for each person's
  culture. Its input (countries, co-location) is declared by the team, not
  measured.
- The analysis depends on the date it is run: the repository HEAD analysed
  was `c5bd28c5` (2026-12-02).
- **Token exposure.** GUIDO passes the GitHub token to csDetector as a URL
  parameter, so it appears in plain text in the backend container log. The log
  is not stored in this directory, the containers are removed after use, and
  the token is revoked after the analysis.

## 7. Use as a baseline

To evaluate the mitigations later, repeat the GUIDO run with
[`guido_run.ps1`](guido_run.ps1) and the same images, ask the Chatbot the same
dated question (`after 12/10/2026`), and store the results under
`sse-reports/sse-improvements/guido/`. Then compare:

- the set of smells reported for the SSE period (baseline: BCE, PDE, RS, TF,
  UI, TC);
- the csDetector metrics in section 4: PR and issue comments, PR network
  betweenness, truck-factor coverage;
- the indicators from [`sse-team-pull-requests.csv`](sse-team-pull-requests.csv):
  share of merged PRs with human approval, review comments per PR, and the
  distribution of issues and PRs across members.

The Culture Inspector result only changes if the team composition changes.
