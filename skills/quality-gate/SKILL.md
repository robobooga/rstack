---
name: quality-gate
description: "The one place rstack runs its audits — swe-audit and security-audit together, plus ui-audit when UI files change — then fixes what's in touched code, queues the rest as plan Follow-ups, and re-runs verify. Run by /rstack:next on a trigger, and by /rstack:go to review, gate or harden. Pass report for read-only, and diff [base], a path, or full for the scope."
---

# rstack quality-gate

Three audits, one triage. This gate is the only place rstack runs `rstack:swe-audit`, `rstack:security-audit` and `rstack:ui-audit` and acts on their findings. It runs when someone asks for it, or when `rstack:next` sees a reason (see Triggers). It never runs on every item.

## Arguments

| Argument | Meaning |
|---|---|
| (none) | Fix mode. Scope is the branch diff against the default branch, or uncommitted changes on the default branch |
| `report` | Read only: run both audits and report, change nothing. Combine with a scope |
| `diff [base]` | Scope is the branch diff against `base` (default: the map's main branch) |
| `<path>` | Scope is that file or directory |
| `full` | Scope is the whole codebase. Fix mode applies only Critical and High security fixes and queues the rest |
| `triggers <list>` | Which triggers below hit, as `rstack:next` saw them (`security`, `swe`, `ui`, `asked`). Default: all of them |

## Triggers

`rstack:next` runs the gate only when one of these was true of the item. Note the trigger at the moment you see it, not by scanning afterwards:

- **Security:** the change reads untrusted input (requests, uploads, messages, third-party responses), or touches auth, sessions, permissions, secrets, crypto, queries, shell or subprocess calls, deserialization, file paths built from input, outbound requests built from input, CI workflows, or dependency manifests.
- **SWE:** while building you saw, in code this branch touched, a basic rule break: logic copied rather than reused, an error swallowed or ignored, a function you had to read twice to follow, an unexplained literal, state mutated from far away, or new behavior with no test.
- **UI:** the diff changes UI files (listed under Modes in `../ui-audit/SKILL.md`).
- **Asked:** the item or the user asks for an audit, review or hardening.

Security, SWE or Asked → the code audits run. UI, or Asked with UI files in scope → the UI audit runs. None true → no gate. The caller reports `Gate: skipped (<reason>)`.

## 1. Set up

- Read the `<!-- rstack:map -->` block (`CLAUDE.md` or `CLAUDE.local.md`) for main branch, plan, verify commands and the decision log. Without a map, `report` still works. Fix mode stops and says to run `/rstack:init`.
- **Fix mode, run on its own:** a dirty tree → stop and ask. On the default branch → create `chore/quality-gate-<yyyy-mm-dd>` first. When `rstack:next` called it, stay on its branch with its work.

## 2. Audit

Run the audits the triggers call for, all on the same scope (`diff <base>`, the path, or `full`; on the default branch with no scope, no argument). Without `triggers`, every trigger counts as hit.

- **Code audits:** `rstack:swe-audit` and `rstack:security-audit`, both every time. That's the point of the gate.
- **UI audit:** `rstack:ui-audit`, when the scope has UI files.

Merge the findings. Where two audits flag the same line, keep one finding at the higher severity, with security severity ranking first. `report` → go to Report.

## 3. Triage

| Finding | Action |
|---|---|
| In code the scope touched, local fix | **Apply it now** |
| In code the scope didn't touch | Add to the plan's **Follow-ups**, don't fix |
| Structural (redesigning a module, moving a boundary), even in touched code | Add to **Follow-ups** with a one-line why, don't rewrite quietly |
| Critical or High security, or a UI P0, anywhere | Fix it if it's local to touched code. Otherwise queue it, and list it under decisions for the user |
| Suspected security finding | Don't fix on a guess. Queue it with what would confirm it |

Duplication between new and existing code counts as touched: reuse or extract the existing code rather than leaving a second copy. Size every fix by `rule-smallest-diff` (`../rule-smallest-diff/SKILL.md`).

In foreign mode with a tracker as the plan, don't modify the tracker. Put the follow-ups in the report.

## 4. Re-verify

After any fix, run **every** verify command from the map. All must pass. A fix that fails its check is a strike under `rstack:next`'s Two strikes rule, whoever called the gate.

## 5. Record

- **Called by `rstack:next`:** stop here. Next logs, documents and commits.
- **Run on its own:** **Log** `audit` to the map's decision log in `rstack:next`'s format (decision: `<n> fixed · <n> queued`, evidence the plan's Follow-ups `path:line` or the scope's `path`), plus a `verify` row for step 4. Commit the fixes and the plan update with `rstack:commit`, then stop. Never push or merge.

## Report

```
Gate: <mode>, scope <scope>
SWE:       <n> findings · <n> fixed · <n> queued
Security:  Critical <n> · High <n> · Medium <n> · Low <n> · <n> fixed · <n> queued
UI:        P0 <n> · P1 <n> · P2 <n> · P3 <n> · <n> fixed · <n> queued   (leave out if it didn't run)
Verify:    <command> ✓ … (or: not run, report mode)
Not checked: <from each audit that ran>
Decide:    <Critical, High or P0 left unfixed, or none>
```

In `report` mode, list the findings, most severe first, then offer in one line to run the gate in fix mode.
