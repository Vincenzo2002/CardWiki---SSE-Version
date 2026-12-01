# Notice

## CardWiki

This repository is an adaptation of [CardWiki](https://github.com/cardwiki/cardwiki),
developed in 2020 by its original authors as a student project at TU Wien.
The original project does not specify a licence, so its code remains under
the copyright of its authors and is **not** covered by [LICENSE](LICENSE).

The changes made by the CardWiki SSE contributors are licensed under the MIT
License in [LICENSE](LICENSE). The history of each file is available in Git.

## Third-party software

CardWiki uses open source libraries under their own licences.

**Frontend.** The production build (`npm run build:prod`) generates
`3rdpartylicenses.txt` with the licences of all libraries included in the
bundle. The deployed site links to it from the footer.

**Backend.** The backend uses Spring Boot, Hibernate and other libraries,
mainly under the Apache-2.0, MIT, BSD and EPL licences. Where a library
offers a choice of licences, CardWiki uses it under the licence listed below.

| Library | Licence used |
| --- | --- |
| Logback (`logback-classic`, `logback-core`) | EPL-1.0 |
| H2 Database Engine | EPL-1.0 |
| Jakarta Annotation API, Jakarta Transaction API | EPL-2.0 |
| Jakarta Persistence API | EPL-2.0 |
| JAXB API and runtime, TXW2, istack, stax-ex, JavaMail, JavaBeans Activation API | CDDL-1.1 |
| Jakarta Activation | EDL-1.0 (BSD-3-Clause) |
| Jakarta Validation API, FastInfoset, Liquibase | Apache-2.0 |
| Hibernate Commons Annotations | LGPL-2.1-or-later (used unmodified) |

The full list of backend dependencies and their licences is in the FOSSA
report under [`sse-reports/`](sse-reports/).
