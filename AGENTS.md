# Pacific Blog — Developer Instructions

## Version Control

- Use **jj** (Jujutsu) for all version control operations — not git
- Follow **Conventional Commits** format: `<type>(<scope>): <subject>`
  - Title max 70 characters, body wrapped at 80 characters per line
  - Types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `style`, `perf`, `ci`, `build`
  - Always include scope when applicable
  - Body explains the "why" not the "what"
- No AI attribution in commits, code, documentation, or any output

## Development Workflow

1. Enter the dev shell: `nix develop` (or use direnv — deps install automatically)
2. Start dev server: `just dev`
3. Run full quality gate before committing: `just validate`

## Code Quality

- **Elm formatting**: `elm-format` — all Elm code must pass `elm-format --validate`
- **Elm static analysis**: `elm-review` — all rules must pass
- **Markdown linting**: `markdownlint-cli2` — config in `.markdownlint.json`
- **Nix formatting**: `nixpkgs-fmt` — for `flake.nix`

## Project Structure

```text
kolohelios_dev/
├── reference/           # Static HTML/CSS mockups (design reference)
├── pacific-blog/        # Specification
├── app/                 # elm-pages framework modules
├── src/                 # User-authored Elm modules
├── content/blog/        # Markdown posts (filename = URL slug)
├── public/              # Static assets copied to dist/
├── flake.nix            # Nix dev shell
├── Justfile             # Task runner
└── .github/workflows/   # CI pipeline
```

## Task Runner

Run `just` to see all available recipes. Key commands:

| Command          | Purpose                    |
|------------------|----------------------------|
| `just dev`       | Dev server with hot reload |
| `just build`     | Production build           |
| `just format`    | Auto-format Elm + markdown |
| `just lint`      | Elm static analysis        |
| `just validate`  | Full quality gate          |

## Elm Conventions

- `app/` contains elm-pages framework modules with prescribed interfaces
- `src/` contains user-authored modules with no framework constraints
- All styling via `Html.Attributes.class` — no elm-css, no inline styles
- CSS lives in `public/styles.css` unchanged from the reference mockup
