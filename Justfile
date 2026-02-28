# Pacific Blog — task runner

# List available recipes
default:
    @just --list

# Start dev server with hot reload
dev:
    bunx elm-pages dev

# Production build → dist/
build:
    bunx elm-pages build

# Auto-format Elm and markdown
format:
    bunx elm-format src/ app/ --yes
    markdownlint-cli2 --fix "**/*.md"

# Check formatting without modifying
format-check:
    bunx elm-format src/ app/ --validate
    markdownlint-cli2 "**/*.md"

# Elm static analysis
lint:
    bunx elm-review

# Full quality gate: format + lint + build
validate: format-check lint build

# Remove build artifacts
clean:
    rm -rf dist/ .elm-pages/ elm-stuff/

# Full reset including dependencies
clean-all: clean
    rm -rf node_modules/ result*

# Validate nix flake
flake-check:
    nix flake check

# Update nix inputs
flake-update:
    nix flake update
