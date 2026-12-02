---
name: fleet
description: Build several plan items at once — pick items that won't collide, pin the base commit, run one builder agent per item in its own git worktree, review and crossfire what each hands back, then land the branches one by one (rebase, resolve, verify, fast-forward), check the merged result once, clean up the worktrees, and record it. Opt-in and never suggested. Runs only when the user types /rstack:fleet or asks /rstack:go to orchestrate, and it asks the user to confirm the set before launching any builder. Stops before pushing. Pass a number of items or the items themselves.
disable-model-invocation: true
---

# rstack fleet

You are the orchestrator. Builder agents write code. You choose the work, brief the builders, check what comes back, and own everything that touches the default branch. "Done" means the same as in `rstack:next`: correct, clean, documented, recorded. A fleet adds one rule: **main ends green with every item merged.** Each branch passing on its own isn't enough.

A fleet is opt-in. It runs only when the user typed `/rstack:fleet` or asked `rstack:go` to orchestrate, and no rstack skill suggests or offers it. Spawning builders costs more than building one item at a time with `rstack:next`, so the user confirms the set before anything launches (step 2).

Copy this checklist into your task list:

```
[ ] 1. Load the map and state
[ ] 2. Pick a parallel set and confirm it
[ ] 3. Pin the base
[ ] 4. Brief and launch builders
[ ] 5. Review and crossfire each hand-back
[ ] 6. Land one by one
[ ] 7. Check the merged result
[ ] 8. Record and clean up
[ ] 9. Report and stop
```

Decision log: use `rstack:next`'s format and phases. You log `pick` (the set, with what you dropped in `why`), `crossfire` per branch, `verify` on main, and a `build` row for each fix you make. Builders log their own rows (step 4). You work from the main checkout, so write the item's branch name in the branch column of per-branch rows, not `git branch --show-current`.

## 1. Load the map and state

Read the `<!-- rstack:map -->` block from `CLAUDE.md`, or `CLAUDE.local.md`. No map → stop and tell the user to run `/rstack:init`.

- **Dirty tree** → stop and ask. Never stash or discard.
- List unlanded branches (`git branch --no-merged <main>`). An item ticked on one of them is in progress: leave it out of the set, and say so.
- Check out the default branch. If it tracks a remote, `git pull --ff-only`. If that fails, stop and report. Note how far main is **ahead of its remote**. Unpushed commits matter in step 3.
- Read the plan, and each candidate item in full: its done condition, the files it names, and the PRD and HOW-IT-WORKS sections it touches.
- **Foreign mode**: run steps 1–5, then remove each worktree and keep its branch (`git worktree remove <path>`), so the user can check the branch out and push it. Report the branches to push and open PRs for, and stop. Landing goes through the repo's own process, as with `rstack:land`.

## 2. Pick a parallel set and confirm it

Default 3 items, never more than 4. Take unchecked items in plan order, skipping `(blocked: …)`, and **drop any item that collides** with one already picked:

| Collides when | Why |
|---|---|
| Both change the schema or data format (migrations, stored file formats) | They're ordered and touch shared data, so run them one after another |
| Both restructure the same file, component or function | The rebase hits conflicts that can't be resolved by reading intent |
| One builds on the other's output | The second would build against a guess |
| Either needs a destructive step on a shared resource (database reset, seed, global config, a fixed port) | The agents trample each other |

Small touches to a shared file (an import, one registration line) are fine. The plan and docs always conflict, and step 6 handles that, so it's no reason to drop an item.

Check each picked item for hidden collisions before launching: read the schema or code it will touch. An item that seems to need a migration may fit an existing field, so say so in its brief. Split off any part of an item that belongs to a later item, and commit the split plan with `rstack:commit` before step 3, so the pinned base and the briefs carry the split text.

Only one item left after collisions → say so, and offer to run `rstack:next` on it instead.

**Confirm before launching.** Show the set, one line per item, plus what you dropped and why, and ask the user to confirm. Spawn nothing and commit nothing (not even a split) until they say yes. If they change the set, run the collision tests again and ask again. If they decline, stop.

## 3. Pin the base

**Worktree isolation may branch from the remote's default branch, not your local one.** If main has unpushed commits, builders then build on stale code, possibly without the very feature they extend, and every branch needs a rebase full of conflicts.

Record main's SHA (`git rev-parse <main>`). Every brief tells the builder to start with `git checkout -b <branch> <sha>` in its worktree, and to confirm that `git log -1` shows that SHA before writing code.

## 4. Brief and launch builders

One agent per item, with `isolation: "worktree"`, run in the background, all launched in **one message**. Use a mid-tier model (for example `sonnet`) for builders, because they build to a done condition and write tests.

Each brief stands alone, since the agent starts cold. It contains:

1. **The item**: its plan text verbatim, plus 3–5 lines on what done means and what's explicitly out (split-off parts; "no schema change: if you need one, stop and report").
2. **Setup**: the branch name (map conventions) and base SHA from step 3. Any untracked files the app needs to run (env files, local config), copied from the main checkout by absolute path. Install dependencies the project's way.
3. **Binding docs**: the map's learnings file and any design or convention docs it names.
4. **Process**: follow `rstack:next` steps 4–8 and 10, with these overrides:
   - **Shared resources**: never reset, seed or migrate a shared database or service. Any server you start runs on its own port; give each builder a different one. Without browser tools, write `browser unchecked` rather than claiming a UI works.
   - **Plan**: change only your own item (tick it, add your follow-ups). Leave the rest of the plan, and any summary or status section, to the orchestrator.
   - **Decision log**: append rows to the main checkout's log file by absolute path, so every builder writes to one file. Never commit it, even when the map says the log is committed; the orchestrator does that in step 8.
   - **Crossfire**: skip it and say so. The orchestrator runs it, since a builder subagent can't spawn the critic.
   - **Commit** on your branch. Never push, merge, rebase, or touch main.
5. **Report format**: branch, worktree path, commit SHAs, the tail of each verify command, what was exercised by hand (and how) and what wasn't, steps skipped and why, open questions, and one line on what a user can now do.

Tell the user what launched, the isolation rules, and that you'll land once all builders report.

## 5. Review and crossfire each hand-back

As each builder reports (don't wait for all), read the report for **what it skipped**. Builders mention skipped audits and checks only in passing. Then, for each branch:

- **Read the diff yourself**: `git diff <base-sha>...<branch>`. Look hardest at input handling, auth and guards on endpoints, edge cases in domain logic, and any data format change against **existing data**: a new required field that old records lack blocks saving them.
- **Run `rstack:crossfire`** from the branch's worktree, with `diff <base-sha>` and `item` with the item text. The builders' log rows are in the main checkout's log, not the worktree's, so take the gate status for the critic from that file for this branch. You are the builder in that exchange: fix accepted objections on the branch in its worktree with small commits and tests, then re-run verify there.
- If a quality-gate trigger or UI files apply and the builder didn't run the audit, run it now the way `rstack:next` step 6 does.
- Note anything only the merged result can show. Step 7 covers it.

## 6. Land one by one

Land the smallest, least conflicting branch first. For each branch:

1. In its worktree: `git rebase <main>`.
2. Resolve conflicts:
   - **Plan**: keep both sides' ticks and both sides' follow-ups. If both builders minted the same ID or number for new rows, renumber the later one.
   - **Docs rows both sides added** (decisions, tables, lists): keep both, in a sensible order.
   - **Code**: resolve when the intent of both sides is clear. If it isn't, `git rebase --abort` and treat the branch as not landed (below). Don't guess.
3. Run **every** verify command in the worktree. If it fails, fix the root cause on the branch with `rstack:commit` and re-verify, as `rstack:land` step 3 does. If the fix isn't small and obvious, treat the branch as not landed. A fix that changes more than a few lines gets `rstack:crossfire` again before merging.
4. From the main checkout: `git merge --ff-only <branch>`.
5. Remove the worktree and branch now, so a later verify on main doesn't pick up its copy of the code. Confirm `git merge-base --is-ancestor <branch> <main>`, then `git worktree remove <path>` (add `-f -f` only for a worktree still locked by a finished agent with a clean `git status`), then `git branch -d <branch>`. Also delete the agent's own worktree branch if the tool made one.

**Not landed**: a branch you can't rebase cleanly or get green leaves this fleet. Keep the branch, remove its worktree (`git worktree remove`, `-f` if the rebase left changes, after saying what's lost), and list it on the report's Not landed line with the reason. Its item stays unchecked on main.

Use a squash or merge commit only if the map's conventions say so.

## 7. Check the merged result

Each branch was green alone, but bugs show up where items meet: two new controls in one place, two features writing the same state, clashing identifiers or keys. Once every branch is merged:

- Run every verify command on main.
- Where the items are user-visible, exercise each item's done condition once on main: run the app, CLI or endpoint, and read the console or logs for new warnings and errors.
- Fix what you find on main in a small `fix(<component>): …` commit and verify again.
- Odd test data or fixtures that can't happen in real use get a follow-up, not a code workaround.

## 8. Record and clean up

1. **Plan**: every fleet item ticked and every builder's follow-ups present. Add each deferred crossfire objection and each step 7 finding as a Follow-up naming the file. If the plan has a status or summary section, rewrite it once for the whole fleet.
2. **SHAs and notes**: in the plan and docs, replace any SHA recorded before a rebase with the landed one (`git log --oneline <base-sha>..<main>`), and replace `browser unchecked` notes with what you actually exercised. The log is append-only: for builder rows whose evidence is a pre-rebase SHA, append a `corrects row <n>:` row with the landed SHA.
3. Commit the plan and docs with `rstack:commit`, and the decision log with them if the map says it's committed. The tree must be clean afterwards.
4. Confirm no fleet worktrees remain (`git worktree list`). Run every verify command on main one last time. A test count two or three times the usual means a worktree copy is still being picked up.
5. Stop every server you started.

## 9. Report and stop

```
✓ Fleet: <items>  merged into <main>  (<n> commits, fast-forward)
Per item:   <item> — <what a user can do now> (<what was exercised, how>)
Dropped:    <item> — <collision> (or none)
Not landed: <branch> — <why> (or none)
Crossfire:  <item> <n> accepted · <n> defended · <n> deferred · <n> open, …
Fixed by orchestrator: <defect → commit>, … (or none)
Verify:     <command> ✓ … on main after cleanup
Follow-ups: <n> queued
main is <n> commits ahead of origin/<main>
Next up:    <next unchecked item>
```

**Do not push.** Offer it in one line, since a push may deploy.

## Never

- Never let a builder touch main, push, reset a shared resource, or edit the plan beyond its own item.
- Never land a branch whose diff you haven't read.
- Never call the fleet done while its worktrees remain, or with verify run only on the branches.
- Never run more builders than there are items that pass step 2, just to keep agents busy.
