# rstack

A plan-driven build loop shipped as Claude Code skills. One skill directory per skill at the repo root, each with a `SKILL.md`. No root `SKILL.md`: the skills CLI would then stop searching subfolders.

## How the skills fit together

- `rstack` is the router. It picks a route and calls the other skills; it holds no build logic of its own.
- `rstack-next` owns the done-gate (verify → audit → docs/learnings → plan → commit). Feature, Fix and Refactor routes pass it an item rather than editing the plan, so keep that logic in one place.
- `rstack-next` owns the decision log format (columns, phases, results, correction rows). `rstack-up-to-speed` reads it. Change both together.
- The `<!-- rstack:map -->` block written by `rstack-init` is the contract every skill reads. Changing its keys means updating every skill that reads them.
- `rstack-swe-audit` is a copy of `swe-audit` in robobooga/skills, renamed to match the stack. Port fixes between the two when either changes.

## Rules

- Never mention other people's skill stacks (ones rstack was inspired by) in any file here.
- Quote or avoid `: ` inside a `description:` frontmatter value. Unquoted, it breaks the YAML and `npx skills` silently skips the skill. Check with `npx skills add . --list` after any frontmatter change.
- Commits follow `rstack-commit`: `type(component): subject`, component is the skill name without the `rstack-` prefix (`next`, `land`, …), or `rstack` for the router and cross-cutting changes.
- The repo is also a Claude Code plugin (`.claude-plugin/`). `/plugin update` only picks up a change when `version` in `plugin.json` goes up, so bump it in any commit that changes a skill users should get. Installed as a plugin, skills are invoked as `/rstack:<skill>`.

## Documentation

When a skill is added, renamed, or removed, update `README.md`: the Skills table (sorted alphabetically, description from the skill's frontmatter) and the "Under the hood" list.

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
- conventions: conventional commits, type(component): subject, one line; component is the skill name without `rstack-` (`next`, `land`, …), `rstack` for the router and cross-cutting; branches feat/<slug>, fix/<slug>, chore/<slug>
- components: rstack, init, next, land, commit, swe-audit, up-to-speed, readme
- verify:
  - npx skills add . --list (exit 0 isn't enough: every skill directory must appear in the list)
  - claude --plugin-dir . plugin details rstack (every skill directory must appear under Skills)
<!-- /rstack:map -->
