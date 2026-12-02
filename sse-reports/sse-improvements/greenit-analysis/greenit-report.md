# GreenIT-Analysis: frontend pages (baseline vs improvements)

This report summarises the GreenIT-Analysis results for six CardWiki pages,
before and after the frontend changes introduced in commit `3e466528`
(2026-11-04). It replaces the previous per-page reports.

## Measurement environment

- Angular frontend built in production mode with
  `NODE_OPTIONS=--openssl-legacy-provider npm run build:prod`.
- Frontend served locally with `npx serve -s dist/cardwiki -l 4200`.
- Spring Boot backend running with the `dev` profile.
- GreenIT-Analysis with the best-practice analysis enabled.

All measurements were taken locally. They do not describe the GitHub Pages
deployment, whose server sets its own headers.

## Analysed pages

| Page | URL | Baseline screenshot | Final screenshot |
| --- | --- | --- | --- |
| About | `/about` | [About.png](../../baseline/greenit-analysis/About.png) | [About_modified.png](About_modified.png) |
| Categories | `/categories` | [Categories.png](../../baseline/greenit-analysis/Categories.png) | [Categories_modified.png](Categories_modified.png) |
| Decks (search) | `/search` | [Decks.png](../../baseline/greenit-analysis/Decks.png) | [Decks_modified.png](Decks_modified.png) |
| Formatting Cards | `/help/markdown-syntax#markdown` | [FormattingCards.png](../../baseline/greenit-analysis/FormattingCards.png) | [FormattingCards_modified.png](FormattingCards_modified.png) |
| Users | `/users` | [Users.png](../../baseline/greenit-analysis/Users.png) | [Users_modified.png](Users_modified.png) |
| Super Large Test Deck | `/decks/4` | [SuperTestDeck.jpeg](../../baseline/greenit-analysis/SuperTestDeck.jpeg) | [SuperDeck_modified.png](SuperDeck_modified.png) |

All URLs refer to `http://localhost:4200`.

## Changes implemented

1. **Component styles moved to the global stylesheet.** The styles of the
   `toasts-container` and `markdown-syntax` components were moved into
   `frontend/src/styles.scss`, and their `styleUrls` references and CSS files
   were removed. The number of `style` elements in the DOM decreased from 3 to 1
   (the remaining element was empty).
2. **Print stylesheet.** `frontend/src/assets/print.css` was added and linked in
   `frontend/src/index.html` with `media="print"`, replacing the `@media print`
   rule in the global stylesheet. The file is minified.
3. **Cache-Control for the local server.** `frontend/serve.json`, copied into
   the build directory, sets:
   - `index.html`: `no-cache`;
   - hashed JavaScript and CSS files: `public, max-age=31536000, immutable`;
   - files under `assets/`: `public, max-age=86400`.

   The headers were checked with `curl` and in the Chrome DevTools Network panel.

The changes are common to all pages; no page-specific changes were made.

## Results

| Page | EcoIndex before | EcoIndex after | Change | Grade after | Water after (cl) | GHG after (gCO₂e) | DOM before → after |
| --- | ---: | ---: | ---: | :---: | ---: | ---: | ---: |
| About | 90.05 | 95.00 | +4.95 | A | 1.65 | 1.10 | 95 → 75 |
| Categories | 93.13\* | 95.98 | +2.85\* | A | 1.62 | 1.08 | 138 → 64 |
| Decks (search) | 90.32 | 95.18 | +4.86 | A | 1.64 | 1.10 | 86 → 73 |
| Formatting Cards | 85.83\*\* | 86.21 | +0.38 | A | 1.91 | 1.28 | 333 → 329 |
| Users | 90.64 | 95.36 | +4.72 | A | 1.64 | 1.09 | 94 → 71 |
| Super Large Test Deck | 58.44 | 63.05 | +4.61 | C | 2.61 | 1.74 | 1,058 → 1,048 |

\* The Categories baseline shows 0 requests and 0 KB, so it is not a reliable
reference. Its change is indicative only.

\*\* The saved Formatting Cards baseline screenshot shows EcoIndex 82.79, with 7
requests, 333 DOM elements, and 3 HTTP errors. The comparison uses a later
baseline of 85.83 with no HTTP errors, which is not saved in the repository.
Against the saved screenshot, the change would be +3.42.

Before the changes, the pages showed 7 to 16 requests (except Categories). In
all final screenshots, GreenIT shows 0 requests and 0 KB. These values are
reported as displayed; they do not show that the pages stopped transferring
data, so request counts and page sizes are not compared.

## Best practices

| Check | Before (most pages) | After |
| --- | --- | --- |
| Compress resources | Failed (0% compressed) | Passed |
| Externalize CSS and JS | Failed (6–19 inline items) | Passed |
| Minified CSS and JS | Failed (5/6 not minified) | Passed |
| Provide print stylesheet | Failed | Passed |
| Use HTTP/2 | Failed (all resources on HTTP/1) | Passed |
| Use standard fonts | Failed on Formatting Cards, warning on Super Large Test Deck | Passed |

All other checks (Cache-Control, domains, image resizing, HTTP errors, request
count, unnecessary images, cookies, redirects, bitmap and SVG optimisation,
social buttons, stylesheet count) were already passing, except the 3 HTTP errors
in the first Formatting Cards baseline. After the changes, every check is green
on all six pages. On Super Large Test Deck, "Externalize CSS and JS" still lists
2 inline items, although the check passes.

## Conclusions and limitations

- Every GreenIT best-practice check is green on the six pages, and every final
  EcoIndex is higher than its baseline. The largest gains (about +4.6 to +5.0
  points) are on About, Decks, Users, and Super Large Test Deck.
- The Categories and Formatting Cards comparisons depend on the baselines noted
  above and should not be used as quantitative evidence.
- Super Large Test Deck remains in grade C with 1,048 DOM elements, far more than
  the other pages (64 to 329). The DOM size is a possible cause, but it was not
  investigated, and the page was not changed further.
- The results describe a local server configured with `serve.json`. They do not
  show the effect on the GitHub Pages deployment, and EcoIndex values are
  estimates, not energy measurements.
