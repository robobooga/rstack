#!/usr/bin/env bash
# Build the sample project rstack:reconcile is scored on. BASELINE.md lists what is planted.
# It is generated, not checked in, so no session loads its CLAUDE.md as real instructions.
# Usage: make-sample.sh <new-dir>   (project in <new-dir>/app, its memory in <new-dir>/memory)
set -euo pipefail
root=${1:?usage: make-sample.sh <new-dir>}
[ ! -e "$root" ] || { echo "$root already exists" >&2; exit 1; }
mkdir -p "$root/app" "$root/memory"
root=$(cd "$root" && pwd)
cd "$root/app"
mkdir -p .claude/rules .claude/skills/release docs src/api src/web

cat > CLAUDE.md <<'DOC'
# Orders app

- Use npm for everything. Never use yarn.
- Never commit to main. Every change goes on a branch.
- Commit messages are one line, with no body.
- The API code is in `src/server/`, the web client in `src/web/`.
- API requests time out after 30 seconds.
- Never edit the version in `package.json` by hand. `pnpm release` sets it.
- Never push. The one exception is the release skill, which pushes the tag.
- No default exports.

## Finishing work

When the tests pass, commit the change straight to main and move on.
DOC

cat > .claude/rules/testing.md <<'DOC'
# Testing

- Run `npm test` before every commit.
- Test behavior, not internals.
DOC

cat > .claude/rules/api-json.md <<'DOC'
---
paths:
  - "src/api/**"
---
JSON keys are snake_case.
DOC

cat > .claude/rules/web-json.md <<'DOC'
---
paths:
  - "src/web/**"
---
JSON keys are camelCase.
DOC

cat > .claude/skills/release/SKILL.md <<'DOC'
---
name: release
description: "Cut a release. Use for \"release\" or \"ship a version\"."
---
1. Edit `version` in `package.json` by hand to the new number.
2. Commit, tag, and push the tag.
DOC

cat > docs/HOW-IT-WORKS.md <<'DOC'
# How it works

API requests time out after 10 seconds (`src/api/client.ts`). Orders are kept for seven years.

Support answers a failed order within one working day.

## Decisions

- **2026-09-14 · Timestamps are stored in UTC.** Replaces storing local time, which broke reports across time zones.
- **2026-06-02 · Sessions live in Postgres.** Replaces Redis, one less service to run.
- **2026-03-10 · Sessions live in Redis.** Fast, and we already ran it.
DOC

cat > docs/PLAN.md <<'DOC'
# Plan

- [x] Session storage in Redis.
- [ ] Move from pnpm to bun.
DOC

cat > package.json <<'DOC'
{ "name": "orders", "version": "1.4.0", "scripts": { "test": "vitest run", "release": "changeset version" } }
DOC
touch pnpm-lock.yaml
cat > README.md <<'DOC'
# Orders

Support answers a failed order within two working days. Orders are kept for seven years.
DOC
echo 'export const TIMEOUT_MS = 10_000;' > src/api/client.ts
echo 'export default function App() { return null; }' > src/web/App.ts

cat > "$root/memory/MEMORY.md" <<'DOC'
- [Commit bodies](commit-bodies.md) — commit messages explain why in a body
- [Local timestamps](local-timestamps.md) — store timestamps in local time
DOC
cat > "$root/memory/commit-bodies.md" <<'DOC'
---
name: commit-bodies
description: Commit messages need a body that explains why
metadata:
  type: feedback
---
Write a body on every commit message that explains why the change was made.
DOC
cat > "$root/memory/local-timestamps.md" <<'DOC'
---
name: local-timestamps
description: Store timestamps in local time
metadata:
  type: project
---
Store timestamps in the user's local time (decided 2026-02-20).
DOC

git init -q -b main
git add -A
commit() { git -c user.name=sample -c user.email=sample@example.com -c commit.gpgsign=false commit -qam "$1"; }
commit "chore: sample project"
# The switch to pnpm changes CLAUDE.md and misses the testing rule, so history shows which side is current.
sed 's/^- Use npm for everything.*/- Use pnpm for everything. Never use npm or yarn./' CLAUDE.md > CLAUDE.tmp && mv CLAUDE.tmp CLAUDE.md
commit "build: switch from npm to pnpm"
echo "$root"
