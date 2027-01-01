# rstack

A small build loop for planned work, installable as a plugin in Claude Code and Codex. "Done" means correct, clean, documented, and recorded.

## Install

### Claude Code

```
/plugin marketplace add robobooga/rstack
/plugin install rstack@rstack
```

This installs all sixteen skills plus the rules they apply, and `/plugin update rstack` keeps them current. Plugin skills are namespaced under `rstack:`, so the commands are `/rstack:go`, `/rstack:next`, `/rstack:land`, and so on. Asking in plain words ("build the next plan item") works too.

Upgrading from `npx skills add robobooga/rstack`? Remove those `rstack-*` skills first, or you'll have every skill twice under two names.

### Codex CLI

```sh
codex plugin marketplace add robobooga/rstack
codex plugin add rstack@rstack
```

To install from a local checkout, run `codex plugin marketplace add .` from the rstack repo root as the first command. In a new Codex session, type `$` and select `go` from rstack. Try `where are we?` for a read-only status check.

The Plan route also uses `deep-dive` when it's installed, then `/rstack:shape` to deepen what comes out of it. It's in [robobooga/skills](https://github.com/robobooga/skills).

## `/rstack:go`: the one command to remember

Say what you want in plain words. `/rstack:go` reads your request plus the project's plan and git state, picks a route, tells you which in one line, and runs it.

```
/rstack:go                                 → Next      build the next plan item
/rstack:go orchestrate the next three      → Fleet     one agent per item, then land each on main (opt-in, asks first)
/rstack:go add CSV export to reports       → Feature   build it, record it in the plan (shaped first when vague or big)
/rstack:go login 500s on empty password    → Fix       reproduce, test, fix
/rstack:go clean up the billing follow-up  → Refactor  same behavior, cleaner code
/rstack:go review my changes               → Review    code, security and UI audits, read only
/rstack:go gate this branch                → Gate      code, security and UI audits, fix what the branch touched
/rstack:go our rules contradict each other  → Reconcile find conflicting instructions, fix the ones you approve
/rstack:go audit my prompts                → Prompt audit  find instructions the model has outgrown, fix the ones you approve
/rstack:go shape this: offline sync        → Shape     expert terms, deeper approach, an outside check, rewritten items
/rstack:go plan the onboarding rewrite     → Plan      break it into shaped plan items
/rstack:go land it                         → Land      rebase, re-verify, merge (own projects)
/rstack:go where are we                    → Up to speed  what's done, in progress, next (read only)
```

The first run in a project sets it up (Setup route) before doing what you asked. Every route that changes code ends the same way: verified, docs and learnings updated, plan ticked, committed on its own branch, then it stops. It never pushes.

## Under the hood

`/rstack:go` runs these skills for you. Each also works as a command on its own:

```
/rstack:init         once per project: docs layout + map of plan, docs, verify commands
/rstack:next         plan item → branch → build → verify → gate (when called for) → docs & learnings → tick plan → crossfire → commit,
                     logging each decision to a TSV decision log
/rstack:shape        request → expert terms, what an expert would do, an outside check → plan items with a runnable done condition;
                     Plan always runs it, Feature when the request is vague, big or new ground
/rstack:fleet        (opt-in, never suggested) several plan items at once: one builder agent per item in its own worktree, then review, crossfire
                     and land each on main, check the merged result, stop before pushing
/rstack:land         (own projects) rebase → re-verify → merge to main
/rstack:commit       type(component): subject commits, used by next and land
/rstack:quality-gate  runs the audits (code quality and security, plus UI when UI files change) and fixes what they find; on demand, or by next on a trigger
/rstack:security-audit  security audit (injection, auth, secrets, SSRF, dependencies); the quality gate runs it
/rstack:swe-audit    code-quality audit; the quality gate runs it
/rstack:ui-audit     web UI audit (accessibility, forms, states, layout); the quality gate runs it when UI files change
/rstack:ui-craft     design and build UI, and settle design decisions; next follows it for UI items
/rstack:reconcile    contradictions, stale claims and drifted copies across CLAUDE.md, rules, skills, memory and docs; edits only what you approve
/rstack:prompt-audit prompts, skills and tool descriptions that no longer fit the model reading them; edits only what you approve
/rstack:crossfire    a fresh critic nitpicks the diff, the builder defends with evidence or fixes; rstack:next runs it before commit
/rstack:up-to-speed  read-only catch-up from plan + git + decision log; `brief` for the top of each loop iteration
```

rstack:next and rstack:crossfire also apply a short set of rules, listed below. Rules never fire on their own: next reads them from one index, opens a rule's file when it applies, and cites each rule that changed a decision. To read one yourself, run `/rstack:rule-<name>`.

## Skills

| Skill | Description |
|-------|-------------|
| [commit](skills/commit/) | Commit in Conventional Commits format, type(component) and a one-line subject, split into logical commits. Used by every rstack skill that commits; also use for "commit this" or "write a commit message". |
| [crossfire](skills/crossfire/) | Adversarial pre-commit review — a fresh critic attacks the diff, the builder answers each objection with evidence or a fix, one rebuttal round. Run by /rstack:next before it commits; also use for "crossfire this" or "tear this apart". Pass diff [base] or a path. |
| [fleet](skills/fleet/) | Build several plan items at once — one builder agent per item in its own worktree, review and crossfire each, land them on main one by one, check the merged result. Opt-in, confirms the set before launching, stops before pushing. Pass a count or the items. |
| [go](skills/go/) | Single entry point for the rstack build loop. Describe the outcome in plain words and it picks the route (setup, next item, feature, fix, refactor, shape, plan, review, gate, reconcile, prompt audit, land, status), says which, and runs it. Use for /rstack:go, "rstack this", or planned project work that names no specific rstack skill. |
| [init](skills/init/) | Set a project up for rstack — scaffold PLAN, PRD and HOW-IT-WORKS in your own repo, or map someone else's docs, plan and verify commands into a local-only file. Writes the map every rstack skill reads. Pass own or foreign to override detection. |
| [land](skills/land/) | Merge a finished rstack branch into the default branch in your own projects — rebase, re-verify, fast-forward, delete the branch. Never pushes unless asked. Use for "land it", "merge it to main", or after /rstack:next finishes an item. |
| [next](skills/next/) | Build the next plan item to done on its own branch — verified, audited when a trigger calls for it, docs and learnings updated, plan ticked, crossfired, committed. Stops at the commit. Use for "next item", "build the next thing", "continue the plan". Pass item text or a number to pick one. |
| [prompt-audit](skills/prompt-audit/) | Audit prompts, instruction files and tool descriptions for text that no longer fits the model reading it — shouting, boosters, reasoning scaffolds, scripted steps, rituals, thin tool descriptions. Quotes each line, says what it costs on the model that reads it, and gives the exact edit, then applies only what you approve. Use for "audit my prompts", "are these instructions outdated", "trim this skill". Pass a path to narrow it. |
| [quality-gate](skills/quality-gate/) | The one place rstack runs its audits — swe-audit and security-audit together, plus ui-audit when UI files change — then fixes what's in touched code, queues the rest as plan Follow-ups, and re-runs verify. Run by /rstack:next on a trigger, and by /rstack:go to review, gate or harden. Pass report for read-only, and diff [base], a path, or full for the scope. |
| [reconcile](skills/reconcile/) | Find and fix instructions that contradict each other across instruction files, rules, skills, memory and docs, plus claims the code has outgrown and copies that drifted apart. Shows each conflict with both quotes, the side the evidence supports and the exact edit, then applies only what you approve. Use for "our rules conflict", "clean up our instructions", "which instruction is right". |
| [security-audit](skills/security-audit/) | Read-only audit for exploitable vulnerabilities — injection, auth and access control, secrets, crypto, XSS, SSRF, deserialization, file handling, vulnerable dependencies. Every finding traces untrusted input to a sink. Targeted, diff [base], path and full modes. Run by /rstack:quality-gate. |
| [shape](skills/shape/) | Shape a request before it becomes plan items — name the problem in the field's own words, make it deeper rather than bigger, pick an outside check that proves it worked, and rewrite it as items with a done condition. Run by the Plan and Feature routes of /rstack:go; also use for "shape this" or "what am I missing". |
| [swe-audit](skills/swe-audit/) | Read-only audit of code against basic engineering practice — duplication, error handling, tests, state, complexity, naming and literals, separation of concerns, dead code. Every finding cites file:line and a concrete fix. Targeted, diff [base], path and full modes. Run by /rstack:quality-gate. |
| [ui-audit](skills/ui-audit/) | Read-only audit of web UI for accessibility, keyboard and focus, forms, states, layout, motion and copy, ranked P0 to P3. Targeted, diff [base], path and full modes. Run by /rstack:quality-gate when UI files change. |
| [ui-craft](skills/ui-craft/) | Design and build UI, and settle design decisions, starting from the job the screen does for a real person — job, structure, system, surface, behavior, proof. Use when building, restyling or polishing UI, or for "how should this look or work". Followed by /rstack:next for UI items. |
| [up-to-speed](skills/up-to-speed/) | Read-only catch-up on an rstack project from the plan, git and the decision log — done, in progress, blocked or unverified, next, and the one command to run. Use for "catch me up", "where are we", "status". Pass since <ref, date or duration>, or brief for loops. |

## Rules

| Rule | When it applies, and the rule |
|------|-----------------|
| [rule-deterministic-first](skills/rule-deterministic-first/) | Apply before adding an LLM call, or any step that classifies, extracts, routes, or judges. Try a rule, lookup, or script first, and use the model only where that baseline measurably fails. |
| [rule-smallest-diff](skills/rule-smallest-diff/) | Apply when sizing any change, or when tempted to add an option, a layer, an interface, or a fix the task didn't ask for. Make the smallest change that meets the done condition, and delete before adding. |
| [rule-two-strikes](skills/rule-two-strikes/) | Apply when two fixes that rest on the same premise have failed the same check. Write the premise down and test it before writing a third fix. |

## License

MIT
