---
name: next
description: Build the next item in the project plan, all the way to done — on its own branch, verified, quality-gated when the change calls for it, docs and CLAUDE.md updated, plan ticked, cross-examined by a critic, committed. Stops at the commit; never pushes, opens PRs, or merges. Use when the user says "build the next thing", "next item", "continue the plan", "what's next", or starts a session wanting to pick up planned work. Pass item text or a number to pick a specific item.
---

# rstack next

"Done" means **correct, clean, documented, and recorded** — not just correct. Every step below is part of done. Copy the checklist into your task list at the start; a step you skip stays on the list as `skip: <reason>`, never silently dropped.

```
[ ] 1. Load the map
[ ] 2. Preflight git and pick the item
[ ] 3. Branch
[ ] 4. Build
[ ] 5. Verify
[ ] 6. Audit when called for
[ ] 7. Update docs and learnings
[ ] 8. Update the plan
[ ] 9. Crossfire
[ ] 10. Commit and stop
```

## Decision log

Steps marked **Log** append one row to the map's `decisions` file, so a later session can see why the item went the way it did without this conversation. Log decisions and checkpoints, not every action: about 5–8 rows per item.

Columns, tab-separated, one line per row:

```
ts	branch	phase	decision	why	evidence	result
```

- **phase**: `pick`, `resume`, `split`, `build` (a fork in the design you chose, and the option you didn't take), `verify`, `strike` and `premise` (see Two strikes under Rules), `audit`, `crossfire`, or `skip`.
- **decision** and **why**: one plain sentence each.
- **evidence**: a pointer, never prose. One of: a commit SHA, a `path` or `path:line`, or `cmd: <command>` (a verify command, except in `strike` and `premise` rows).
- **result**: a short outcome: `started`, `green`, `failed then fixed`, `3 fixed · 2 queued`, `unverified`. Use `open` only for something still unresolved that needs the user. `rstack:up-to-speed` flags every `open` and `unverified` row.

Append with one `printf`, writing the header first if the file doesn't exist. Keep every cell on one line with no tabs, and rewrite any text that has them:

```bash
log=docs/decisions.tsv   # the map's decisions path
[ -f "$log" ] || printf 'ts\tbranch\tphase\tdecision\twhy\tevidence\tresult\n' > "$log"
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$(git branch --show-current)" verify "ran every verify command" "gate for commit" "cmd: npm test" green >> "$log"
```

The log is append-only. A wrong row gets a new row that corrects it, with a decision that starts `corrects row <n>:`, where `n` is the wrong row's line number in the file (append-only keeps line numbers stable; `ts` isn't unique). Never edit or delete a row, including rows from earlier items.

No `decisions` key in the map → skip logging, and say once in the report: `no decision log: re-run /rstack:init to add one`.

## Rules

Rules are short skills in this plugin, named `rule-<name>`, that never fire on their own. This index is the only list of them; `rstack:crossfire` reads it from here. Before a rule shapes a decision, read its file in full: `../rule-<name>/SKILL.md` from this skill's base directory. Cite only rules you read this run.

When a rule changes a decision, name it in that log row's `why` (`rule-smallest-diff: the item asks for one format`) and on the report's Rules line.

- **rule-two-strikes**: two fixes that rest on the same premise have failed the same check. Write the premise down and test it before a third fix.
- **rule-smallest-diff**: sizing any change. The smallest change that meets the done condition, delete before adding, and every new file, export, option, flag or dependency traces to the item.
- **rule-deterministic-first**: adding an LLM call, or a step that classifies, extracts, routes or judges. A rule, lookup or script first, and the model only where that baseline measurably fails.

**Two strikes**, steps 4 through 9: a fix that fails its check (a verify run, a reproduction, a test, a crossfire fix) is a strike. **Log** `strike` for each: decision is the fix you tried, why is the premise it rested on, evidence `cmd: <the check that failed>`, result `failed`. When a second strike shares a premise with an earlier one, stop fixing and read `rule-two-strikes`. Test the premise directly, then **Log** `premise`: decision is the premise in one sentence, why is `rule-two-strikes: <what both fixes assumed>`, evidence `cmd: <the command that tested it>` or the test's `path`, result `holds` or `false`. Make the third attempt from what the test showed.

## 1. Load the map

Read the `<!-- rstack:map -->` block from `CLAUDE.md`, or `CLAUDE.local.md` in foreign mode. It gives the plan, docs, learnings file, default branch, conventions, and verify commands.

No map → stop and tell the user to run `/rstack:init`. Don't improvise paths.

## 2. Preflight git and pick the item

- **Dirty working tree** → stop and ask. Never stash or discard someone's changes.
- **On an rstack branch with work in progress** → this is a resumed item. Confirm with the user, then continue from the first unfinished step. Read this branch's last rows in the log to see where it stopped. **Log** `resume`.
- **On the default branch** → if it tracks a remote, `git pull --ff-only`. If that fails, stop and report.

Pick the item: the argument if given, otherwise the first unchecked `- [ ]` in the plan, top to bottom, skipping `(blocked: …)`. Read the PRD and HOW-IT-WORKS sections relevant to it. **Log** `pick`: the item, why this one (first unchecked, passed in, or a Follow-up), evidence the plan's path (not a line number, since step 8 can shift it).

If the item is too big for one branch or too vague to verify, split it in the plan into sub-items and take the first. **Log** `split`: how you split it and why. If you can't tell what "done" means for it, ask now — once — before building.

## 3. Branch

Create the branch from the up-to-date default branch, following the map's conventions (default: `feat/<slug>`, `fix/<slug>`, `chore/<slug>`). All work happens here.

## 4. Build

Build the item. Where the project has tests, add tests for the new behavior — assert on observable outcomes, not internals. For a bug, reproduce it first and keep the reproduction as a test. If you can't reproduce it, stop and report what you tried. A failed fix here counts toward Two strikes. For a refactor, behavior must not change: run verify before starting so you know it was green, and change a test only when it was coupled to internals, never its assertions about behavior.

If the item has an `Experiment:` (from `rstack:shape`), run that experiment before committing to a design, pick the option it showed works, and **Log** `build` with the result as evidence. Don't ask the user a question an experiment can settle.

If the item changes what a user interface looks like or how it's used, follow `rstack:ui-craft`.

Size the change by `rule-smallest-diff`, and check any LLM call or judging step against `rule-deterministic-first`.

**Log** `build` for each real fork: two workable designs and you picked one, or you went past what the item said. Not for routine choices.

## 5. Verify

Run **every** verify command from the map. All must pass.

- Fix failures at the root cause. Never weaken, skip, or delete a test to get green.
- If the item's `Done when:` names a check the verify commands don't cover (a real input, a measurement, a reference to compare against), run it too, and keep its output for the report. If you can't run it, the item is **unverified** on that point.
- If the change is user-visible and you can exercise it (run the CLI, hit the endpoint, drive the UI), do that too — passing tests are evidence, not proof.
- `verify: none` → the work is **unverified**. Say so in the commit message and report; never call it done.

Keep the tail of each command's output for the report.

**Log** `verify`: one row per run of the verify set, evidence `cmd: <command>` for the command that decided the result. If it failed first, say what the root cause was in `why`. Log `verify: none` as result `unverified`.

## 6. Audit when it's called for

No audit runs on every item. Two run only when there's a reason, both on the **whole branch diff** against the default branch (committed and uncommitted):

- **Quality gate.** If any trigger in `../quality-gate/SKILL.md` (Triggers) was true of this item, run `rstack:quality-gate` with `diff <default-branch>`. It runs the SWE and security audits, applies fixes in touched code, queues follow-ups in the plan, and re-runs verify. Watch for those triggers from step 4 on and note each when you see it.
- **UI audit.** If the diff changes web UI files (listed under Modes in `../ui-audit/SKILL.md`), invoke `rstack:ui-audit` with `diff <default-branch>`. Triage its findings with the quality gate's table (step 3 in `../quality-gate/SKILL.md`), re-run all verify commands after fixing, and put its `Not checked` list in the report.

**Log** `audit` for each that ran: which one and its trigger in `why`, the count of fixes applied and follow-ups queued, evidence the plan's Follow-ups `path:line` or the audited `path`. Neither ran → **Log** `skip`: `no audit`, why the triggers didn't apply, evidence the plan's path.

## 7. Update docs and learnings

Docs — update what the change made stale, nothing more:
- **HOW-IT-WORKS**: new or changed architecture, flows, data, or a decision worth a "why" entry.
- **PRD**: only if scope or requirements actually changed.
- **README / user docs**: user-visible behavior, setup, commands, config.

Learnings — write to the map's learnings file only what is **persistent and non-obvious**: a gotcha that cost time, a convention the code doesn't make obvious, a command that must be run a particular way, a constraint from outside the code. Not: what you just built, anything the code or git history already says, anything only relevant to this item. Edit an existing entry rather than adding a near-duplicate. Nothing qualifying → write nothing.

In **foreign** mode, learnings go to `CLAUDE.local.md`. If one would help the repo's own team, list it in the report as a proposal instead of writing their `CLAUDE.md`.

## 8. Update the plan

Tick the item (`- [x]`) in place. If the item was passed in and wasn't in the plan, add it as a ticked item above the first unchecked one, so the plan still records what was built. If it came from **Follow-ups**, remove it from there. Add the audit's follow-ups under **Follow-ups**. If you split the item, the remaining sub-items stay unchecked.

In foreign mode with a tracker as the plan, don't modify the tracker — put the follow-ups in the report.

## 9. Crossfire

Run `rstack:crossfire` with `diff <default-branch>` and `item` followed by the item text, verbatim. This is the last look before commit: a fresh critic nitpicks the whole branch, including the docs and plan changes. You answer each objection by accepting and fixing it, defending it with evidence, or deferring it to Follow-ups. Crossfire re-runs verify itself if it fixed anything. Log that run as a `verify` row like step 5's, so the log's last green matches the code being committed.

**Log** `crossfire`: decision `<n> objections`, result `<n> accepted · <n> defended · <n> deferred`. Evidence is the `path:line` of the first accepted fix, or the plan's Follow-ups `path:line` if it only deferred, or the plan's path if it changed nothing. Log each objection still disputed after the rebuttal round as its own `crossfire` row with result `open`. Open rows don't block the commit, but the report lists them. When the user settles one, append a `corrects row <n>: resolved, <how>` row. `rstack:up-to-speed` then stops flagging it. If crossfire was skipped, log `skip` with its reason.

## 10. Commit and stop

Before committing, check the rows this item added (any step skipped gets a `skip` row with the reason first):

- a SHA resolves with `git cat-file -e <sha>`
- a `path` or `path:line` exists, and the line is within the file
- a `cmd:` is one of the map's verify commands, except in `strike` and `premise` rows, where it is the command that was run

A row that fails gets a correcting row with evidence that resolves. A committed log (`(committed)` in the map) goes in the same commit as the plan update. A local log is never committed.

Commit on the branch with the `rstack:commit` skill: `type(component): subject`, split into logical commits, plan/docs/learnings updates committed with the change they belong to, unverified work marked.

**Stop here.** Do not push, open a PR, or merge — the user does that, or runs `/rstack:land`.

## Report

Keep it short:

```
✓ <item>  on <branch>  (<n> commits)
Verify:     <command> ✓ … (or UNVERIFIED: why)
Gate:       <n> fixes applied · <n> follow-ups queued (or: skipped, <reason>)
UI:         <what rstack:ui-audit couldn't check> (leave out if it didn't run)
Crossfire:  <n> accepted · <n> defended · <n> deferred · <n> open
Rules:      <rule> → <the choice it changed>, … (or none)
Docs:       <files touched, or none>
Learnings:  <entries added, or none>
Log:        <n> rows, evidence checked (or: no decision log)
Next up:    <next unchecked item>
```

Then list anything the user must decide: open crossfire objections, Critical or High security findings the gate left unfixed, proposed learnings for a foreign repo, blocked items, or a split you made.
