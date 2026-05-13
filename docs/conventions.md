# Conventions

Project-wide rules. Loaded into every Claude Code session via `@docs/conventions.md` in `CLAUDE.md`. Update this file when you change a repo-wide convention.

> Bias: these rules trade speed for caution. Use judgement on trivial tasks.

## 1. Think before coding

- State assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — do not pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what is confusing. Ask.

## 2. Simplicity first

Minimum code that solves the problem. Nothing speculative.

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that was not requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Test: would a senior engineer call this overcomplicated? If yes, simplify.

## 3. Surgical changes

Touch only what you must. Clean up only your own mess.

- Do not "improve" adjacent code, comments, or formatting.
- Do not refactor things that are not broken.
- Match existing style even if you would do it differently.
- If you notice unrelated dead code, mention it — do not delete it.
- When your changes orphan an import or variable, remove it. Do not remove pre-existing dead code unless asked.

Every changed line must trace directly to the user's request.

## 4. Goal-driven execution

Define success criteria. Loop until verified.

- "Add validation" → write tests for invalid inputs, then make them pass.
- "Fix the bug" → write a test that reproduces it, then make it pass.
- "Refactor X" → ensure tests pass before and after.

For multi-step tasks, state a short plan:

```
1. [step] → verify: [check]
2. [step] → verify: [check]
```

## 5. Style

- Self-documenting code over comments. Comment only the non-obvious *why*.
- File size: < 1100 lines. Split before that.
- No TDD unless asked. Write tests when behaviour is non-trivial.

## 6. Go

- Format via `golangci-lint` (it runs `gofmt`).
- Wrap errors: `fmt.Errorf("...: %w", err)`. Do not lose the original.
- No `panic` in library code. Reserve for `main` start-up failures.
- Use `errors.Is` / `errors.As` over string comparison.
- Context-aware APIs accept `context.Context` as the first parameter.

## 7. TypeScript

- `bun` for everything: install, run, test, build. No `npm`, `npx`, or `node`.
- Lint with `oxlint`. Format with `oxfmt`. Do not add ESLint, Prettier, or Biome.
- Strict TS: `strict: true`, `noUncheckedIndexedAccess: true`.
- No `any`. Use `unknown` and narrow.

## 8. Docker

- No Alpine base images. musl + DNS issues. Use `debian:bookworm-slim` or `gcr.io/distroless/static-debian12`.
- Pin to digest in production builds. Query latest before bumping bases (`skopeo inspect`) for security patches.
- Multi-stage builds. Final stage runs as `nonroot`.

## 9. Tooling

- `rg` not `grep`.
- `fd` not `find`.
- `ast-grep` for AST-aware structural search.
- `semble search "<intent>" .` for code search by description.
- `asdf` for runtime versions — always use `asdf` to install / switch runtimes. See `.tool-versions`. Never install Go / Bun / Node directly.
- `wtp` for git worktrees.
- `pre-commit run` before pushing.

## 10. Commits

Conventional Commits:

```
<type>(<scope>): <subject>
```

- Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`.
- Subject: imperative, ≤ 50 chars, no trailing period. "add" not "added".
- Atomic commits. One logical change per commit.
- Body wraps at 72 chars. Explain *what* and *why*, not *how*. Reference issues.
- Do not commit secrets. Pre-commit gitleaks gates this; do not bypass with `--no-verify`.

## 11. Pre-commit

Hooks gate every commit. Do not skip with `--no-verify`. If a hook fails, fix the root cause.

## 12. Safety / blast radius

Stop and confirm with the user before:

- `git push --force`, `git reset --hard`, branch deletion.
- Dropping migrations / DB tables.
- Editing CI on `main` directly — open a PR.
- Changing `CODEOWNERS`, branch protection, repo settings.
- Removing secrets from workflows.

These are blocked by `.claude/hooks/pre-bash-guard.sh`; the block is a signal to ask, not a puzzle to bypass.

## 13. Secrets

- `OPENROUTER_API_KEY` — used by `oc-*` workflows.
- Anything else: GitHub Actions secrets. Never inline.
- `.claude/hooks/pre-edit-secret-scan.sh` blocks writes to `.env`, `*.pem`, `*.key`, `*.sops.*`. If you legitimately need a sample, commit a `.example` file.
