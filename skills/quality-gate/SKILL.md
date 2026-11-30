---
name: quality-gate
description: "On-demand quality gate — runs rstack:swe-audit and rstack:security-audit on one scope, then fixes what's in touched code, queues the rest as plan Follow-ups, and re-runs verify. Not part of every build. /rstack:next calls it only when it noticed a security-sensitive change or a basic SWE rule break; /rstack:go runs it when asked to gate, harden or audit-and-fix. Pass report for read-only, and diff [base], a path, or full for the scope."
---

# rstack quality-gate

Two audits, one triage. This gate is the only place rstack runs `rstack:swe-audit` and `rstack:security-audit` together and acts on their findings. It runs when someone asks for it, or when `rstack:next` sees a reason (see Triggers). It never runs on every item.

## Arguments

| Argument | Meaning |
|---|---|
| (none) | Fix mode. Scope is the branch diff against the default branch, or uncommitted changes on the default branch |
| `report` | Read only: run both audits and report, change nothing. Combine with a scope |
| `diff [base]` | Scope is the branch diff against `base` (default: the map's main branch) |
| `<path>` | Scope is that file or directory |
| `full` | Scope is the whole codebase. Fix mode applies only Critical and High security fixes and queues the rest |

## Triggers

`rstack:next` runs the gate only when one of these was true of the item. Note the trigger at the moment you see it, not by scanning afterwards:

- **Security:** the change reads untrusted input (requests, uploads, messages, third-party responses), or touches auth, sessions, permissions, secrets, crypto, queries, shell or subprocess calls, deserialization, file paths built from input, outbound requests built from input, CI workflows, or dependency manifests.
- **SWE:** while building you saw, in code this branch touched, a basic rule break: logic copied rather than reused, an error swallowed or ignored, a function you had to read twice to follow, an unexplained literal, state mutated from far away, or new behavior with no test.
- **Asked:** the item or the user asks for an audit, review or hardening.

None true → no gate. The caller reports `Gate: skipped (<reason>)`.

## 1. Set up

- Read the `<!-- rstack:map -->` block (`CLAUDE.md` or `CLAUDE.local.md`) for main branch, plan, verify commands and the decision log. Without a map, `report` still works. Fix mode stops and says to run `/rstack:init`.
- **Fix mode, run on its own:** a dirty tree → stop and ask. On the default branch → create `chore/quality-gate-<yyyy-mm-dd>` first. When `rstack:next` called it, stay on its branch with its work.

## 2. Audit

Run `rstack:swe-audit` and `rstack:security-audit` on the same scope (`diff <base>`, the path, or `full`; on the default branch with no scope, no argument). Run both, every time. That's the point of the gate. If one isn't installed, say so in the report and don't stand in for it.

Merge the findings. Where both audits flag the same line, keep one finding with the security severity. `report` → go to Report.

## 3. Triage

| Finding | Action |
|---|---|
| In code the scope touched, local fix | **Apply it now** |
| In code the scope didn't touch | Add to the plan's **Follow-ups**, don't fix |
| Structural (redesigning a module, moving a boundary), even in touched code | Add to **Follow-ups** with a one-line why, don't rewrite quietly |
| Critical or High security, anywhere | Fix it if it's local to touched code. Otherwise queue it, and list it under decisions for the user |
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
Verify:    <command> ✓ … (or: not run, report mode)
Not checked: <from security-audit>
Decide:    <Critical or High left unfixed, or none>
```

In `report` mode, list the findings, most severe first, then offer in one line to run the gate in fix mode.
