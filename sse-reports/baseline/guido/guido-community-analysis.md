# Baseline community analysis with GUIDO

## 1. Goal and scope

The analysis assesses how the development team collaborates and
communicates, looks for *community smells* (recurring collaboration
problems) and proposes mitigations.

- **Repository analysed:** the SSE fork,
  `Vincenzo2002/CardWiki---SSE-Version`, as of 2026-12-02.
- **Team analysed:** the SSE team (3 members), from 2026-10-12 to 2026-12-02.
- **Original CardWiki community:** described for context only, because it is
  no longer active and its communication is not on GitHub.

## 2. The team

| Member | Role | Commits in the SSE period | PRs opened | Issues opened |
|---|---|---|---|---|
| Vincenzo2002 | Coordinator; JMH, Creedengo, EcoIndex, Website Carbon, FOSSA | 73 | 18 | 10 |
| domenicofortunato2401 | JMeter, GreenIT, baseline sustainability analysis | 8 | 7 | 0 |
| varos151 | EnergiBridge, backend performance, GUIDO | 13 | 3 | 0 |

**Coordinator role.** The coordinator plans the tasks, opens and assigns the
issues, set up the repository workflow and takes part in reviews. Since the
coordinator also carries out several analyses, many interactions go through
them (see F3).

Work is organised with one branch and one pull request per change.
Day-to-day coordination happens in a private group chat, which is not part of
the analysis.

**Original community.** CardWiki was developed by six students at TU Wien:
670 of its 740 commits date from May and June 2020. The last commit by a
developer is from 2020-09-21; after that there are only automated Dependabot
PRs, until 2022.

## 3. How GUIDO was used

GUIDO 1.0 was run locally with Docker on 2026-12-06, using the script
[`guido_run.ps1`](guido_run.ps1), on the repository at commit `c5bd28c5`
(2026-12-02). It has two tools:

- **Chatbot (csDetector):** analyses the GitHub repository and reports which
  community smells are present. It was queried twice:
  1. on the **full history** of the repository, which also contains the
     commits of the original developers;
  2. on the **SSE period only**, from 2026-10-12.
- **Culture Inspector:** estimates the cultural differences in the team from
  the members' countries: 2 from Italy and 1 from Spain, all in Salerno.

GUIDO needed a small fix to run: the tool looks for the `main` branch, while
CardWiki uses `master`. The script applies the fix automatically.

## 4. GUIDO results

### Community smells reported

| Smell | Meaning | Full history | SSE period |
|---|---|:-:|:-:|
| Black-cloud Effect (BCE) | Poorly structured communication | ✔ | ✔ |
| Unhealthy Interaction (UI) | Few, short and slow discussions | ✔ | ✔ |
| Truck Factor (TF) | Knowledge concentrated in few people | ✔ | ✔ |
| Radio Silence (RS) | One person mediates all interactions | – | ✔ |
| Sharing Villainy (SV) | Little exchange of information | ✔ | – |
| Prima-donnas Effect (PDE) | Resistance to other members' changes | ✔ | ✔ |
| Toxic Communication (TC) | Toxic communication | ✔ | ✔ |

GUIDO only reports whether a smell is present, not how severe it is. For
Black-cloud Effect and Radio Silence it also suggests mitigation strategies:
the top-rated one (★★★) is to **create a communication plan**; others include
*restructure the community* (★★) and, for Radio Silence, *monitoring* (★).

Main data measured in the SSE period:

- 29 PRs with only **2 comments** in total; 10 issues with no comments;
- **comment toxicity: 0 %**;
- in the PR network, **Vincenzo2002 is the main link** between members.

### Cultural differences

The team's cultural differences are **low** in all six dimensions considered,
and the team works in the same place. Culture and distance are therefore
unlikely sources of problems.

The full outputs are saved in this folder: chatbot answers
([`chatbot-answers.md`](chatbot-answers.md)), csDetector files
([`csdetector/`](csdetector/)), Culture Inspector results
([`culture-inspector/`](culture-inspector/)) and
[`screenshots/`](screenshots/).

## 5. Issues found and mitigations

The smells reported by GUIDO were compared with the actual PR, review and
issue data; this comparison leads to five points.

### F1. Reviews leave no written trace

18 of the 25 merged PRs were approved, but no approval contains comments.
The reasons for decisions stay in the chat and may be lost.
*GUIDO confirms it* (Unhealthy Interaction, Black-cloud Effect).

**Mitigation:** add a reviewer checklist to the PR template, with at least
one comment on what was checked, and record in the PR any decision taken in
the chat.

### F2. Some PRs are merged without review

7 of the 25 merged PRs had no approval from another member, and some were
merged a few minutes after being opened. *GUIDO does not measure this*: the
issue emerges only from the repository data.

**Mitigation:** protect the `master` branch by requiring approval from
another member before merging.

### F3. Coordination and work concentrated in one person

The coordinator opened all the issues, 18 of the 29 PRs and about 78 % of
the commits. *GUIDO confirms it* (Truck Factor, Radio Silence). This is
partly intended, given the coordinator role, but it remains a risk: if that
person is unavailable, the others lose the overall picture.

**Mitigation:** rotate the creation and review of issues and keep a shared
task status (for example, a GitHub Projects board).

### F4. The original community faded out (context)

After the course the original project was abandoned, so the SSE team cannot
ask the authors for clarification and relies on reverse engineering.
*GUIDO is consistent* with this picture (Truck Factor and Sharing Villainy
over the full history).

**Mitigation:** keep the fork's documentation up to date, so that future
contributors do not depend on the current team.

### F5. Likely false positives

**Toxic Communication** and **Prima-donnas Effect** are not supported by the
data: toxicity is 0 % and no PR was rejected or reverted because of another
member's changes. With a three-person team and very little written
discussion, many metrics are zero and the tool may be wrong. No mitigations
are proposed, but the two smells should be checked again in the next GUIDO
run.

### Summary

Together, the mitigations form a **communication plan**, the strategy GUIDO
rates as most effective:

1. leave a written trace of reviews and decisions (F1);
2. require approval from another member before merging (F2);
3. spread coordination and make the task status visible (F3), in line with
   the *restructure the community* and *monitoring* strategies suggested by
   GUIDO.

**Status of the mitigations:** for now they are **proposals only** and have
not yet been applied. Their effect can be assessed only after they are
introduced and the analysis is repeated (section 7).

## 6. Limitations

- Communication in the private chat is not analysed: the results only cover
  what is visible on GitHub.
- The team is small and the period short (about seven weeks), so the numbers
  are descriptive.
- GUIDO is a research prototype designed for large projects: this is why
  every result was checked against the data.
- The Culture Inspector uses each country's average scores as a proxy for
  individual culture, and its inputs (countries, same location) are declared
  by the team, not measured.
- The original team's communication during the course is not on GitHub.
- GUIDO shows the GitHub token in plain text in the container log: the
  containers are removed after use and, according to the operator, the token
  has been revoked.

## 7. How to repeat the analysis

To check the effect of the mitigations, run GUIDO again with the same script
and the same question on the SSE period, save the results in
`sse-reports/sse-improvements/guido/` and compare:

- the smells reported (current baseline: BCE, PDE, RS, TF, UI, TC);
- the number of PR and issue comments;
- the share of merged PRs approved by another member;
- the distribution of issues and PRs across members.
