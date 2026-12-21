# acoelho.dev

[![CI](https://github.com/ZPAlexis/pzlabs-website-rails/actions/workflows/ci.yml/badge.svg)](https://github.com/ZPAlexis/pzlabs-website-rails/actions/workflows/ci.yml)

**A portfolio website engineered as a real product: two languages, tests, CI/CD, security hardening, and a deployment I fully control. Hand-built from the ground up, then restructured in December 2026 to put my GTM work first. The site is the project.**

![Architecture of acoelho.dev: GitHub Actions, a Hostinger VPS with Docker, and the Rails layers](app/assets/images/projects/acoelho/en/Architecture_EN.png)

Built by Alexis Coelho · [acoelho.dev](https://acoelho.dev) · [LinkedIn](https://linkedin.com/in/coelhoalexis) · **[Read the full case study](https://acoelho.dev/en/projects/acoelho)**

> **Status:** live at [acoelho.dev](https://acoelho.dev), in English and Portuguese. Every push to `main` is tested and deployed by GitHub Actions.

## At a glance

| | |
|---|---|
| **App** | Ruby on Rails 8.1 monolith (Ruby 3.4), PostgreSQL 16, vanilla JavaScript through importmap, no build step |
| **Hosting** | One Hostinger VPS: Caddy (TLS) → Docker Compose → web (Puma) + db (Postgres), on a fixed plan of about $6 USD a month |
| **CI/CD** | GitHub Actions: Brakeman, bundler-audit, importmap audit, RuboCop, unit and system tests, then an SSH deploy that builds the multi-stage Docker image |
| **Languages** | English and Portuguese through Rails i18n, with locale-scoped routes |
| **Engagement** | A coin game on [/play](https://acoelho.dev/en/play), backed by an anonymous event API and live community counts |
| **Security** | CSP, rate limiting (Rack::Attack), CSRF protection, model-level validation of every coin event; contact details kept in encrypted credentials and put together in the browser only on click |
| **Tests** | 89: controllers, models, helpers, the metrics service, the event API and the error pages (76), plus 13 headless-browser system tests |

The site also hosts the case studies for my other projects: [Provenance Pipeline](https://acoelho.dev/en/projects/provenance_pipeline), [JIKO](https://acoelho.dev/en/projects/jiko), [WhatsApp Feed Automation](https://acoelho.dev/en/projects/n8n_whatsapp), Trofy and the game prototypes.

## Three core concepts

1. **A living portfolio.** A production environment that's self-hosted, easily reproducible, and fully under my control, shipping with one `git push`.
2. **Production discipline.** Multi-stage Docker builds, an SSH deployment pipeline, 12-hour API caching, CI security scans, a real test suite, CSP, and rate limiting. More than a personal portfolio needs, on purpose: it's how I treat any client's system.
3. **Measured engagement.** The coin game sends every collection to the site's own event API, and the totals form a small funnel: every coin collected by everyone, and the share of players who found all three. It began as the homepage's entry point and now lives on [/play](https://acoelho.dev/en/play); tracking the events and reporting on the funnel are what carry over to my GTM work.

## Architecture, by layer

| Layer | Flow |
|---|---|
| **CI/CD:** GitHub | GitHub push → Actions (CI: scan + test) → Actions (CD: SSH deploy) |
| **Server:** Hostinger VPS and Docker | Caddy (TLS) → Docker Compose → web (Puma) + db (Postgres) |
| **App:** Ruby on Rails | Locale routing with i18n → the coin game ↔ Event API → Metrics caching ↔ PostgreSQL |
| **Content:** Rails i18n | Locale-scoped routes, every string in YAML ([`config/locales`](config/locales)) |
| **Client:** vanilla JS | The coin game on /play, three mini-games and a shared game state ([`play.js`](app/javascript/play.js)); the rest of the site's scripts are small, page-level modules ([`app/javascript/logic`](app/javascript/logic)) |
| **Data:** PostgreSQL | Each visitor's progress in their browser's localStorage; an anonymous event log in Postgres for the community totals |

## How it evolved: three phases, then a restructure

The hosting and back-end changed twice, each time in response to a real constraint, and always toward less complexity and cost without losing control.

| Phase | Stack | Why it moved on |
|---|---|---|
| **1. GitHub Pages, no back-end** ([`pzlabs-website`](https://github.com/ZPAlexis/pzlabs-website)) | Raw HTML, JavaScript and CSS | The game had no closing step: visitors collected coins but couldn't see community impact. A real API was needed |
| **2. AWS + GitHub Pages** ([`pzlabs-server`](https://github.com/ZPAlexis/pzlabs-server)) | A Node.js/Express API on EC2, MySQL on RDS | Two managed services for a one-person project, at around $40 USD a month with no ceiling on future costs |
| **3. Hostinger VPS + Rails** (this repo, current) | A Rails monolith with PostgreSQL, Docker Compose and Caddy | — |

Phase 3 consolidated everything into one reproducible environment. It removed the external API's round trip and the EC2 and RDS running costs, and it let the community counter update on every collection, with no reload or polling. Railway was evaluated; a VPS gives full visibility into the environment and room to add services. The full story, with diagrams: [Evolution](https://acoelho.dev/en/projects/acoelho#evolution).

### The GTM restructure (December 2026)

I first built this site when my focus was gamification, so its homepage was a game. As my job search took shape, it became clear the site should lead with my GTM work: the CRM, automation and AI agents revenue teams run on. So I restructured it around two questions a visitor should be able to answer fast: what I'm looking for, and what I can do for them.

What changed:
- The [homepage](app/views/pages/index.html.erb) leads with who I am and what I'm open to, then three focus areas, each linked to a project that proves it.
- The coin game moved to its own page, [/play](app/views/pages/play.html.erb), with its counter and its stats intact.
- The design system was rebuilt through the same [`tokens.css`](app/assets/stylesheets/tokens.css): a single blue accent, flat components and a four-size type scale (see [Design system](#design-system)).
- A new [header](app/views/shared/_header.html.erb): my name, visible links, a plain EN | PT switch, and LinkedIn and GitHub buttons.
- Shared content lives in one place: the tools and capabilities on the homepage and on About come from a single list ([`PagesHelper`](app/helpers/pages_helper.rb)), so the two pages can't drift apart.
- Contact details live in the encrypted credentials, never whole in the page's code, and are put together in the browser only when someone clicks ([`contactLinks.js`](app/javascript/logic/contactLinks.js)).

The original site was hand-built from the ground up; the restructure was done with Claude Code, under my direction and review. It ran on its own branch and merged through pull requests, and every piece of copy went through review rounds in a handoff document keyed to the site's translation files before it reached the page. More: [GTM restructure](https://acoelho.dev/en/projects/acoelho#restructure).

## Decisions I deliberately made

1. **Bilingual i18n** with locale-scoped [routes](config/routes.rb) (`scope '(:locale)', locale: /en|pt/`), so both audiences are served without separate pages or codebases.
2. **A locale detection fallback chain,** URL → cookie → `Accept-Language` header ([`ApplicationController`](app/controllers/application_controller.rb)), so visitors get the right language with no manual selection.
3. **A hand-built CSS design system** driven by one [`tokens.css`](app/assets/stylesheets/tokens.css), with no CSS framework. It paid off in the restructure, when the whole site's look changed mostly through that one file.
4. **A game with three mini-games** on /play: a hidden coin ([`play.js`](app/javascript/play.js)), a momentum-based fill bar ([`fillBar.js`](app/javascript/logic/fillBar.js)), and rock-paper-scissors ([`rock-paper-scissors.js`](app/javascript/logic/rock-paper-scissors.js)).
5. **An event-tracking API,** `POST /api/record-event` ([`EventsController`](app/controllers/api/events_controller.rb)), recording each coin per anonymous client, which gives the game a measurable end point.
6. **Server-aggregated live metrics** ([`MetricsCalculator`](app/services/metrics_calculator.rb)), surfaced as global counters on /play and in the case study.
7. **A 12-hour Rails cache** on those metrics, so the same values aren't recalculated on every page load.
8. **Cache invalidation on each new collection,** in the same transaction as the coin write, which keeps the counter accurate without a separate step.
9. **An anonymous client identity:** an httpOnly, SameSite=Lax, 1-year UUID cookie. Participation is measured without accounts, consent dialogs or any personal information.
10. **Migrating off AWS** (EC2 + RDS) to a single [Docker](Dockerfile) host, for cost and operational simplicity.
11. **Docker Compose** ([`docker-compose.yml`](docker-compose.yml)) on a single VPS: one consolidated, reproducible environment, deployed on every push.
12. **GitHub Actions CI and a retry-hardened SSH deploy** ([`.github/workflows`](.github/workflows)), so a broken build never reaches production.
13. **Security hardening:** CSP, rate limiting with [Rack::Attack](config/initializers/rack_attack.rb), CSRF, and model-level coin validation ([`CoinEvent`](app/models/coin_event.rb)).
14. **Contact details out of the repo and out of the page:** the address and number live in the encrypted credentials; pages carry them reversed, and the browser puts them together only on click ([`PagesHelper`](app/helpers/pages_helper.rb), [`contactLinks.js`](app/javascript/logic/contactLinks.js)).
15. **Static error pages** ([`public`](public)) in the site's look and in both languages, so they keep working even when the app is down.

<details>
<summary><b>Rails 8 defaults I adopted</b></summary>

- **Puma and Caddy:** Puma as the application server and Caddy as the reverse proxy, both Rails-friendly defaults for a single-VPS deployment.
- **PostgreSQL:** migrated from MySQL (Phase 2's AWS RDS default), with deeper Active Record support ([`config/database.yml`](config/database.yml)).
- **Vanilla JavaScript for the game:** the [game logic](app/javascript/logic/gameState.js) predates the Rails migration. Stimulus is designed for light server-rendered interactivity, not stateful game loops, so the original approach stayed.
- **A hardened production Docker image:** non-root user, jemalloc and bootsnap precompile ([`Dockerfile`](Dockerfile)), to keep resource use low on a fixed-cost VPS.
- **Solid Cache:** runs off the database for the 12-hour metrics cache, so there's no separate Redis instance.
- **Importmap:** ES modules served without a build step ([`config/importmap.rb`](config/importmap.rb)), with no Node dependency.
- **A PWA manifest,** so mobile visitors can install the site as an app.

</details>

## The coin game and the event API

![The three-stage game flow: discovery, goal clarity, community payoff](app/assets/images/projects/acoelho/en/Gamification_EN.png)

The coin game was the original homepage's centerpiece and now lives on [/play](https://acoelho.dev/en/play). Visitors find three coins: a hidden coin, a momentum-based fill bar that decays when left alone, and rock-paper-scissors. An overlay ties them together. It hints at each coin's location, tracks progress, and shows the community view.

A central [game state](app/javascript/logic/gameState.js) follows one pattern on every collection:
1. update the state;
2. persist it to localStorage;
3. check for completion;
4. record the event on the server;
5. refresh the community metrics.

On the server, coin names are validated against a fixed list, the endpoint is rate-limited, and [`MetricsCalculator`](app/services/metrics_calculator.rb) aggregates the `coin_events` table into community totals, cached for 12 hours.

## CI/CD

Every push to `main` runs [`ci.yml`](.github/workflows/ci.yml):
- the security scans (Brakeman, bundler-audit, importmap audit);
- RuboCop;
- the test suite, including Selenium headless-browser system tests.

[`deploy.yml`](.github/workflows/deploy.yml) then connects over SSH, runs the multi-stage Docker build, and brings the stack up with Docker Compose. Retry logic was added after intermittent SSH timeouts from the GitHub Actions runners.

## Design system

Hand-built rather than Tailwind or Bootstrap, as a chance to develop my own design skills and own the visual language end to end. The original was designed mobile-first in Figma before any CSS was written, and it spoke the language of the game: gold titles, glass-morphism and 3D buttons, monospace text throughout, and a bottom navigation bar on phones.

The restructure kept the same foundation, [`tokens.css`](app/assets/stylesheets/tokens.css), and changed what it says. Gold now appears only on /play. Blue is the single accent; titles are set in IBM Plex Sans and prose in Roboto, with Fira Code kept for tags, labels and code. Text follows a four-size type scale, the buttons are flat, and the header shows its links instead of hiding them behind a menu, with a menu button only on phones. Because the original design ran through tokens, most of the change happened in the variables, not page by page: the old gold accent was a single variable, used 55 times across the stylesheets.

## What I learned

- **Right-sizing infrastructure.** Phase 2 taught me that cloud-native can be over-engineered for the wrong scope.
- **Ruby on Rails lets a solo dev run lean.** The monolith meant fewer moving parts to build, monitor and maintain.
- **Engagement only counts when it's measured.** The game became compelling once it fed a shared, live number: define the event, measure the funnel, and let the numbers show whether people engage.
- **A design-token system pays off across pages.** One token file kept every page, game and language visually coherent, and the restructure changed the whole site's look mostly in that one file.
- **Treating a small project like production is the point.** The habits formed here are the baseline any serious production system demands.
- **Hand-built first, AI-assisted later.** Knowing every part of the codebase is what made directing the restructure with Claude Code possible: I could tell when a change fit the system and when it didn't.

The reasoning behind each: [Learnings](https://acoelho.dev/en/projects/acoelho#learnings).

## Run it locally

It needs Ruby 3.4.13 and PostgreSQL. Chrome is needed for the system tests.

```bash
bundle install
bin/rails db:prepare
bin/dev                # http://localhost:3000
```

```bash
bin/rails test           # unit and integration tests
bin/rails test:system    # the headless-browser system tests
```

The contact details come from the encrypted credentials; without the master key, development and the tests use stand-ins.

Production runs the same app through [`docker-compose.yml`](docker-compose.yml) and [`Caddyfile`](Caddyfile). Its secrets (the master key and the environment file) live in GitHub Actions and on the server, never in the repo; the credentials file is committed encrypted.

## Where things live

| Path | What |
|---|---|
| [`app/views/pages`](app/views/pages) | Every page, the project case studies included |
| [`config/locales`](config/locales) | All copy, in English and Portuguese |
| [`app/helpers/pages_helper.rb`](app/helpers/pages_helper.rb) | The shared tool list, project groups, contact details and case-study helpers |
| [`app/javascript/play.js`](app/javascript/play.js) | The coin game's page |
| [`app/javascript/logic`](app/javascript/logic) | The mini-games, the shared game state, and the site's small scripts (contact links, the hero bubble, the case-study index) |
| [`app/controllers/api/events_controller.rb`](app/controllers/api/events_controller.rb) | The event API |
| [`app/services/metrics_calculator.rb`](app/services/metrics_calculator.rb) | Community totals and their cache |
| [`app/assets/stylesheets/tokens.css`](app/assets/stylesheets/tokens.css) | The design tokens |
| [`public`](public) | The static error pages |
| [`.github/workflows`](.github/workflows) | CI and deploy |
