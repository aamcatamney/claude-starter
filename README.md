# claude-starter

[![CI](https://github.com/aamcatamney/claude-starter/actions/workflows/ci.yml/badge.svg)](https://github.com/aamcatamney/claude-starter/actions/workflows/ci.yml)
[![.NET 11](https://img.shields.io/badge/.NET-11-512BD4?logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/)
[![Angular 22](https://img.shields.io/badge/Angular-22-DD0031?logo=angular&logoColor=white)](https://angular.dev/)
[![PostgreSQL 19](https://img.shields.io/badge/PostgreSQL-19-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<!-- TEMPLATE:START -->
**A .NET 11 + Angular 22 starter with the boring parts finished — and built to be extended with Claude Code.**

Sign-up, sign-in, email verification, password reset, passkeys, an admin bootstrap, migrations, tests against a real database, and a container that publishes itself on every merge. Skip the first month of every project and start on the part that's actually yours.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/login-dark.png">
    <img alt="The sign-in page" src="docs/screenshots/login-light.png" width="720">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/aamcatamney/claude-starter/generate"><b>Use this template →</b></a>
  &nbsp;·&nbsp;
  <a href="#getting-started">Run it locally</a>
  &nbsp;·&nbsp;
  <a href="#built-for-claude-code">Why Claude Code</a>
</p>

## What you get

**Authentication that's actually done**
- Cookie sign-in with antiforgery protection, and rate limiting on every auth route
- Registration closed by default — the first account comes from a one-time link logged at startup and becomes the administrator
- Email verification and password reset, with links stored hashed and usable once (turn on SMTP and they appear)
- Passkeys (WebAuthn) behind one setting
- Sign-ins that survive restarts and scale-out: Data Protection keys live in Postgres

**Data without ceremony**
- PostgreSQL 19 through Dapper + Npgsql repositories — plain SQL, no EF Core
- Migrations are numbered `.sql` files, applied on startup by DbUp

**Shipping, from the first merge**
- One project, one container
- Every merge to `main` builds the image, pushes it to GHCR, and cuts a CalVer GitHub release
- OpenTelemetry metrics over OTLP when you want them

**A frontend you can brand**
- Angular 22 with signals and standalone components, styled through a neutral token layer
- Light and dark themes, held to WCAG AA

**Tests you can trust**
- Integration tests against real Postgres via Testcontainers, isolated per collection so they run in parallel
- Unit tests, Vitest on the client, and Playwright end-to-end — WebAuthn ceremonies included

## Built for Claude Code

Most starters are written for a human to read once. This one is also written for the agent you'll build the rest with.

- **[`CLAUDE.md`](CLAUDE.md) sets the rules of the house** — Dapper not EF, no Swagger, one Minimal API endpoint per file, migrations in a folder, keep the README current — so new code arrives in the shape of the old.
- **[`ClientApp/CLAUDE.md`](ClientApp/CLAUDE.md) holds the frontend to a standard** — current Angular idioms, and AXE / WCAG AA as requirements, not aspirations.
- **Decisions are written down where the agent will read them.** Behaviour that looks like a bug — logout ignoring a bad antiforgery token, forgot-password always answering 202 — has an [ADR](docs/adr/) explaining why, so nobody "fixes" it.
- **Every UI change shows up in the pull request.** A seeded, fixed-viewport Playwright capture renders each page in both themes, and `CLAUDE.md` requires a re-capture whenever a page changes.
- **Plan before code.** `CLAUDE.md` asks Claude to interview you about a change before building it, and to keep the glossary and ADRs current as decisions land. See [Working with Claude Code](#working-with-claude-code) for the skills it uses.

<!-- TEMPLATE:END -->
<!-- SCREENSHOTS:START -->
| | |
| --- | --- |
| **Sign in** | **Create account** |
| ![Sign in](docs/screenshots/login-light.png) | ![Create account](docs/screenshots/register-light.png) |
| **Reset password** | **Confirm email** |
| ![Reset password](docs/screenshots/reset-password-light.png) | ![Confirm email](docs/screenshots/verify-email-dark.png) |

Every page is captured in both themes from fixed data — see [docs/screenshots.md](docs/screenshots.md) for the full set and how to regenerate them.
<!-- SCREENSHOTS:END -->

<!-- TEMPLATE:START -->
## Using this template

### Option 1 — "Use this template" button (automatic)

Click **Use this template → Create a new repository**. A `Template bootstrap` GitHub Action runs on the new repo, derives the project name from the repository name (coerced to kebab-case), renames everything, and commits the result as `chore: bootstrap project from template`. Watch it under the **Actions** tab.

The workflow leaves itself in place (a GitHub token can't delete workflow files), but a sentinel check makes it a no-op on every later push. Delete `.github/workflows/template-bootstrap.yml` by hand once you're set up if you'd like it gone.

If your repository name can't be coerced to a valid kebab-case name (`^[a-z][a-z0-9-]{1,49}$`), the workflow fails with a clear error — rename the repo and re-run it from the Actions tab.

> **Runner requirement.** This workflow runs on `[self-hosted, linux, X64]`, like the rest of CI. The generated repository must have a runner with those labels available to it — an org-level runner shared with the new repo, or one registered against it directly. Without one the bootstrap job queues indefinitely and the rename never happens. If the new repo lives outside that runner's scope, change `runs-on` in `.github/workflows/template-bootstrap.yml` to `ubuntu-latest` (or run `./rename-project.sh` locally instead, Option 2 below).

### Option 2 — clone and rename locally

Clone the repo, then rename the project to your own name. The rename scripts replace every `claude-starter` / `claude_starter` placeholder in source + filenames, strip this section, delete `.git/`, clean `bin/` and `obj/`, and self-delete.

**Linux / macOS:**

```bash
./rename-project.sh my-new-app
```

**Windows (PowerShell):**

```powershell
./rename-project.ps1 my-new-app
```

Name must be kebab-case, 2-50 chars, starting with a letter (`^[a-z][a-z0-9-]{1,49}$`). The snake-case form (`my_new_app`) is derived automatically for namespaces and the Postgres database name.

Flags: `--yes` / `-y` skip the confirmation prompt; `--force` bypasses the safety guard that checks you are still in the template directory.

After it finishes:

```bash
git init && git add -A && git commit -m "Initial commit"
cd ClientApp && npm ci
dotnet restore my-new-app.sln
```

---

<!-- TEMPLATE:END -->
A .NET 11 application serving an Angular client from a single project, with cookie authentication, Dapper against PostgreSQL, and SQL migrations applied on startup. Optional SMTP unlocks email verification and password reset.

Everything here is meant to be edited. The palette is neutral so you can brand it, the auth is complete so you can build past it, and the decisions that would otherwise puzzle you are written down in [`docs/adr/`](docs/adr/).

## Stack

- .NET 11, one project (`claude-starter.csproj`)
- PostgreSQL 19, reached through Dapper + Npgsql in a repository pattern — no EF Core
- DbUp migrations, embedded from `Migrations/Scripts/*.sql`
- Cookie authentication, with Data Protection keys persisted in Postgres
- BCrypt.Net-Next for password hashing
- MailKit for SMTP — optional, off by default
- OpenTelemetry metrics, pushed over OTLP — optional, off by default
- Passkeys via Fido2.AspNet (WebAuthn) — optional, off by default
- Angular 22 client in `ClientApp/`, served as static files
- Deployed as a container

## Getting started

You need the .NET 11 SDK, Docker, and Node 22.22.3+ or 24.15.0+ (Angular 22 sets that floor).

```bash
# 1. Postgres
docker compose up -d

# 2. Client dependencies
cd ClientApp && npm ci && cd ..

# 3. Build the client, then run the app — it serves the bundle too
cd ClientApp && npm run build && cd ..
dotnet run
```

The app creates the database if it is missing, then DbUp applies any pending scripts and records them in `schemaversions`. Re-running is idempotent.

There is no seed user, and **registration is closed by default**. While no account exists the application logs a link at startup for creating the first one, which becomes the administrator — see [docs/admin-and-registration.md](docs/admin-and-registration.md).

### Dev loop

Two terminals, same origin — no `ng serve`, no proxy. The .NET host serves the Angular build output from `ClientApp/dist/claude-starter/browser`.

```bash
# Terminal 1 — rebuild the client into dist/ on every change
cd ClientApp
npm run watch

# Terminal 2 — the API, which also serves the client and the SPA fallback
dotnet run
```

`npm ci` installs exactly what `package-lock.json` records, which is what CI does. Reach for `npm install` only when you mean to change dependencies.

### Docker Compose

```bash
docker compose down      # stop, keep data
docker compose down -v   # stop and wipe the volume
```

The volume holds data for one Postgres major version. A volume created by an older version (the template used 17 before 19) won't be read by the new image — wipe it with `docker compose down -v`, or `pg_dump` from the old version and restore into the new one if you need the data.

## First: decide your look and feel

The styling is deliberately neutral — a monochrome palette with no identity ([ADR 0001](docs/adr/0001-neutral-token-layer-with-css-component-classes.md)) — so the template imposes no brand. In a project built from it, that is a placeholder: settle the look and feel before building features, or every page you add will need restyling later.

1. Shape a direction with the [`impeccable`](#working-with-claude-code) skill — ask Claude to design the project's visual identity.
2. Express it in the token layer (see [Frontend styling](docs/frontend-styling.md)); component markup shouldn't need to change.
3. Record it as an ADR that supersedes 0001, and re-capture the screenshots.

`CLAUDE.md` has Claude raise this before any UI work until that ADR exists.

## Working with Claude Code

[`CLAUDE.md`](CLAUDE.md) and [`ClientApp/CLAUDE.md`](ClientApp/CLAUDE.md) are committed and load automatically. The skills `CLAUDE.md` names are not — they are third-party, so install them yourself:

| Skill | What `CLAUDE.md` uses it for | Install |
| --- | --- | --- |
| `grill-with-docs` | Interview you about a plan before building it; keep `CONTEXT.md` and `docs/adr/` current | `npx skills add mattpocock/skills --skill grill-with-docs` |
| `frontend-design` | Visual direction, layout, typography and copy for UI work | `/plugin install frontend-design@claude-plugins-official` inside Claude Code |
| `angular-developer` | Angular APIs, patterns and CLI usage | `npx skills add angular/skills --skill angular-developer --agent claude-code` |
| `impeccable` | Deciding the project's look and feel, then evolving it | `/plugin marketplace add pbakaus/impeccable`, then `/plugin install impeccable@impeccable` |

Without them Claude still follows the rest of `CLAUDE.md`; it just can't load the named skill.

### Recommended: CodeGraph

[CodeGraph](https://github.com/colbymchenry/codegraph) indexes the codebase into a local graph of symbols and call paths, so Claude can pull the relevant source in one call instead of a grep-and-read loop. `CLAUDE.md` tells Claude to use it whenever an index exists and to skip it otherwise.

```bash
npm i -g @colbymchenry/codegraph
codegraph install        # connects it to Claude Code
codegraph init           # in the repo root: create and build the index
```

The index lives in `.codegraph/`, which writes its own `.gitignore` so it stays local to your machine.

## Project structure

```
Program.cs              Wiring: auth, rate limiting, options, SPA fallback
Endpoints/              Minimal API endpoints — one endpoint per file
  Auth/                 Everything under /api/auth
Repositories/           Dapper repositories
Services/
  Auth/                 Password hashing, email links, token cleanup
  Email/                SMTP and no-op senders, options
  Diagnostics/          Metrics options and instruments
  DataProtection/       Postgres-backed key storage
Data/                   Npgsql connection factory, Dapper config
Models/                 Domain types
Migrations/
  DbMigrator.cs         DbUp runner, applied on startup
  Scripts/*.sql         Embedded, applied in name order
ClientApp/              Angular 22 client
scripts/screenshots/    Seed data and Playwright capture
tests/
  claude-starter.UnitTests/
  claude-starter.IntegrationTests/
  e2e/                  Browser tests, including WebAuthn ceremonies
docs/adr/               Decisions worth explaining
```

## API

Every route lives under `/api/auth` and is rate-limited.

| Method | Route | Auth | Purpose |
| --- | --- | --- | --- |
| POST | `/api/auth/register` | — | Create an account; 403 while registration is closed unless a bootstrap invite is presented |
| POST | `/api/auth/login` | — | Sign in; sets auth and `XSRF-TOKEN` cookies |
| POST | `/api/auth/logout` | required | Sign out |
| GET | `/api/auth/me` | required | The current user |
| POST | `/api/auth/forgot-password` | — | Send a reset link |
| POST | `/api/auth/reset-password` | — | Set a new password from a link |
| POST | `/api/auth/verify-email` | — | Confirm an address from a link |
| POST | `/api/auth/resend-verification` | — | Send another confirmation link |
| GET | `/api/config` | — | Feature flags the client needs before sign-in |

With `Passkeys:Enabled`, six more routes appear under `/api/auth/passkeys` — options and verification for registration and sign-in, plus list and delete. They are unmapped when disabled. See [docs/passkeys.md](docs/passkeys.md).

Two behaviours are deliberate and easy to "fix" by accident:

- **`forgot-password` and `resend-verification` always answer 202**, whether or not the address exists. Anything else turns them into a way to test which addresses have accounts.
- **`logout` signs you out even if the antiforgery token is rejected.** Refusing would leave the cookie alive while the client cleared its own state — a signed-out screen in front of a live session. See [ADR 0003](docs/adr/0003-logout-is-not-gated-on-the-antiforgery-token.md).

## Configuration

| Setting | Default | What it does |
| --- | --- | --- |
| `ConnectionStrings:Postgres` | `localhost:5432`, `postgres`/`postgres` | Database |
| `Auth:AllowPublicRegistration` | `false` | Whether anyone may sign up. Closed, the first account comes from the link logged at startup |
| `Auth:RequireEmailVerification` | `false` | Refuse sign-in until the address is confirmed. Forced off while SMTP is disabled |
| `Auth:AppBaseUrl` | request origin | Origin used to build links in emails |
| `Auth:BCryptWorkFactor` | `12` | Password hashing cost. Raise as hardware improves |
| `Smtp:Enabled` | `false` | With this off, nothing is sent |
| `Smtp:Host` / `Port` / `UseStartTls` | — / `587` / `true` | Server |
| `Smtp:Username` / `Password` | — | Credentials, omitted for an open relay |
| `Smtp:FromAddress` / `FromName` | — | Sender |
| `RateLimit:Auth:PermitLimit` | `10` | Requests per window, per IP, across `/api/auth` |
| `RateLimit:Auth:WindowSeconds` | `60` | Length of that window |
| `Passkeys:Enabled` | `false` | Offer passkey registration and sign-in |
| `Passkeys:RelyingPartyId` | `localhost` | Host or parent domain credentials bind to; changing it orphans existing passkeys |
| `Passkeys:RelyingPartyName` | `claude-starter` | Name the device shows when prompting |
| `Passkeys:Origins` | `http://localhost:5000` | Origins allowed to complete a ceremony |
| `Metrics:Enabled` | `false` | Collect and push OpenTelemetry metrics |
| `Metrics:OtlpEndpoint` | `http://localhost:4317` | Collector to push to |
| `Metrics:ServiceName` | `claude-starter` | Name reported to the collector |

Override any of them with environment variables, doubling the underscore for nesting:

```bash
ConnectionStrings__Postgres="Host=db;Port=5432;Database=claude_starter;Username=...;Password=..."
Smtp__Enabled=true
Auth__RequireEmailVerification=true
```

Email verification and password reset have their own page: [docs/email-and-passwords.md](docs/email-and-passwords.md).

`Auth:BCryptWorkFactor` is worth understanding before you touch it: a hash at 12 costs a few hundred milliseconds by design, which is what makes guessing expensive. A unit test pins the default at 12 or above so it cannot quietly drop.

## Tests

```bash
dotnet test              # backend; integration tests need Docker for Testcontainers

cd ClientApp
npm test -- --no-watch   # frontend
```

Integration tests start one Postgres container for the whole run. Each collection then creates its own database inside it, migrates it, and boots one application against it — which is what lets collections run in parallel. See [ADR 0004](docs/adr/0004-integration-tests-share-a-container-and-isolate-by-database.md).

Adding a test class means adding a collection: a `[CollectionDefinition]` and a matching `[Collection]` attribute. Forget the attribute and xunit reports *"constructor parameters did not have matching fixture data"*, which sounds like a dependency-injection problem and is not.

Tests hash at work factor 4. At the production 12, a suite that hashes on nearly every case spends all its time there.

## Adding a migration

Create `Migrations/Scripts/NNNN_description.sql` with a zero-padded sequence number. It is picked up as an embedded resource automatically, and DbUp applies it in name order on the next startup.

## Documentation

| | |
| --- | --- |
| [Email verification and password reset](docs/email-and-passwords.md) | Enabling SMTP, what changes when verification is required, upgrading an existing database |
| [Frontend styling](docs/frontend-styling.md) | The token layer and component classes, and how to brand them |
| [Screenshots](docs/screenshots.md) | Every page in both themes, and how to regenerate them |
| [Administrators and registration](docs/admin-and-registration.md) | Creating the first account, closing sign-up, the admin flag |
| [Passkeys](docs/passkeys.md) | Enabling WebAuthn sign-in, and what it deliberately does not change |
| [Metrics](docs/metrics.md) | What is measured, and why nothing is exposed over HTTP |
| [Continuous integration](docs/continuous-integration.md) | The self-hosted runner, and why fork pull requests stay off it |
| [Versioning and releases](docs/releases.md) | CalVer, what a merge to `main` publishes, and what it does not |

### Decisions

Things a reader would otherwise have to reverse-engineer, and the trade-offs behind them:

| ADR | Decision |
| --- | --- |
| [0001](docs/adr/0001-neutral-token-layer-with-css-component-classes.md) | A neutral token layer with CSS component classes, rather than Angular components |
| [0002](docs/adr/0002-typescript-version-tracks-angular-peer-range.md) | TypeScript tracks Angular's build peer range, so its version looks perpetually behind |
| [0003](docs/adr/0003-logout-is-not-gated-on-the-antiforgery-token.md) | Logout signs you out even when the antiforgery token is rejected |
| [0004](docs/adr/0004-integration-tests-share-a-container-and-isolate-by-database.md) | Integration tests share one container and isolate by database |
| [0005](docs/adr/0005-email-links-are-hashed-single-use-and-cannot-outrun-smtp.md) | Email links are stored hashed and single-use, and verification cannot outrun SMTP |
| [0006](docs/adr/0006-vitest-moves-with-angular.md) | Vitest shares Angular's Dependabot group, because `@angular/build` decides which major it accepts |

## License

MIT — see [LICENSE](LICENSE).
