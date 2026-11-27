---
name: up-to-speed
description: "Bring the user or a fresh agent up to speed on an rstack project — what's been built and landed, what's in progress, what's blocked or unverified, what's next, and the one command to run next. Read only. Use at the start of a session or loop iteration, or when the user says \"catch me up\", \"where are we\", \"what's been done\", \"status\", or \"up to speed\". Pass since <ref, date, or duration> to set the window, and brief for a short form meant for loops."
---

# rstack up to speed

Rebuild the picture of a project from what's on disk: the plan, git, the decision log, and the docs. Nothing from earlier conversation is assumed. A new session, a fresh agent, or the next iteration of a loop should be able to act on the report alone.

**Read only.** Never edit, commit, stash, check out, fetch, or pull. If something needs fixing, say so in the report.

## Arguments

- `since <ref | date | duration>` sets the window: a commit or tag (`since a1b2c3d`), a date (`since 2026-11-20`), or a duration (`since 6h`, `since 3d`). Default: the last 24 hours. If nothing landed in that window, widen it to the last 10 commits on main and say so.
- `brief` gives the short form (see Report). Use it inside loops and when another agent is the reader.

## 1. Read the map

The `<!-- rstack:map -->` block in `CLAUDE.md`, or `CLAUDE.local.md`. Note mode, main branch, plan, learnings file, decision log, verify commands.

No map → the project isn't set up for rstack. Still report what git shows (steps 2 and 3), skip the plan parts, and suggest `/rstack:go` to set it up.

## 2. Read git

Run these, in one batch where you can. Keep output bounded: `--max-count=30` on every log.

| What | How |
|---|---|
| Current branch, dirty files | `git status --short --branch` |
| An operation stopped halfway | `.git/rebase-merge`, `.git/rebase-apply`, `.git/MERGE_HEAD`, `.git/CHERRY_PICK_HEAD` exist |
| Landed in the window | `git log <main> --since=<window>` (or `<ref>..<main>`), `--format='%h %ad %s' --date=short` |
| Unlanded branches | `git for-each-ref refs/heads --format='%(refname:short) %(committerdate:relative)'`, then for each branch other than main, `git log --oneline <main>..<branch>` |
| Unverified commits | `git log <main> --since=<window> --grep='\[unverified\]$' --format='%h %s'`, and the same on each unlanded branch |
| Unpushed work | `git rev-list --count <upstream>..<main>` when main tracks a remote. Use the last-known remote state; don't fetch |
| Stashes | `git stash list` |

Group commits by their `type(component)` scope rather than listing them raw. Ten commits on one feature are one line.

## 3. Read the plan

From the plan file in the map:

- **Done in the window**: items ticked by commits in the window. Match them to the commits from step 2.
- **Up next**: the first unchecked item that isn't `(blocked: …)`. This is what `/rstack:next` would build.
- **Blocked**: every `(blocked: …)` item, with its reason.
- **Follow-ups**: how many are queued. Name the oldest two or three.

If the plan is a tracker (`github issues, label:ready`) and its CLI is available and signed in, read it. Otherwise say the plan lives in the tracker and skip it.

Read only what the report needs. Don't read PRD or HOW-IT-WORKS unless a commit in the window changed them. Then a one-line note of what changed is enough.

## 3b. Read the decision log

If the map has a `decisions` path and the file exists, read its rows in the window (by `ts`), at most the last 50 (`tail -n 50`). Columns: `ts, branch, phase, decision, why, evidence, result`.

- **In progress**: for each unlanded branch, its last row says which step it reached. Use it for "what's left".
- **Watch**: rows whose result is `unverified` or `open`, and every `skip` row with its reason.
- **Why**: when a plan item was split or a Follow-up queued, the row's `why` is the one-line reason. Quote it rather than guessing.
- **Strikes**: a branch whose last row is a `strike` is mid-fix. List it under Watch with the premise from its `why`.
- **Premise**: a `premise` row means two fixes failed on one assumption. Quote the premise and whether it held. If its branch has no `green` verify row after it, list it under Watch as stuck. Check this against all of that branch's rows in the file (`awk -F'\t' '$2=="<branch>"'`), not only the last 50.

A row whose decision starts `corrects row <n>:` supersedes line `n` of the file. The format is owned by `rstack:next`'s Decision log section. If the log and git disagree (a `verify green` row on a branch with an `[unverified]` commit), report the mismatch. No `decisions` key or no file → skip this step silently.

## 4. Work out the state

Name one state, the first that fits:

| State | Signs | Suggested command |
|---|---|---|
| **Interrupted** | A rebase, merge, or cherry-pick stopped halfway | Finish or abort it by hand. Give both commands |
| **Mid-item** | On an rstack branch with uncommitted changes, or commits whose plan item isn't ticked yet | `/rstack:go` (resumes the item) |
| **Dirty on main** | Uncommitted changes on main | None. The user decides what they are |
| **Ready to land** | An rstack branch committed and ticked, not merged, own mode | `/rstack:go land it` |
| **Ready for next** | On main, clean, with an unchecked unblocked item | `/rstack:go` |
| **Plan empty** | No unchecked unblocked items | `/rstack:go plan …`, or a Follow-up via `/rstack:go refactor …` |

Several unlanded branches → list them all, and base the state on the current branch.

## Report

Default form:

```
<project> · <state> · on <branch> · window: <since>

Done
- <plan item or grouped scope> (<n> commits, <landed | on branch>)
In progress
- <branch>: <item>, <what's left>
Watch
- <unverified commits, blocked items, skipped steps or open rows from the log, stashes, unpushed count, interrupted ops>
Up next
- <next unchecked item>  ·  <n> follow-ups queued
Changed docs
- <HOW-IT-WORKS: added the sync flow>   (omit if none)

Next: <suggested command>
```

Leave out any section with nothing in it. Never pad.

`brief` form, for loops and agents, at most five lines:

```
state: <state> · branch: <branch> · tree: <clean|dirty>
done: <n items since <window>: item, item>
watch: <the single most important warning, or none>
next item: <next unchecked item>
next: <suggested command>
```

## Never

- Never change anything: no file edits, commits, stashes, checkouts, fetches, or pulls. This is what makes it safe to run at the top of every loop iteration.
- Never guess at work that isn't on disk. If the plan and git disagree (a ticked item with no commit, commits whose item isn't ticked), report the mismatch rather than resolving it.
- Never run verify commands. Say what was verified only from the commits (a `[unverified]` subject suffix, or none).
