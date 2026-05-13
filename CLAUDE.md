# CLAUDE.md

@docs/conventions.md

Project instructions for Claude Code / opencode. This file is committed; treat it as the contract for any AI agent touching this repo. Shared coding rules live in `docs/conventions.md` (auto-imported above); this file holds only repo-shape and workflow specifics.

## Project shape

This repo was bootstrapped from `NodeOps-app/repo-template`. It may be:

- **Go service** — Go modules, `main.go` at root or under `cmd/`, Docker image built via `docker-build-go.yml`.
- **TS / Next package** — `package.json` with Bun, `oxlint` + `oxfmt`, optional Next.

Before changing build / CI: check which language paths are active (presence of `go.mod` vs `package.json`) and stay inside that lane.

## Workflows you must respect

- **Pre-commit hooks** (`.pre-commit-config.yaml`) gate every commit. Don't skip with `--no-verify`. If a hook fails, fix the root cause.
- **CI matrix**: `ci-go.yml` runs golangci-lint, govulncheck, gosec, `go test`, `go build`. `ci-ts.yml` runs oxlint, oxfmt --check, `bun test`, `bun build`. Both must pass green.
- **AI review**: comment `/oc` on any PR to trigger `oc-pr-review.yml`. Dependabot PRs auto-routed by `oc-dependabot.yml`.
- **Auto-merge label**: `automerge` enables GitHub native auto-merge.

## Coding rules

- **Simplicity first.** Minimum code that solves the problem. No speculative abstractions, no error handling for impossible scenarios.
- **Surgical edits.** Touch only what the task needs. Match existing style.
- **Self-documenting code over comments.** Comment only non-obvious *why*.
- **File size < 1100 lines.** Split before that.
- **Tests:** no TDD unless asked. Write tests when behaviour is non-trivial.
- **Commits:** Conventional Commits. `<type>(<scope>): <subject>` — imperative, ≤50 chars, no trailing period. Types: feat / fix / docs / style / refactor / test / chore / perf.
- **Go:** `gofmt` via golangci-lint. Errors wrapped with `fmt.Errorf("...: %w", err)`. No `panic` in library code.
- **TS:** `bun` for everything (install / run / test / build). No `npm` / `npx` / `node`. No Alpine base images (musl + DNS issues). Use `oxlint` + `oxfmt`; do not add ESLint / Prettier.
- **Docker:** always pin to digest in production builds. Query latest tag (`skopeo inspect`) before bumping bases for security patches.

## Tools available

- `rg` not `grep`; `fd` not `find`; `ast-grep` for AST-aware search.
- `semble search "<intent>" .` for code search by description.
- `asdf` for runtime versions — always use `asdf` to install/switch runtimes; never install Go/Bun/Node directly. See `.tool-versions`.
- `wtp` for git worktrees.

## Safety / blast radius

Before any of the following: stop and confirm with the user.

- `git push --force`, `git reset --hard`, branch deletion.
- Dropping migrations / DB tables.
- Editing CI on `main` directly (open a PR).
- Changing `CODEOWNERS`, branch protection, repo settings.
- Removing secrets from workflows.

## Secrets

- `OPENROUTER_API_KEY` — used by `oc-*` workflows.
- Anything else: store in GitHub Actions secrets; never inline.

## Conventions for AI agents

- Read `README.md` first to know which language paths are active.
- When asked to "add CI for X", check if `ci-go.yml` / `ci-ts.yml` already has a slot before creating a new file.
- When asked to add a dependency, run the right package manager (`go get` / `bun add`) — never hand-edit `go.sum` or `bun.lock`.
- Update this file when introducing new repo-wide conventions.
