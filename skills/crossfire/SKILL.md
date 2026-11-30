---
name: crossfire
description: "Adversarial pre-commit review — a fresh senior-dev critic nitpicks the diff, the builder defends each objection with evidence or accepts it, and real bugs get reproduced and fixed. Run by /rstack:next just before it commits; also use directly when the user says \"crossfire this\", \"nitpick my changes\", \"play devil's advocate on this diff\", or \"tear this apart before I commit\". Pass diff [base] for the branch against base (default), or a path."
---

# rstack crossfire

Two roles argue over one diff before it's committed:

- **The critic** is a senior dev who didn't write the change and wants to block it. It runs as a fresh subagent, so it has no access to the builder's reasoning and doesn't share its blind spots.
- **The builder** is you, the agent that made the change. You answer every objection. You defend the change where the evidence supports it, and where it doesn't, you accept the objection and fix it.

Nobody wins the argument by sounding sure. Each objection is settled by evidence: a test, a command, a `file:line`. A bug the critic claims is either reproduced and fixed, or disproved by running code.

## Arguments

- none, or `diff [base]`: the whole branch diff against `base`, committed and uncommitted (default: the map's main branch, or the repo's default branch).
- `<path>`: the same diff limited to that file or directory (`-- <path>`), plus new files under it.
- `item <text>`: what the change was meant to do, verbatim, quotes and all. `rstack:next` passes the plan item. Without it, the critic infers intent from the diff and commit messages.

## 1. Brief the critic

Spawn one subagent (the Agent tool, general-purpose). If you can't spawn one (no Agent tool, as inside a worker subagent), stop here: report `Crossfire: skipped (<reason>)` and, under `rstack:next`, log a `skip` row. Don't review the diff yourself in its place, since the point is a reviewer that isn't you.

Give it only these inputs:

- the scope and how to get it: `git diff <base>...HEAD`, plus `git diff HEAD` for uncommitted changes, plus every untracked file from `git ls-files --others --exclude-standard`, read in full. New files are often untracked until commit, and a diff alone leaves them out
- the item text, if you have one
- the map's verify commands, so it knows what already passed. With no map, say none were given
- the rules index: the list under `## Rules` in `../next/SKILL.md` from this skill's base directory, with the absolute path of each `rule-<name>/SKILL.md` it names
- the absolute path of `../quality-gate/SKILL.md`, and whether the gate ran on this branch: `ran` if the decision log has an `audit` row for this branch naming `rstack:quality-gate`, `skipped` if it has the step 6 `skip` row, `unknown` with no log. This is a fact from the log, not your reasoning
- the prompt below

Don't include your own explanations, design notes, or what you think is risky. The critic has to find those itself.

```
You are a senior engineer reviewing a change before it's committed. Read only: don't edit,
stage, or commit anything. You didn't write it, and your job is to find every reason it
shouldn't merge. Read the diff, then read the surrounding code it calls and the code that
calls it. A diff read on its own misses most real bugs.

Hunt, in this order:
1. Bugs: wrong logic, off-by-one errors, unhandled empty, null, or error cases, races, wrong
   assumptions about callers, broken existing behavior.
2. Gaps against the stated intent: things it claims to do but doesn't, or does only partly.
3. Rule breaks, against the rules index you were given. Read a rule's file before objecting
   under it. Always check: every added file, export, option, flag, layer or dependency the
   stated intent doesn't need (rule-smallest-diff), and every new LLM or model call with no
   rule, lookup or script baseline it was scored against (rule-deterministic-first).
4. Missing or weak tests: behavior the tests don't pin down, or assertions that would pass
   on broken code.
5. A missed quality gate, only if you were told it was `skipped` or `unknown`: read the
   Triggers section of the quality-gate file and check the diff against it. Each trigger
   the diff plainly hits is a `gate` objection, citing the line that hits it. Hits only in
   tests, docs or comments don't count.
6. Nits: naming, unclear code, dead code, inconsistency with the code around it, docs that
   no longer match.

Be specific and be harsh. Don't pad and don't praise. Return a numbered list, one objection
each, in this format:

<n>. [bug|gap|rule|test|gate|nit] <file>:<line> — <the claim in one sentence>
   Failure: <concrete input or state → wrong result> (required for bug and gap)
   Rule: <rule-name> (required for rule)
   Trigger: <the quality-gate trigger it hits> (required for gate)
   Fix: <what you'd change>

If you find nothing at a level, say so for that level. Don't invent objections to fill it.
```

Wait for the list before going on. The subagent may run in the background, and nothing here proceeds without its objections. Keep its ID, since step 3 sends it the rebuttals.

## 2. Answer every objection

Go through the list in order and give each objection one verdict:

| Verdict | When | What you do |
|---|---|---|
| **Accept** | The objection is right | Fix it now. For a `bug`, reproduce it first and keep the reproduction as a test where the project has tests |
| **Defend** | The change is right and you can prove it | Cite the evidence: a test that covers the case, a command you ran and its output, or the `file:line` that rules the failure out |
| **Defer** | The objection is right, but the problem already exists on the base branch (check it there), or the fix is a structural redesign | Queue it as a Follow-up in the plan with a one-line why. If there's no map, or the plan is a tracker, list it in the report instead |

Rules for the builder:

- **A defense needs evidence.** "It's fine", "by design", and "unlikely" aren't defenses. If the only support is your own reasoning, say `reasoned` and keep it short. The critic can then press it.
- **Run a claimed bug's failure scenario before you defend against it.** If it reproduces, accept. If it doesn't, your defense is what you ran and what it printed.
- **A bug this change causes is never deferred**, even when it shows up in a file the diff didn't touch, such as a caller broken by a changed signature. Defer only what the base branch already had.
- **A rule objection is defended with what the rule's Gate asks for**, such as the item's words that need an addition, or a baseline and both scores. Without that, accept it.
- **A gate objection is accepted by running the gate**: `rstack:quality-gate` with `diff <base>`, triaging its findings as it says. Under `rstack:next`, log it as an `audit` row. Defend only by showing the cited line isn't the trigger, such as a constant rather than untrusted input.
- **Nits are cheap.** Accept a nit in touched code when the fix is local and doesn't change behavior. Defend one only when it contradicts a convention the repo states, and cite where.
- **Don't argue for the sake of it.** You aren't scored on how many objections you defend. A change that survives with three real fixes is a better result than one where every objection was defended.

## 3. One rebuttal round

Send the critic (SendMessage to its ID) every **Defend** with its evidence, every **Defer** with its reason, and the diff of every **Accept** fix. Ask it to answer each one with `withdrawn` (or `fixed`, for an Accept) or `stands: <why the evidence, reason, or fix doesn't settle it>`. If the critic can't be reached, spawn a fresh one with the same inputs as step 1 plus its objections and your answers.

- `withdrawn` → closed.
- `stands` on an Accept fix → the fix is incomplete or caused something new. Fix it, or mark it **open**.
- `stands` on a Defer → defer only if you can show the problem on the base branch. Otherwise treat it as a `bug` or `gap` that stands.
- `stands` on a `bug` or `gap` → run the critic's new reasoning. If it reproduces, accept and fix. If you still can't make it fail, mark it **open** for the user, with both sides in one line each.
- `stands` on a `gate` → run the gate.
- `stands` on a `rule` → accept it, or mark it **open** with the item text or baseline you cited.
- `stands` on a `test` or `nit` → your call. Accept, or record it as defended with the critic's dissent noted.

Stop after this round. One round settles most disputes, and a longer debate only rewards whichever side argues more persistently. Whatever is still disputed goes to the user.

## 4. Re-verify

If you accepted anything, run every verify command from the map again. All must pass. A failure gets fixed at its root cause, never by weakening or skipping a test. If the root cause is an accepted fix that can't be made to work, revert that fix and mark its objection **open**. Then re-check any docs or plan text the fixes made stale.

With no map, use verify commands the user gave you. If there are none, say `UNVERIFIED` in the report next to the accepted fixes.

## Report

```
Crossfire:  <n> objections · <n> accepted · <n> defended · <n> deferred · <n> open
Verify:     <command> ✓ … after fixes (or: no fixes, or UNVERIFIED: why)
Accepted:   <n>. <file:line> <one-line fix>   (one line each)
Defended:   <n>. <file:line> <evidence> (withdrawn | dissent noted)
Deferred:   <n>. <Follow-up text>
Open:       <n>. <critic's claim> / <builder's evidence>   (needs the user)
```

Leave out empty lines. When run on its own (not from `rstack:next`), end with the open items the user has to decide. Fixes stay uncommitted unless the user asks for a commit.

## Never

- Never give the critic your reasoning, the conversation, or a list of what to look at. An independent review depends on that.
- Never defend a claimed bug without running its failure scenario.
- Never weaken, skip, or delete a test to make an objection go away.
- Never run more than one rebuttal round.
- Never defer a bug this change introduced.
