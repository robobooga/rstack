---
name: go
description: "Single entry point for the rstack build loop. Describe the outcome in plain words and it picks the route (setup, next item, feature, fix, refactor, shape, plan, review, gate, reconcile, prompt audit, land, status), says which, and runs it. Use for /rstack:go, \"rstack this\", or planned project work that names no specific rstack skill."
---

# rstack:go

One command, any outcome. Read the request and the repo state, pick **one route**, say which in one line, then run it. The routes reuse the rstack skills, so every route that changes code finishes the same way: verified, documented, recorded, committed on a branch, stopped.

The individual skills (`/rstack:init`, `/rstack:next`, `/rstack:fleet`, `/rstack:shape`, `/rstack:quality-gate`, `/rstack:reconcile`, `/rstack:prompt-audit`, `/rstack:land`, `/rstack:commit`, `/rstack:crossfire`, `/rstack:up-to-speed`) still work on their own. This skill only decides which to run and with what input.

## 1. Read the state

Gather these before routing. Don't build anything yet.

1. **Map** — the `<!-- rstack:map -->` block in `CLAUDE.md`, or `CLAUDE.local.md`. Note mode, plan, main branch.
2. **Git** — current branch, dirty or clean, commits ahead of main.
3. **Plan** — unchecked items and Follow-ups, if the map points to a plan file.

## 2. Route

Go down this list and take the **first** match.

| # | Condition | Route |
|---|---|---|
| 1 | "catch me up", "where are we", "what's been done", "status", "up to speed" | **Up to speed** |
| 2 | No map, and the route isn't Review, Reconcile or Prompt audit | **Setup**, then continue routing the original request |
| 3 | On an rstack branch with unfinished work, and the request doesn't name different work | **Next** (resume) |
| 4 | "land", "merge", "ship it", "merge to main" | **Land** |
| 5 | Instructions that disagree: "our rules conflict", "clean up CLAUDE.md", "which rule is right", "check our docs and memory for contradictions". Not git merge conflicts | **Reconcile** |
| 6 | Prompts or instruction files that are dated, bloated or badly worded: "audit my prompts", "are these instructions outdated", "trim this skill" | **Prompt audit** |
| 7 | "quality gate", "gate this", "harden", "audit and fix", "fix the security and quality issues" | **Gate** |
| 8 | "review", "audit", "is this safe", "check my changes" | **Review** |
| 9 | The user explicitly asks to orchestrate: "orchestrate", "fleet", "run these in parallel with agents". Never take this route on your own, even for several items at once | **Fleet** |
| 10 | "shape this", "what is this called", "what am I missing", "how would an expert do this", with no request to build or plan | **Shape** |
| 11 | "plan", "think through", "what should we build", "add to the plan", a request for several things at once that aren't plan items yet | **Plan** |
| 12 | Request matches an unchecked plan item or a Follow-up (same intent, even in other words) | **Next** with that item, or **Refactor** if it's a Follow-up |
| 13 | Something is broken: an error, a failing test, "X doesn't work", "bug" | **Fix** |
| 14 | "clean up", "refactor", "tidy", "simplify", "pay down" with no behavior change | **Refactor** |
| 15 | A specific new behavior or change | **Feature** |
| 16 | No request, or "next", "continue", "what's next" | **Next** if the plan has an unchecked item. Otherwise take **Up to speed** |

**When it's unclear**, take the most likely route and say why in the route line. Ask only when two routes would do substantially different work, for example a request that could be a small fix or a redesign. Ask once, with the two options.

**Compound requests** ("build X and land it") run routes in order. Run Land only when the user asked for it in this request.

Start the reply with the route line:

```
Route: Fix — "login 500s on empty password" isn't in the plan and describes a broken behavior
```

## 3. Routes

### Up to speed
Run `rstack:up-to-speed`, passing on any `since` or `brief` from the request. Read only, works without a map, and never resumes or builds anything, even on a branch with work in progress.

### Setup
Run `rstack:init`. If the user's request wasn't just "set up", continue routing it once the map exists. Setup leaves files uncommitted, and `rstack:next` stops on a dirty tree, so in **own** mode commit the setup with `rstack:commit` (`chore(rstack): …`) before continuing. Foreign mode writes only excluded files, so nothing to commit.

### Next
Run `rstack:next`, passing the item when a specific one was matched. Nothing else to add.

### Fleet
Opt-in: only when row 9's wording is in the request. `rstack:fleet` can't be invoked by the model, so read `../fleet/SKILL.md` from this skill's base directory and follow it, passing a count or the items when the request names them. It asks the user to confirm the set before launching. It picks items that won't collide, builds each with its own agent in a worktree, and lands them on main one by one. In foreign mode it stops with the reviewed branches instead of landing.

### Shape
Run `rstack:shape` on the request. Report what it found and stop. Write its items into the plan only if the user asks, the way the Plan route does.

### Feature
A concrete small change: turn the request into one plan-item sentence that says what done looks like ("Add CSV export to the reports page, one row per report").

A vague request (no clear done condition), a big one, or new ground for this repo (a field or technique it hasn't used): run `rstack:shape` first, and ask the user its **Decide** choices, once. One item back → use it. More than one → the request is too big for one branch, so take the **Plan** route with shape's result, and build its first item only if the user agrees.

Run `rstack:next` with the item. It builds it and records it in the plan.

### Fix
Write the item as the symptom plus how to reproduce it ("Fix: login returns 500 on an empty password; POST /login with password=''"). Run `rstack:next` with it. Its build step reproduces the bug first and keeps the reproduction as a test. If you can't reproduce it, stop before any fix and report what you tried. Don't fix a guess.

### Refactor
Use the Follow-up the request matched, or the request itself. If the user said only "refactor" or "clean up", list the Follow-ups and ask which. Run `rstack:next` with it. Its build step keeps behavior unchanged and verify green before and after. If the refactor needs a behavior change to work, stop and report that. It's a Feature.

### Review
Read only. Nothing gets edited or committed.

1. Scope: the branch diff against main when on a branch, uncommitted changes when on main, or the path the user named.
2. Run `rstack:quality-gate report` with the scope: `diff <main>` for a branch, no scope on main, or the path. It runs the code audits, plus the UI audit when the scope has UI files.
3. Report the findings, most severe first. Offer, in one line, to run the **Gate** route to fix them.

### Gate
Run `rstack:quality-gate` in fix mode, passing any scope from the request. It runs the code audits (and the UI audit when UI files are in scope), fixes what's in touched code, queues the rest as Follow-ups, re-verifies, and commits on a branch. Use it when the user asks, or when a run showed the code is weak on security or basic SWE practice and the user agrees.

### Reconcile
Run `rstack:reconcile`. It works without a map, reports first, and edits only what the user approves.

### Prompt audit
Run `rstack:prompt-audit`, passing any path from the request. It works without a map, reports first, and edits only what the user approves.

### Plan
1. Work out what to build with the user. Use `deep-dive` if it's installed. Otherwise ask the few questions that decide scope: the goal, what done looks like, what's out.
2. Run `rstack:shape` on the result, and ask the user its **Decide** choices.
3. Write shape's items into the plan, in build order, and list its **Later** scope in the report for the user to plan another time, not in the plan. Update the PRD only if goals or scope changed, including terms from shape that the PRD should use.
4. In **own** mode, commit the plan with `rstack:commit` (`docs(plan): …`) on the current branch, since `rstack:next` needs a clean tree. Foreign mode with a tracker as the plan: don't modify the tracker. List the items in the report instead.
5. Stop. Build only if the user asked for that in the same request, and then take **Next**.

### Land
Run `rstack:land`. In foreign mode it stops and says to push and open a PR. That's expected, so pass it on as is.

## 4. Never

- Never route to a route the repo can't take: Land in foreign mode, or any code route with a dirty tree that isn't the resumed item. Report why instead.
- Never push, open a PR, or merge outside `rstack:land` and `rstack:fleet`.
- Never suggest or offer Fleet, in a route line, a report or a "what's next". Several items go to Next one at a time unless the user asks to orchestrate.
- Never skip a step of a skill because the router called it. The skill's own rules hold.

## Report

The route line, then the report of the skill that ran. For compound requests, one report per route, in order. End with what's next: the next plan item, or the decision the user needs to make.
