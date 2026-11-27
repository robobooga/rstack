# rstack

A small build loop for planned work, as Claude Code skills. "Done" means correct, clean, documented, and recorded, not just correct.

## Install

Pick one way. Installing both gives you every skill twice.

### As a Claude Code plugin

```
/plugin marketplace add robobooga/rstack
/plugin install rstack@rstack
```

This installs all seven skills, and `/plugin update rstack` keeps them current. Plugin skills are namespaced, so the commands are `/rstack:rstack`, `/rstack:rstack-next`, and so on. Asking in plain words ("build the next plan item") works the same either way.

### As standalone skills

```bash
npx skills add robobooga/rstack
```

Pick the skills to install from the list, or add `--skill '*'` to install all of them without the prompt. The whole stack includes `rstack-swe-audit`, which `/rstack-next` uses for its audit step, so keep it selected. The commands are then `/rstack`, `/rstack-next`, and so on, as written below.

The Review and Plan routes also use `security-audit` and `deep-dive` when they're installed. Both are in [robobooga/skills](https://github.com/robobooga/skills).

## `/rstack`: the one command to remember

Say what you want in plain words. `/rstack` reads your request plus the project's plan and git state, picks a route, tells you which in one line, and runs it.

```
/rstack                                  → Next      build the next plan item
/rstack add CSV export to reports        → Feature   build it, record it in the plan
/rstack login 500s on empty password     → Fix       reproduce, test, fix
/rstack clean up the billing follow-up   → Refactor  same behavior, cleaner code
/rstack review my changes                → Review    rstack-swe-audit + security-audit, read only
/rstack plan the onboarding rewrite      → Plan      break it into plan items
/rstack land it                          → Land      rebase, re-verify, merge (own projects)
/rstack where are we                     → Up to speed  what's done, in progress, next (read only)
```

The first run in a project sets it up (Setup route) before doing what you asked. Every route that changes code ends the same way: verified, audited, docs and learnings updated, plan ticked, committed on its own branch, then it stops. It never pushes.

## Under the hood

`/rstack` runs these skills for you. Each also works as a command on its own:

```
/rstack-init         once per project: docs layout + map of plan, docs, verify commands
/rstack-next         plan item → branch → build → verify → audit/refactor → docs & learnings → tick plan → commit,
                     logging each decision to a TSV decision log
/rstack-land         (own projects) rebase → re-verify → merge to main
/rstack-commit       type(component): subject commits, used by next and land
/rstack-swe-audit    code-quality audit; rstack-next runs it on the branch diff
/rstack-up-to-speed  read-only catch-up from plan + git + decision log; `brief` for the top of each loop iteration
```

## Skills

| Skill | Description |
|-------|-------------|
| [rstack](rstack/) | Single entry point for the rstack loop — describe the outcome in plain words and it picks the route (set up, next item, feature, fix, refactor, review, plan, land) and runs the rstack skills for it. |
| [rstack-commit](rstack-commit/) | Write commits in Conventional Commits format with the touched component as the scope, `type(component): subject`, split into logical commits, one line each. Used by every rstack commit. |
| [rstack-init](rstack-init/) | Set a project up for the rstack loop — scaffold the standard docs (PLAN, PRD, HOW-IT-WORKS) in your own repos, or map an existing repo's docs, plan, and verify commands into a local-only file. |
| [rstack-land](rstack-land/) | Merge a finished rstack branch into the default branch in your own projects — rebase, re-verify, fast-forward merge, clean up. Never pushes unless asked. |
| [rstack-next](rstack-next/) | Build the next plan item to done on its own branch — verified, audited and refactored, docs and CLAUDE.md updated, plan ticked, committed. Stops at the commit. |
| [rstack-swe-audit](rstack-swe-audit/) | Audit code for SWE best practices — DRY, SOLID, KISS/YAGNI, naming, complexity, error handling, separation of concerns, testing, code smells. Targeted, branch-diff, and full-sweep modes. |
| [rstack-up-to-speed](rstack-up-to-speed/) | Bring the user or a fresh agent up to speed on an rstack project — what's built and landed, in progress, blocked or unverified, what's next, and the one command to run next. Read only, with a `brief` form for loops. |

## License

MIT
