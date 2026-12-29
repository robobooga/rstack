# rstack

A plan-driven build loop shipped as a Claude Code plugin. `.claude-plugin/plugin.json` is the manifest, and `.claude-plugin/marketplace.json` makes the repo its own marketplace. One directory per skill under `skills/`, each with a `SKILL.md`. Skills are named without a prefix (`next`, `land`, …) because the plugin namespaces them: users invoke `/rstack:next`, and skills refer to each other as `rstack:next`.

## How the skills fit together

- `go` is the router (`/rstack:go`). It picks a route and calls the other skills; it holds no build logic of its own.
- `rstack:next` owns the done-gate (verify → audit when called for → docs/learnings → plan → crossfire → commit). `rstack:quality-gate` owns audit triage and the triggers that make next run it; next, fleet, crossfire, ui-craft and `go`'s Review and Gate routes call it; no other skill runs a code or UI audit directly. Feature, Fix and Refactor routes pass it an item rather than editing the plan, so keep that logic in one place.
- `rstack:fleet` has each builder agent follow `rstack:next`, so build steps change in next only. Its step 6 lands each branch with `rstack:land` steps 2–4, so landing rules (conflicts, re-verify, merge) live in land only. Fleet is opt-in: `disable-model-invocation: true`, `go` reads its file only when the user asks to orchestrate, and no skill may suggest it. In this repo, "orchestrate" means `rstack:fleet`, never a personal orchestrate skill.
- `rstack:shape` writes items in the plan's item shape, with `Experiment:` and `Done when:`. `rstack:next` reads both (step 4 runs the experiment, step 5 runs the done check). Change them together. Shape never writes the plan itself: `go`'s Plan route does, and `rstack:next` records a Feature's item.
- `rstack:next` owns the decision log format (columns, phases, results, correction rows). `rstack:up-to-speed` reads it. Change both together.
- A `rule-*` skill needs a line in `rstack:next`'s `## Rules` index, or nothing ever loads it.
- The `<!-- rstack:map -->` block written by `rstack:init` is the contract every skill reads. Changing its keys means updating every skill that reads them.
- `swe-audit`, `security-audit` and `ui-audit` share one shape: the same four modes (targeted, `diff [base]`, path, `full`, each including untracked files), check IDs, report only, and a report ending in `Summary` and `Not checked`. `rstack:quality-gate` is their only caller in the loop and triages all three with one table. Change them together.
- `rstack:reconcile` owns conflicts between instruction files, and its source table says what Claude Code loads and when. After changing its checks, re-score it with `tests/reconcile/`.
- `rstack:prompt-audit` judges instructions against the model that reads them. Contradictions and stale claims stay in `rstack:reconcile`. Despite its name it isn't one of the quality gate's audits: `go` calls it, and it applies approved edits itself.
- `ui-audit` reads `ui-craft/references/accessibility.md`: design guidance and the defect checklist share one WCAG summary.

## Rules

- Never mention other people's skill stacks (ones rstack was inspired by) in any file here.
- Quote or avoid `: ` inside a `description:` frontmatter value. Unquoted, it breaks the YAML and the skill doesn't load. Check with `claude --plugin-dir . plugin details rstack` after any frontmatter change.
- Commits follow `rstack:commit`: `type(component): subject`, component comes from the map's `components:` list, `rstack` for cross-cutting changes.
- `/plugin update` only picks up a change when `version` in `plugin.json` goes up, so bump it in any commit that changes a skill users should get.

## Documentation

When a skill is added, renamed, or removed, update `README.md`: the Skills table, or the Rules table for a `rule-*` skill (each sorted alphabetically, description from the skill's frontmatter) and the "Under the hood" list (not for `rule-*` skills).

## Local settings

`.claude/settings.local.json` is gitignored — use it for machine-specific permissions, hooks, or overrides.

<!-- rstack:map -->
## rstack
- mode: own
- main: main
- plan: docs/PLAN.md
- prd: docs/PRD.md
- how-it-works: docs/HOW-IT-WORKS.md
- other docs: README.md
- learnings: CLAUDE.md
- decisions: .rstack/decisions.tsv (local)
- conventions: conventional commits, type(component): subject, one line; branches feat/<slug>, fix/<slug>, chore/<slug>
- components: rstack, go, init, next, fleet, shape, land, commit, crossfire, quality-gate, reconcile, prompt-audit, security-audit, swe-audit, ui-audit, ui-craft, up-to-speed, readme, plan, rules (any `rule-*` skill)
- verify:
  - claude plugin validate . (must end "Validation passed")
  - claude --plugin-dir . plugin details rstack (every directory in skills/ must appear under Skills)
<!-- /rstack:map -->
