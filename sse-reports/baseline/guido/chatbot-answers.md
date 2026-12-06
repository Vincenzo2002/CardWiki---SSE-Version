# GUIDO Chatbot answers (2026-12-06)

Verbatim text of the answers shown by the GUIDO Chatbot page
(`http://localhost:3000/chatbot`). Each message is independent: the chat has
no memory. Screenshots are in [`screenshots/`](screenshots/); the csDetector
metrics behind each answer are in [`csdetector/`](csdetector/).

## Run 1 – full history

**Question:** `Which community smells are in the repository https://github.com/Vincenzo2002/CardWiki---SSE-Version?`

**Answer** (14:46 CET, HTTP 200 after 67 s; metrics in
[`csdetector/full-history/`](csdetector/full-history/)):

> These are the community smells we were able to detect in the repository https://github.com/Vincenzo2002/CardWiki---SSE-Version:
>
> **BCE Black-cloud Effect** – Information overload due to lack of structured communications or cooperation governance.
> Some possible mitigation strategies are: Create communication plan (★★★), Restructure the community (★★), Introduce a Social sanctioning mechanism (★★)
>
> **PDE Prima-donnas Effect** – A team of people is unwilling to respect external changes from other team members due to inefficiently structured collaboration within a community.
>
> **SV Sharing Villainy** – Cause of a lack of information exchange activities, team members share essential knowledge such as outdated, wrong and unconfirmed information.
>
> **TF Truck Factor Smell** – Risk of significant knowledge loss due to the turnover of developers resulting from the fact that project information and knowledge are concentrated in a minority of the developers.
>
> **UI Unhealthy Interaction** – Long delays in stakeholder communications cause slow, light and brief conversations and discussions.
>
> **TC Toxic Communication** – Toxic interactions and conflicting opinions among developers could push them to leave the project.

## Run 2 – SSE period only (from 2026-10-12)

**Question:** `Which community smells are in the repository https://github.com/Vincenzo2002/CardWiki---SSE-Version after 12/10/2026?`

**Answer** (14:47 CET, HTTP 200 after 16 s; repeated at 15:48 CET with the
same result; metrics in [`csdetector/since-2026-10-12/`](csdetector/since-2026-10-12/)):

> These are the community smells we were able to detect in the repository https://github.com/Vincenzo2002/CardWiki---SSE-Version starting from 2026-10-12:
>
> **BCE Black-cloud Effect** – Information overload due to lack of structured communications or cooperation governance.
> Some possible mitigation strategies are: Create communication plan (★★★), Restructure the community (★★), Introduce a Social sanctioning mechanism (★★)
>
> **PDE Prima-donnas Effect** – A team of people is unwilling to respect external changes from other team members due to inefficiently structured collaboration within a community.
>
> **RS Radio Silence** – One member interposes herself into every formal interaction across more sub-communities with little flexibility to introduce other channels.
> Some possible mitigation strategies are: Restructure the community (★★), Create communication plan (★★★), Mentoring (★★), Cohesion exercising (★★), Monitoring (★), Introduce a social-rewarding mechanism (★★)
>
> **TF Truck Factor Smell** – Risk of significant knowledge loss due to the turnover of developers resulting from the fact that project information and knowledge are concentrated in a minority of the developers.
>
> **UI Unhealthy Interaction** – Long delays in stakeholder communications cause slow, light and brief conversations and discussions.
>
> **TC Toxic Communication** – Toxic interactions and conflicting opinions among developers could push them to leave the project.

### Date format

The date must be written **day first** (`12/10/2026` = 12 October 2026), even
though the course material describes it as MM/DD/YYYY. The first attempt,
`after 10/12/2026`, was read as 10 December 2026 (`start=2026-12-10` in the
backend log). That date is after the last commit, so csDetector had no data
and the page showed `Errore nella risposta del server.`
