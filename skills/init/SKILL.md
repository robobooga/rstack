---
name: init
description: Set a project up for the rstack build loop — scaffold the standard docs folder (PLAN.md, PRD.md, HOW-IT-WORKS.md) in your own repos, or map the existing docs, plan source, and verify commands of someone else's repo into a local-only file. Writes the rstack map that /rstack:next and /rstack:land read. Use when starting a project, joining an unfamiliar repo, or when /rstack:next reports no map. Pass "own" or "foreign" to override mode detection.
---

# rstack init

Write the **rstack map**: one block that tells every rstack skill where the plan, docs, and learnings live and how to verify work. Later skills read the map and never search on their own, so get it right once.

## 1. Pick the mode

| Mode | When | Map goes in | Learnings go in |
|---|---|---|---|
| **own** | Your repo: no remote, or the remote owner is you (`gh api user --jq .login`, else `git config user.name`) | `CLAUDE.md` (committed) | `CLAUDE.md` |
| **foreign** | Anyone else's repo | `CLAUDE.local.md` (never committed) | `CLAUDE.local.md` |

An explicit `own` / `foreign` argument wins. If detection is ambiguous (e.g. an org you might belong to), ask once.

If a map already exists, show it and ask whether to refresh it rather than overwrite.

## 2. Find the verify commands

These gate every commit `/rstack:next` makes, so they must be real commands that work today. Look in this order and stop at the first authoritative source:

1. **CI config** (`.github/workflows/*`, `.gitlab-ci.yml`, …) — what CI runs is the truth.
2. **Contributor docs** — `CONTRIBUTING.md`, README "Development" sections.
3. **Ecosystem manifests**:

| Signal | Typical commands |
|---|---|
| `package.json` | the `typecheck`, `lint`, `test`, `build` scripts that exist; runner from the lockfile (`pnpm-lock.yaml` → pnpm, `bun.lock` → bun, `yarn.lock` → yarn, else npm) |
| `pyproject.toml` / `setup.cfg` | `pytest`, plus `ruff check` / `mypy` if configured; prefix `uv run` when `uv.lock` exists |
| `Cargo.toml` | `cargo clippy`, `cargo test` |
| `go.mod` | `go vet ./...`, `go test ./...` |
| `Makefile` / `justfile` | `test`, `check`, `lint` targets |
| Gradle / Maven / mix / SwiftPM | the standard test task |

Run each candidate once. Record the ones that work; for ones that fail on a clean checkout, record them with a note and tell the user. Never invent a command.

If the project has no tests or checks at all, record `verify: none` explicitly — `/rstack:next` will then label its commits unverified instead of claiming done.

## 2b. Choose where the decision log lives

`/rstack:next` appends one row per checkpoint (item picked, split, verify result, audit triage, crossfire result, skipped steps) to a TSV decision log, so later sessions can see why an item went the way it did.

- **Own mode**: ask once. **Committed** (`docs/decisions.tsv`, travels with the branch and lands with it, visible to anyone who reads the repo) or **local** (`.rstack/decisions.tsv`, never committed). For local, add `.rstack/` to `.git/info/exclude`.
- **Foreign mode**: always local, `.rstack/decisions.tsv`. Don't ask.

Don't create the file. `/rstack:next` writes the header on its first row.

## 3a. Own mode — scaffold the docs

1. Look for existing plan/PRD/architecture docs under any name (`docs/plan.md`, `TODO.md`, `ROADMAP.md`, `docs/architecture.md`, …). **Map existing files rather than creating duplicates.**
2. Create only what's missing, from the templates below, in `docs/`.
3. Check `docs/` is not gitignored. If it is, warn: worktrees, fresh clones, and cloud sessions only see committed files, so an uncommitted plan is invisible to parallel workers. Suggest committing `docs/` and keeping private notes in a gitignored `docs/scratch/`.
4. Write the map into `CLAUDE.md` (create the file if needed).

## 3b. Foreign mode — map what exists, touch nothing tracked

1. **Plan source**: their issue tracker, a `ROADMAP.md`/`TODO.md`, or — if there's none, or the user's work is personal — a local `.rstack/PLAN.md` from the template.
2. **Docs**: README, CONTRIBUTING, `docs/`, ADRs — whatever exists. Note their conventions (commit style, branch naming, changelog) in the map.
3. Write the map into `CLAUDE.local.md`.
4. Add `CLAUDE.local.md` and `.rstack/` to `.git/info/exclude` — not to their `.gitignore`, which is tracked.
5. Do not create or edit any tracked file.

## The map

Append (or replace) exactly one block, keeping the HTML markers so skills can find and refresh it:

```markdown
<!-- rstack:map -->
## rstack
- mode: own
- main: main
- plan: docs/PLAN.md
- prd: docs/PRD.md
- how-it-works: docs/HOW-IT-WORKS.md
- other docs: README.md
- learnings: CLAUDE.md
- decisions: docs/decisions.tsv (committed)
- conventions: conventional commits, type(component): subject; branches feat/<slug>, fix/<slug>
- components: api, auth, billing, web
- verify:
  - npm run typecheck
  - npm test
<!-- /rstack:map -->
```

`main` is the repo's real default branch (`git symbolic-ref refs/remotes/origin/HEAD`, else whichever of `main`/`master` exists). `components` is the list of commit scopes `rstack:commit` should use: scopes already in `git log`, else the top-level modules or workspace packages. `decisions` is the log path plus `(committed)` or `(local)`. Omit keys that don't apply; `plan` may be a tracker reference like `github issues, label:ready`.

## Templates

**PLAN.md**
```markdown
# Plan

`/rstack:next` builds the first unchecked item, top to bottom. Mark an item `(blocked: reason)` to skip it.

- [ ] First thing to build

## Follow-ups
<!-- Cleanups queued by /rstack:next audits — outside the scope of the branch that found them. -->
```

**PRD.md**
```markdown
# PRD

## Problem
## Users
## Goals
## Non-goals
## Requirements
## Open questions
```

**HOW-IT-WORKS.md**
```markdown
# How it works

## Overview
## Architecture
## Key flows
## Data
## Decisions
<!-- Why things are the way they are. Newest first. -->
```

## Report

Finish with: the mode, the map as written, where the decision log goes, files created, verify commands and whether each passed, and any warnings (gitignored docs, failing checks, `verify: none`). Do not commit — leave that to the user or `/rstack:next`.
