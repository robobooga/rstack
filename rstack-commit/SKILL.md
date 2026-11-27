---
name: rstack-commit
description: Write git commits in Conventional Commits format with the component being touched as the scope, as type(component) then the subject — split into logical commits, with a body that explains why. Used by /rstack-next and /rstack-land for every commit they make; also use directly when the user says "commit this", "write a commit message", or "commit with conventional commits".
---

# rstack commit

```
<type>(<component>): <subject>

<body: why, not what>

<footers>
```

Example:

```
feat(auth): add refresh-token rotation

Sessions were dropping after an hour because access tokens expired with no
way to renew them. Rotate the refresh token on each use so a stolen token
works at most once.

Closes #42
```

## 1. Look before writing

1. Read the map's `conventions:` line (`<!-- rstack:map -->` in `CLAUDE.md` / `CLAUDE.local.md`) if there is one.
2. Run `git log --oneline -30`. If the repo already uses a different convention — especially in someone else's repo — **follow theirs** and stop applying the rules below where they conflict.
3. Run `git status` and `git diff` (staged and unstaged). Never commit something you haven't seen. Leave out unrelated changes, secrets (`.env`, credentials, keys), and generated or build output.

## 2. Split into logical commits

One commit is one change a reviewer could revert on its own. Split when the work holds separable changes:

- a refactor that made room for the feature → `refactor(...)` then `feat(...)`
- a bug found and fixed along the way → its own `fix(...)`
- docs or plan updates that belong to a change → commit them **with** that change, not separately

Don't split for the sake of it: a feature with its tests and docs is one commit. Stage by path (`git add <paths>`), or by hunk with `git add -p` only when one file holds two changes.

## 3. Type

| Type | Use for |
|---|---|
| `feat` | new behavior a user or caller can see |
| `fix` | a bug fix |
| `refactor` | restructuring with no behavior change |
| `perf` | a performance improvement |
| `test` | adding or fixing tests only |
| `docs` | documentation only |
| `build` | build system, dependencies, packaging |
| `ci` | CI configuration |
| `chore` | maintenance that fits nothing above (tooling, config, plan housekeeping) |
| `style` | formatting only, no code change |
| `revert` | reverting an earlier commit |

When a change spans types, use the type of the main intent: a feature that adds tests and docs is `feat`.

## 4. Component (the scope)

The scope names the component touched, in parentheses, lowercase, short: `feat(auth)`, `fix(api)`, `docs(readme)`.

Pick it in this order:
1. **The map's `components:` list**, if there is one.
2. **The repo's existing scopes** from `git log` — reuse an established name rather than inventing a synonym (`auth`, not `authentication`).
3. **The module or package** — the top-level directory, workspace package, or crate the change lives in (`src/billing/…` → `billing`).
4. **The doc or config** for non-code changes: `readme`, `plan`, `claude-md`, `deps`, `ci`.

If a change touches two components, scope it to the one that holds the intent. If it truly spans many, either split it or use the broader parent (`core`). Leave the scope out only when nothing fits — and never use a vague scope like `misc` or `stuff`.

## 5. Subject

- Imperative mood: "add", "fix", "remove" — not "added" or "adds".
- Lowercase start, no trailing period, aim for ≤ 50 characters, hard limit 72 for the whole header.
- Say what changed at the level a reviewer cares about: `fix(cart): keep discount when quantity changes`, not `fix(cart): update cart.ts`.

## 6. Body and footers

- Body when the why isn't obvious from the subject: the problem, the reason for this approach, anything surprising. Wrap at 72. Skip it for trivial commits.
- **Breaking change:** `!` after the scope (`feat(api)!: drop v1 endpoints`) **and** a `BREAKING CHANGE: <what callers must do>` footer.
- **Unverified work** (the project has no verify commands, or they couldn't run): add the footer `Unverified: <why>`.
- Issue references: `Closes #42`, `Refs #17`.
- Trailers last, such as any attribution lines the environment asks for.

Pass multi-line messages with a heredoc (`git commit -F - <<'EOF' … EOF`) so quoting doesn't break them.

## 7. Never

- Never skip hooks (`--no-verify`) or bypass signing unless the user asks. If a pre-commit hook fails, fix the cause, re-stage, and make a **new** commit attempt. Don't `--amend` a commit that was never created.
- Never amend or rewrite commits that have been pushed.
- Never push. Committing is where this skill stops.

## Report

List the commits made: `<short-sha> <header>`, one per line.
