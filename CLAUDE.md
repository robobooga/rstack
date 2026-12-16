# rstack

A plan-driven build loop shipped as a Claude Code plugin. `.claude-plugin/plugin.json` is the manifest, and `.claude-plugin/marketplace.json` makes the repo its own marketplace. One directory per skill under `skills/`, each with a `SKILL.md`. Skills are named without a prefix (`next`, `land`, …) because the plugin namespaces them: users invoke `/rstack:next`, and skills refer to each other as `rstack:next`.

## How the skills fit together

- `go` is the router (`/rstack:go`). It picks a route and calls the other skills; it holds no build logic of its own.
- `rstack:next` owns the done-gate (verify → audit when called for → docs/learnings → plan → commit). `rstack:quality-gate` owns audit triage and the triggers that make next run it; next and the Review route call it, they don't run `swe-audit` or `security-audit` directly. Feature, Fix and Refactor routes pass it an item rather than editing the plan, so keep that logic in one place.
- `rstack:fleet` has each builder agent follow `rstack:next`, so build steps change in next only. Its step 6 copies `rstack:land`'s rebase, re-verify and fast-forward steps, adding worktrees and conflict rules for the plan: change both together. Fleet is opt-in: `disable-model-invocation: true`, `go` reads its file only when the user asks to orchestrate, and no skill may suggest it.
- `rstack:shape` writes items in the plan's item shape, with `Experiment:` and `Done when:`. `rstack:next` reads both (step 4 runs the experiment, step 5 runs the done check). Change them together. Shape never writes the plan itself: the Plan and Feature routes of `go` do.
- `rstack:next` owns the decision log format (columns, phases, results, correction rows). `rstack:up-to-speed` reads it. Change both together.
- A `rule-*` skill needs a line in `rstack:next`'s `## Rules` index, or nothing ever loads it.
- The `<!-- rstack:map -->` block written by `rstack:init` is the contract every skill reads. Changing its keys means updating every skill that reads them.
- `skills/swe-audit` is a copy of `swe-audit` in robobooga/skills. Port fixes between the two when either changes.
- `skills/security-audit` is adapted from `security-audit` in robobooga/skills. Port fixes between the two when either changes. rstack's copy differs on purpose: frontmatter and title; a `diff [base]` mode; named check IDs; a false-positive filter and precedents; report only; and the web search runs in full sweeps only. `rstack:quality-gate` runs it.
- `skills/ui-craft` is adapted from `task-first-ui` in robobooga/skills. Port changes between the two when either changes. rstack's copy differs on purpose: frontmatter and title; a Decide mode instead of Review, and no `review.md` (`ui-audit` reviews); accessibility beats the existing design system; a native-platform note; a generic-design check; the handoff to `ui-audit` in Proof; action toasts stay until dismissed (`behavior.md`, `structure.md`); and the checklist is labelled as selected criteria (`accessibility.md`). `ui-audit` reads `ui-craft/references/accessibility.md`.

## Rules

- Never mention other people's skill stacks (ones rstack was inspired by) in any file here.
- Quote or avoid `: ` inside a `description:` frontmatter value. Unquoted, it breaks the YAML and the skill doesn't load. Check with `claude --plugin-dir . plugin details rstack` after any frontmatter change.
- Commits follow `rstack:commit`: `type(component): subject`, component is the skill name (`go`, `next`, `land`, …), or `rstack` for cross-cutting changes.
- `/plugin update` only picks up a change when `version` in `plugin.json` goes up, so bump it in any commit that changes a skill users should get.

## Documentation

When a skill is added, renamed, or removed, update `README.md`: the Skills table, or the Rules table for a `rule-*` skill (each sorted alphabetically, description from the skill's frontmatter) and the "Under the hood" list (not for `rule-*` skills, which are never run as commands).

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
- conventions: conventional commits, type(component): subject, one line; component is the skill name (`go`, `next`, `land`, …), `rstack` for cross-cutting; branches feat/<slug>, fix/<slug>, chore/<slug>
- components: rstack, go, init, next, fleet, shape, land, commit, crossfire, quality-gate, security-audit, swe-audit, ui-audit, ui-craft, up-to-speed, readme, rules (any `rule-*` skill)
- verify:
  - claude plugin validate . (must end "Validation passed")
  - claude --plugin-dir . plugin details rstack (every directory in skills/ must appear under Skills)
<!-- /rstack:map -->
