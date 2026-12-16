---
name: swe-audit
description: "Read-only audit of code against basic engineering practice — duplication, error handling, tests, state, complexity, naming and literals, separation of concerns, dead code. Every finding cites file:line and a concrete fix. Targeted, diff [base], path and full modes. Run by /rstack:quality-gate."
---

# rstack swe-audit

Find code that will cost the next person time or hide the next bug. Report **actionable** findings, not style preferences or theoretical purity: every finding cites `file:line`, names the check, and gives a concrete fix. If you can't say what goes wrong because of it, it isn't a finding.

Report only: don't edit, stage or commit. `rstack:quality-gate` decides what to fix.

Skip and never read sensitive files, `node_modules`, `.git`, build output, vendored or generated files, and anything `.gitignored`.

## Modes

| Invocation | Mode | Scope |
|---|---|---|
| `/rstack:swe-audit` | **Targeted** | Files in `git diff HEAD --name-only` and `git ls-files --others --exclude-standard` |
| `/rstack:swe-audit diff [base]` | **Diff** | Files in `git diff <base>...HEAD`, `git diff HEAD`, and `git ls-files --others --exclude-standard`. `base` defaults to the repo's default branch (`origin/HEAD`, else `main`/`master`). Read each file in full, but report only findings on changed lines or caused by them, including new code that duplicates code elsewhere |
| `/rstack:swe-audit <path>` | **Targeted** | That file or directory |
| `/rstack:swe-audit full` | **Full sweep** | The codebase, entry points and core domain first. Report the 15 highest-impact findings and count the rest |

## 1. Read the conventions

Before judging any line, find how this codebase already does things: its error-handling pattern, its test layout and helpers, its logging, where constants and config live, its layering. Code that follows a stated convention isn't a finding, even if you'd do it differently. Code that bypasses an existing helper is.

## 2. Checks

Cite the ID, so the same problem is named the same way every time.

| ID | Finding when | Usual severity |
|---|---|---|
| `error-swallowed` | An error is caught and dropped, an `async` result isn't awaited or handled, or a catch is broad enough to hide unrelated failures | High |
| `error-boundary` | Input that can plausibly be absent or malformed (null, empty, a failed call) reaches logic with no check | High |
| `test-missing` | New behavior or a new branch has no test, where the project has tests | High |
| `test-weak` | A test would still pass on broken code: a loose assertion, an expected value computed by the code under test, or an assertion on internals rather than what callers see | Medium |
| `state-mutation` | A function mutates its arguments, or state is changed from far from where it's owned (globals, shared singletons) | High |
| `dup` | Logic or config copied rather than reused, including new code that repeats an existing helper | Medium |
| `complexity` | Code you have to read twice to follow: nesting 3+ deep, many interacting branches, one function mixing setup, logic and teardown | Medium |
| `responsibility` | One unit does two unrelated jobs, or business logic sits in a handler, UI component or CLI entry point | Medium |
| `literal` | An unexplained number or string other than 0, 1, `""` or a boolean, where a name would say what it means (`3600`, `8080`, `"admin"`) | Low |
| `naming` | A name that hides meaning (`data`, `tmp`, `flag`, `mgr`) or says something the code doesn't do | Low |
| `dead` | Unreachable code, unused imports or exports, commented-out blocks, an option nothing sets | Low |
| `speculative` | An abstraction, parameter or layer with no current use: an interface with one implementation, a helper with one caller | Low |
| `coupling` | Reaching through objects (`a.b.c.d()`), passing a whole object for one field, a boolean parameter that switches behavior | Low |
| `silent` | A critical operation (auth, payment, data loss, a state drop) with no log, or a log with no context to act on | Medium |
| `comment` | A comment that says what the code does instead of why, or no longer matches the code | Low |

Raise or lower a severity by its effect here, and say why. A 45-line function that reads top to bottom isn't `complexity`.

## Evidence rules

- Every finding points to a `file:line` you read.
- Report a repeated problem once, with its locations, and one fix for all of them.
- What you couldn't judge goes under Not checked: generated code, a caller outside scope, a convention you couldn't find.
- No findings is a valid result. Never pad.

## Report

```
SWE audit: <mode>, <n> files

[HIGH] `api/orders.py:42` — `error-swallowed` `except Exception: pass` hides a failed write; the order looks saved.
     → Fix: catch `DatabaseError`, log it with the order ID, and re-raise.

Summary:     High <n> · Medium <n> · Low <n>
Not checked: <what you couldn't judge, and why>
```

Order by severity. In a full sweep, add `<n> more not listed` when the list was cut.
