# rstack

A small build loop for planned work, as a Claude Code plugin. "Done" means correct, clean, documented, and recorded, not just correct.

## Install

rstack is a Claude Code plugin:

```
/plugin marketplace add robobooga/rstack
/plugin install rstack@rstack
```

This installs all eleven skills plus the rules they apply, and `/plugin update rstack` keeps them current. Plugin skills are namespaced under `rstack:`, so the commands are `/rstack:go`, `/rstack:next`, `/rstack:land`, and so on. Asking in plain words ("build the next plan item") works too.

Upgrading from `npx skills add robobooga/rstack`? Remove those `rstack-*` skills first, or you'll have every skill twice under two names.

The Review and Plan routes also use `security-audit` and `deep-dive` when they're installed. Both are in [robobooga/skills](https://github.com/robobooga/skills).

## `/rstack:go`: the one command to remember

Say what you want in plain words. `/rstack:go` reads your request plus the project's plan and git state, picks a route, tells you which in one line, and runs it.

```
/rstack:go                                 → Next      build the next plan item
/rstack:go add CSV export to reports       → Feature   build it, record it in the plan
/rstack:go login 500s on empty password    → Fix       reproduce, test, fix
/rstack:go clean up the billing follow-up  → Refactor  same behavior, cleaner code
/rstack:go review my changes               → Review    code, security and UI audits, read only
/rstack:go plan the onboarding rewrite     → Plan      break it into plan items
/rstack:go land it                         → Land      rebase, re-verify, merge (own projects)
/rstack:go where are we                    → Up to speed  what's done, in progress, next (read only)
```

The first run in a project sets it up (Setup route) before doing what you asked. Every route that changes code ends the same way: verified, audited, docs and learnings updated, plan ticked, committed on its own branch, then it stops. It never pushes.

## Under the hood

`/rstack:go` runs these skills for you. Each also works as a command on its own:

```
/rstack:init         once per project: docs layout + map of plan, docs, verify commands
/rstack:next         plan item → branch → build → verify → audit/refactor → docs & learnings → tick plan → crossfire → commit,
                     logging each decision to a TSV decision log
/rstack:land         (own projects) rebase → re-verify → merge to main
/rstack:commit       type(component): subject commits, used by next and land
/rstack:security-audit  security audit (injection, auth, secrets, SSRF, dependencies); standalone, run it when you want one
/rstack:swe-audit    code-quality audit; rstack:next runs it on the branch diff
/rstack:ui-audit     web UI audit (accessibility, forms, states, layout); next and Review run it when UI files change
/rstack:ui-craft     design and build UI, and settle design decisions; next follows it for UI items
/rstack:crossfire    a fresh critic nitpicks the diff, the builder defends with evidence or fixes; rstack:next runs it before commit
/rstack:up-to-speed  read-only catch-up from plan + git + decision log; `brief` for the top of each loop iteration
```

rstack:next and rstack:crossfire also apply a short set of rules, listed below. Rules never fire on their own: next reads them from one index, opens a rule's file when it applies, and cites each rule that changed a decision. To read one yourself, run `/rstack:rule-<name>`.

## Skills

| Skill | Description |
|-------|-------------|
| [commit](skills/commit/) | Write commits in Conventional Commits format with the touched component as the scope, `type(component): subject`, split into logical commits, one line each. Used by every rstack commit. |
| [crossfire](skills/crossfire/) | Adversarial pre-commit review — a fresh senior-dev critic nitpicks the diff, the builder defends each objection with evidence or accepts it, and real bugs get reproduced and fixed. Run by `rstack:next` before it commits. |
| [go](skills/go/) | Single entry point for the rstack loop — describe the outcome in plain words and it picks the route (set up, next item, feature, fix, refactor, review, plan, land) and runs the rstack skills for it. |
| [init](skills/init/) | Set a project up for the rstack loop — scaffold the standard docs (PLAN, PRD, HOW-IT-WORKS) in your own repos, or map an existing repo's docs, plan, and verify commands into a local-only file. |
| [land](skills/land/) | Merge a finished rstack branch into the default branch in your own projects — rebase, re-verify, fast-forward merge, clean up. Never pushes unless asked. |
| [next](skills/next/) | Build the next plan item to done on its own branch — verified, audited and refactored, docs and CLAUDE.md updated, plan ticked, cross-examined by a critic, committed. Stops at the commit. |
| [security-audit](skills/security-audit/) | Read-only audit for exploitable vulnerabilities — injection, auth and access control, secrets, crypto, XSS, SSRF, XXE, deserialization, file handling, vulnerable dependencies. Every finding traces untrusted input to a sink. Targeted, branch-diff, and full-sweep modes. Standalone: not run by `rstack:next`. |
| [swe-audit](skills/swe-audit/) | Audit code for SWE best practices — DRY, SOLID, KISS/YAGNI, naming, complexity, error handling, separation of concerns, testing, code smells. Targeted, branch-diff, and full-sweep modes. |
| [ui-audit](skills/ui-audit/) | Read-only audit of web UI for accessibility, keyboard and focus, forms, states, layout, motion, performance and interface copy, ranked P0 to P3. Targeted, branch-diff, and full-sweep modes. |
| [ui-craft](skills/ui-craft/) | Design and build UI, and settle design decisions, starting from the job the screen does for a real person: job, structure, system, surface, behavior, proof. |
| [up-to-speed](skills/up-to-speed/) | Bring the user or a fresh agent up to speed on an rstack project — what's built and landed, in progress, blocked or unverified, what's next, and the one command to run next. Read only, with a `brief` form for loops. |

## Rules

| Rule | When it applies, and the rule |
|------|-----------------|
| [rule-deterministic-first](skills/rule-deterministic-first/) | Apply before adding an LLM call, or any step that classifies, extracts, routes, or judges. Try a rule, lookup, or script first, and use the model only where that baseline measurably fails. |
| [rule-smallest-diff](skills/rule-smallest-diff/) | Apply when sizing any change, or when tempted to add an option, a layer, an interface, or a fix the task didn't ask for. Make the smallest change that meets the done condition, and delete before adding. |
| [rule-two-strikes](skills/rule-two-strikes/) | Apply when two fixes that rest on the same premise have failed the same check. Write the premise down and test it before writing a third fix. |

## License

MIT
