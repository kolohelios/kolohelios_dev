# Pacific Blog — elm-pages v3 Build Spec

## Context

Convert the existing static HTML/CSS mockup (Pacific/Coho brand) into a Markdown-driven blog
powered by elm-pages v3. Content authored as `.md` files with YAML frontmatter. Elm renders
pages at build time to static HTML/CSS/JS. GitHub Actions validates, builds, and deploys to
Cloudflare Pages.

**Existing reference files** (in parent directory):

- `index.html` — blog index HTML structure (hero, post cards, sidebar)
- `post.html` — single post HTML structure (article body, prev/next, author card)
- `styles.css` — complete CSS with palette tokens, layout, responsive breakpoints

---

## 1. Repository Structure

```text
pacific-blog/
├── app/
│   ├── Route/
│   │   ├── Index.elm              # Blog index (home page)
│   │   └── Blog/
│   │       └── Slug_.elm          # Individual post (dynamic route)
│   ├── Effect.elm                 # Effect pattern (from starter)
│   ├── ErrorPage.elm              # 404 / error page
│   ├── Shared.elm                 # Site-wide layout: header, footer, nav
│   ├── Site.elm                   # Global head tags, canonical URL
│   └── View.elm                   # View type definition
├── src/
│   ├── MarkdownRenderer.elm       # Custom Markdown.Renderer for article body
│   ├── Content/
│   │   └── BlogPost.elm           # Frontmatter decoder, post-list builder
│   └── Layout.elm                 # Shared HTML helpers (header, footer, sidebar, tags)
├── content/
│   └── blog/
│       ├── why-every-infrastructure-decision-is-a-design-decision.md
│       ├── running-postgres-at-the-edge.md
│       ├── small-interfaces-deep-modules.md
│       ├── the-typography-stack-i-keep-coming-back-to.md
│       ├── observability-without-the-bill-shock.md
│       ├── on-keeping-a-lab-notebook.md
│       └── designing-config-files-people-actually-read.md
├── public/
│   ├── styles.css                 # Existing CSS (copied from mockup)
│   ├── _headers                   # Cloudflare Pages HTTP headers
│   └── images/                    # Static images (initially empty)
├── index.ts                       # JS entrypoint
├── style.css                      # Root stylesheet (minimal, delegates to public/)
├── elm-pages.config.mjs           # Vite config, head tags template
├── elm.json
├── elm-tooling.json
├── package.json
├── .github/
│   └── workflows/
│       └── deploy.yml             # CI/CD: build → deploy to Cloudflare Pages
└── .gitignore
```

**Conventions:**

- `app/` — elm-pages framework modules (prescribed interfaces)
- `src/` — user-authored Elm modules (no framework constraints)
- `content/blog/` — Markdown posts. Filename = URL slug. Drop a `.md` file to add a post.
- `public/` — copied verbatim to `dist/` at build time

---

## 2. Content Model

### Frontmatter Schema

```yaml
---
title: "Why every infrastructure decision is a design decision"
date: "2026-01-12"
tags:
  - systems
  - design
excerpt: "The line between ops and product is thinner than we think."
featured: true
readingTime: 9
---
```

| Field         | Type                | Required | Default |
| ------------- | ------------------- | -------- | ------- |
| title         | String              | Yes      | —       |
| date          | String (YYYY-MM-DD) | Yes      | —       |
| tags          | List String         | Yes      | —       |
| excerpt       | String              | Yes      | —       |
| featured      | Bool                | No       | false   |
| readingTime   | Int                 | No       | 5       |

**Slug** = filename without `.md`. No explicit slug field — `BackendTask.Glob` captures the
filename directly.

### Adding a new post

1. Create `content/blog/my-new-post.md` with frontmatter + markdown body
2. `npm start` — post appears on index automatically
3. Commit, push — CI builds and deploys

---

## 3. Elm Module Architecture

### View.elm

Minimal contract between routes and Shared:

```elm
type alias View msg =
    { title : String
    , body : List (Html msg)
    }
```

### Shared.elm

Wraps every route's `View msg` in the site shell (sticky header, footer). Owns the mobile
menu toggle state (`showMenu : Bool`).

Delegates rendering to `Layout.siteHeader` and `Layout.siteFooter`.

### Content.BlogPost (`src/Content/BlogPost.elm`)

Central content module:

- **`BlogPostMetadata`** — title, date, tags, excerpt, featured, readingTime, slug
- **`frontmatterDecoder : String -> Decoder BlogPostMetadata`** — slug passed from Glob capture
- **`allPosts : BackendTask FatalError (List BlogPostMetadata)`** — Glob `content/blog/*.md`,
  load frontmatter only, sort by date descending
- **`loadPost : String -> BackendTask FatalError BlogPost`** — `bodyWithFrontmatter` + parse
  markdown body via `MarkdownRenderer.renderer`

Uses `BackendTask.Glob` to discover posts:

```elm
Glob.succeed identity
    |> Glob.match (Glob.literal "content/blog/")
    |> Glob.capture Glob.wildcard
    |> Glob.match (Glob.literal ".md")
    |> Glob.toBackendTask
```

### MarkdownRenderer (`src/MarkdownRenderer.elm`)

Custom `Markdown.Renderer.Renderer (Html msg)` outputting semantic HTML. The existing CSS
targets `.article-body h2`, `.article-body blockquote`, etc. — the renderer just produces
standard elements; the wrapping `<article class="article-body">` is added by the route view.

### Route.Index

`RouteBuilder.single` (no dynamic params). Loads `allPosts`, splits into featured + standard
list.

View structure mirrors mockup: hero → content-grid (post-list + sidebar).

**Featured post selection:** first post where `featured == True` (date-sorted). Excluded from
standard list.

**Tag → CSS class mapping** (in `Layout.elm`):

- `systems` → `tag--sage`
- `design` → `tag--link`
- `infra` → `tag--coho`
- everything else → `tag--default`

### Route.Blog.Slug_

`RouteBuilder.preRender` with `{ slug : String }`. Loads full post (metadata + rendered
markdown body) + adjacent posts for prev/next nav.

View structure mirrors mockup: back-link → h1 title → meta row →
`<article class="article-body">` → post-nav → author-card.

### Layout.elm (`src/Layout.elm`)

Pure view functions shared across routes:

- `siteHeader`, `siteFooter`, `sidebar`
- `postCard`, `featuredPostCard`
- `tagPill`, `tagClass`
- `formatDate`, `readingTimeText`

---

## 4. Styling Strategy

**Approach:** External CSS, zero rewriting. Copy existing `styles.css` to `public/styles.css`.

**Loading:** Google Fonts + stylesheet loaded via `elm-pages.config.mjs` `headTagsTemplate`:

```html
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&family=Source+Serif+4:ital,opsz,wght@0,8..60,400;0,8..60,600;1,8..60,400&display=swap" rel="stylesheet">
<link rel="stylesheet" href="/styles.css" />
```

**Elm ↔ CSS:** All via `Html.Attributes.class`. Elm outputs the same semantic HTML structure
as the mockup. No elm-css, no CSS modules, no inline styles.

**CSS changes needed:** None. The existing stylesheet selects by class names, not hardcoded
hrefs. Palette tokens, layout grid, typography, responsive breakpoints — all carry over as-is.

---

## 5. Build Pipeline

### npm scripts

| Script     | Command            | Purpose                                     |
| ---------- | ------------------ | ------------------------------------------- |
| start      | `elm-pages dev`    | Dev server with hot reload (localhost:1234) |
| build      | `elm-pages build`  | Static site → `dist/`                       |
| validate   | `elm-pages build`  | CI build (add `elm-review` later if desired)|

### Build output

`dist/` contains:

- Pre-rendered HTML: `index.html`, `blog/<slug>/index.html`
- Vite-bundled JS/CSS with content hashes
- Files from `public/` (styles.css, _headers, images/)
- `sitemap.xml` (auto-generated)

### Lamdera compiler

Required by elm-pages v3. Installed via `elm-tooling` or as npm devDependency (`lamdera`).

---

## 6. GitHub Actions: `.github/workflows/deploy.yml`

```yaml
name: Build & Deploy

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      deployments: write

    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: "20"
          cache: "npm"

      - name: Cache Elm artifacts
        uses: actions/cache@v4
        with:
          path: |
            ~/.elm
            elm-stuff
            .elm-pages
          key: elm-${{ runner.os }}-${{ hashFiles('elm.json') }}
          restore-keys: elm-${{ runner.os }}-

      - run: npm ci

      - run: npm run build

      - name: Deploy to Cloudflare Pages
        uses: cloudflare/wrangler-action@v3
        with:
          apiToken: ${{ secrets.CLOUDFLARE_API_TOKEN }}
          accountId: ${{ secrets.CLOUDFLARE_ACCOUNT_ID }}
          command: pages deploy dist/ --project-name=pacific-blog
```

| Trigger      | Behavior                                          |
| ------------ | ------------------------------------------------- |
| Push to main | Production deploy → `pacific-blog.pages.dev`      |
| PR to main   | Preview deploy → `<hash>.pacific-blog.pages.dev`  |

**Required secrets:** `CLOUDFLARE_API_TOKEN` (Pages edit permission), `CLOUDFLARE_ACCOUNT_ID`.

---

## 7. Cloudflare Pages Config

- **Project name:** `pacific-blog`
- **Mode:** Direct upload (build in GH Actions, not Cloudflare)
- **SPA fallback:** Not needed — every route has a pre-rendered `index.html`
- **Custom domain:** Optional, add via dashboard after first deploy

### `public/_headers`

```text
/*
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: strict-origin-when-cross-origin

/styles.css
  Cache-Control: public, max-age=31536000, immutable
```

---

## 8. Dependencies

### Elm packages

| Package                                                                              | Purpose                             |
| ------------------------------------------------------------------------------------ | ----------------------------------- |
| `dillonkearns/elm-pages-v3-beta`                                                     | Framework                           |
| `dillonkearns/elm-markdown`                                                          | Markdown parsing + custom rendering |
| `justinmimbs/date`                                                                   | ISO 8601 date parsing/formatting    |
| `elm/core`, `elm/html`, `elm/json`, `elm/http`, `elm/url`, `elm/time`, `elm/browser` | Standard library                    |

### npm devDependencies

| Package        | Purpose                             |
| -------------- | ----------------------------------- |
| `elm-pages`    | CLI + build tooling                 |
| `lamdera`      | Compiler (required by elm-pages v3) |
| `elm-tooling`  | Binary management                   |
| `vite`         | Bundler (used internally)           |

---

## 9. Implementation Sequence

1. Create GitHub repo, init jj, scaffold with `npx elm-pages@latest init pacific-blog`
2. Remove starter content, install Elm packages: `elm-markdown`, `justinmimbs/date`
3. Copy `styles.css` → `public/styles.css`, configure `elm-pages.config.mjs`
4. Build `src/Content/BlogPost.elm` — frontmatter decoder, glob task, post loader
5. Build `src/MarkdownRenderer.elm` — custom renderer
6. Build `src/Layout.elm` — header, footer, sidebar, tag/card helpers
7. Build `app/Shared.elm` — site shell wrapping routes
8. Build `app/Route/Index.elm` — home page with featured + standard cards
9. Build `app/Route/Blog/Slug_.elm` — post page with prev/next nav
10. Migrate mockup content → 7 markdown files with frontmatter
11. Test locally: `npm start`, verify all routes + responsive layout
12. Add `.github/workflows/deploy.yml`, set repo secrets
13. Create Cloudflare Pages project: `wrangler pages project create pacific-blog`
14. Push to `main` — first production deploy

---

## 10. Verification Checklist

- [ ] `npm start` — dev server loads, index shows 7 posts (1 featured + 6 standard)
- [ ] Click any post card — navigates to `/blog/<slug>`, article renders with full typography
- [ ] Prev/next links work on post pages
- [ ] Mobile responsive: single column, hamburger nav
- [ ] `npm run build` — `dist/` contains `index.html` + `blog/*/index.html` for each post
- [ ] Push to `main` — GH Action succeeds, site live at `pacific-blog.pages.dev`
- [ ] Open PR — preview deploy URL generated
- [ ] Palette, fonts, layout match the static mockup exactly

---

## Appendix: Post Content Summary

| # | Slug | Title | Date | Tags | Featured | Reading Time |
| - | ---- | ----- | ---- | ---- | -------- | ------------ |
| 1 | why-every-infrastructure-decision-is-a-design-decision | Why every infrastructure decision is a design decision | 2026-01-12 | systems, design | true | 9 |
| 2 | running-postgres-at-the-edge | Running Postgres at the edge: what actually works | 2026-01-05 | infra | false | 6 |
| 3 | small-interfaces-deep-modules | Small interfaces, deep modules | 2025-12-28 | systems, notes | false | 4 |
| 4 | the-typography-stack-i-keep-coming-back-to | The typography stack I keep coming back to | 2025-12-14 | design | false | 5 |
| 5 | observability-without-the-bill-shock | Observability without the bill shock | 2025-11-30 | infra, systems | false | 7 |
| 6 | on-keeping-a-lab-notebook | On keeping a lab notebook | 2025-11-18 | notes | false | 3 |
| 7 | designing-config-files-people-actually-read | Designing config files people actually read | 2025-11-02 | design, systems | false | 8 |

Post 1 has full article body content available in `../post.html`. Posts 2-7 need body content
written (excerpts available from `../index.html`).
