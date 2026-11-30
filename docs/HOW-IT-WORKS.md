# How it works

## Overview
## Architecture

- **Rules** (`skills/rule-<name>/`): one engineering rule per skill, each with `disable-model-invocation: true` so it never fires on its own. `rstack:next` holds the only index (its `## Rules` section, one line per rule saying when it applies and what it is) and reads a rule's file before applying it. `rstack:crossfire` passes the same index to its critic. A rule that changes a decision is cited in the log's `why` column and on next's Rules line. Adding a rule means a new directory and a line in that index.
- **Rule template**, under 40 lines: frontmatter `name`, a quoted `description` (when it applies, then the rule), and `disable-model-invocation: true`; then `## The rule` (1–2 sentences), `## When it applies`, `## Bad` and `## Good` (one pair, real TypeScript or Python), and `## Gate` (the observable check that shows it was followed).

## Key flows
## Data

- **Decision log** (map key `decisions`): a TSV, one row per checkpoint, `ts, branch, phase, decision, why, evidence, result`. Written by `rstack:next`, read by `rstack:up-to-speed`. Append-only; corrections are new rows starting `corrects row <n>:` (line number, since `ts` has one-second resolution and isn't unique). A `cmd:` must be a verify command, except in `strike` and `premise` rows, which cite the command they actually ran.
## Decisions
<!-- Why things are the way they are. Newest first. -->

- **2026-11-30 · Audits run through an on-demand quality gate, not every item.** `rstack:next` no longer runs `swe-audit` on every item. `rstack:quality-gate` runs `swe-audit` and `security-audit` together and owns the triage table. It runs when asked (the Gate route of `rstack:go`), or from next step 6 when a trigger was seen during the build: a security-sensitive change, a basic SWE rule break in touched code, or an item that asks for it. The gate is a skill, not logic inside `go`, because both `go` and `next` call it and `go` holds no build logic. Review calls it in `report` mode, so read-only and fixing audits are the same audits.

- **2026-11-30 · security-audit is report only.** `rstack:security-audit` never edits; the quality gate decides what to fix. It mirrors `swe-audit`'s modes, only reports, cites stable check IDs with a CWE, and filters known false positives (DoS, missing hardening, test files, operator-controlled input) before reporting.

- **2026-11-28 · ui-craft is adapted from the standalone task-first UI skill.** Both copies are kept so it still works without the plugin. Reviews stay in `rstack:ui-audit` (one severity scale, P0–P3), and both skills read one checklist of selected WCAG 2.2 AA criteria, `skills/ui-craft/references/accessibility.md`.

- **2026-11-28 · UI work is two skills, and the audit is web only.** `rstack:ui-craft` holds design judgment and `rstack:ui-audit` holds checkable defects, so taste never fails an audit. The audit mirrors `swe-audit`'s modes, only reports, and leaves triage to `rstack:next`. Its checks cite stable IDs and a P0–P3 severity, and anything that needs a rendered page is listed as not checked when there isn't one. 24px targets (the WCAG AA minimum) and 44px (comfort on touch) are separate checks. The audit doesn't cover native UI; `ui-craft` does. A grep for the mechanically decidable defects runs before the model reads, scored against it in `tests/ui-audit/BASELINE.md`.

- **2026-11-28 · Rules load from one index, not from their descriptions, and there are no hooks yet.** Matching descriptions is too unreliable to trigger a dozen rules at the right moment, so rules can't be invoked on their own and `rstack:next` reads one short index every item and opens a rule's file when it applies. Requiring a citation for every rule that changed a decision makes rule use visible in the log. Plugin hooks fire in every repo the plugin is installed in, so none ship until a rule has been broken twice and the planned `rstack:correct` skill turns it into a check. The first three rules target the failure modes seen most: repeating a fix on a wrong premise, building more than the item asked, and reaching for an LLM where a rule would do.

- **2026-11-28 · Crossfire's critic is a fresh subagent, with one rebuttal round.** A critic that shares the builder's conversation inherits its blind spots, so it gets only the diff, the item, and the verify commands. Defenses must cite evidence (a test, a command run, a `file:line`), and a claimed bug is run before it's defended, so the stronger evidence settles an objection, not the more confident agent. One round of rebuttal settles most disputes. Anything still disputed goes to the user as an `open` log row rather than a longer debate. It runs after docs and plan updates so the critic sees the whole commit.

- **2026-11-28 · rstack ships as a plugin, not as npx skills.** Plugin skills are namespaced, so `rstack-next` would have been `/rstack:rstack-next`. Dropping the prefix gives `/rstack:next`, but bare names like `next` and `commit` would collide as standalone `npx skills` installs, so the plugin is the only install path. Skills live in `skills/<name>/`, the plugin's default layout, so the manifest needs no skill list. The repo lists itself in `.claude-plugin/marketplace.json` (`source: "./"`), so it's its own marketplace. The router is `go`, so it's `/rstack:go` rather than `/rstack:rstack`.
- **2026-11-28 · Decision log is opt-in to commit.** `rstack:init` asks per repo (committed `docs/decisions.tsv` or local `.rstack/decisions.tsv`), because a committed trail is public in open-source repos. Foreign repos are always local. Evidence is a pointer with a mechanical check (SHA, path, verify command), so `rstack:next` can confirm each row before committing.
