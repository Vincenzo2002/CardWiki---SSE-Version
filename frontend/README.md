# 🖥️ CardWiki Frontend

Angular application of CardWiki. Run all commands from `frontend/`, which
contains `package.json`.

## 🛠️ Requirements

Use **Node.js 14.21.3** with its bundled **npm 6.14.18**, as pinned in the
repository's `.nvmrc`. With nvm installed, run `nvm install` and `nvm use` from
the repository root.

- **Apple Silicon:** Node 14 and Cypress 4 run under Rosetta. If Cypress fails
  to install and you only need the app, skip its binary with
  `CYPRESS_INSTALL_BINARY=0 npm ci` (in PowerShell, set
  `$env:CYPRESS_INSTALL_BINARY = '0'` first). End-to-end tests then need a
  separate Cypress installation.
- **Newer Node versions** may need `NODE_OPTIONS=--openssl-legacy-provider`
  (for `ERR_OSSL_EVP_UNSUPPORTED`) and `npm install --legacy-peer-deps`. Prefer
  the pinned version.

## ▶️ Run

```sh
npm ci
npm start
```

`npm ci` installs the versions in `package-lock.json` and creates the ignored
`src/environments/config.prod.ts`. Open `http://localhost:4200`; the app reloads
when source files change. The frontend calls the backend at
`http://localhost:8080` (`src/environments/config.ts`), so start the backend
with the `dev` profile as described in the [backend README](../backend/README.md).

To generate a component or another Angular element, run
`npm run ng -- generate component <name>` (or `directive`, `pipe`, `service`, …).

## 🚀 Build and deployment

Run `npm run build`, or `npm run build:prod` for a production build. The output
goes to `dist/`. Configure the web server with the header
`content-security-policy: script-src 'self'; object-src 'none';`.

### GitHub Pages

The [`deploy-pages.yml`](../.github/workflows/deploy-pages.yml) workflow
deploys only the frontend, with the base path `/CardWiki---SSE-Version/`. It
copies `index.html` into a directory for each path in its `routes` array, so
these pages return HTTP 200, which EcoIndex requires. Use URLs with a trailing
slash, for example:

```text
https://vincenzo2002.github.io/CardWiki---SSE-Version/about/
https://vincenzo2002.github.io/CardWiki---SSE-Version/search/
https://vincenzo2002.github.io/CardWiki---SSE-Version/help/markdown-syntax/
```

Check a page before analysing it; the response should be HTTP 200 with
`text/html`:

```sh
curl -sS -L -o /dev/null -w 'HTTP: %{http_code}\nType: %{content_type}\n' \
  https://vincenzo2002.github.io/CardWiki---SSE-Version/about/
```

To analyse a dynamic route, add a concrete path (e.g. `decks/123`) to `routes`
and redeploy. Keep in mind that:

- the deployed frontend still calls a backend at `http://localhost:8080`, so
  pages that load data show no data without a public backend;
- EcoIndex has no logged-in session, so protected routes show the login page.

## 🌍 SSE analyses

Save the Website Carbon, EcoIndex and GreenIT-Analysis results under
`sse-reports/`, as described in the [reports guide](../sse-reports/README.md),
and follow the [branch workflow](../README.md#branches-and-improvements).
