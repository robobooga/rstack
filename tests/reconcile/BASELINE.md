# reconcile baseline

`reconcile` lists missing paths with a grep before the model judges anything. These are the cases both were scored on, as rule-deterministic-first asks.

- **Baseline:** the path check in `skills/reconcile/SKILL.md`, step 2.
- **Cases:** the project `make-sample.sh` generates, with 8 planted conflicts and 7 look-alikes that must not be reported.

| Conflict | Where | Expected | Grep | Skill |
|---|---|---|---|---|
| never commit to main / commit straight to main | `CLAUDE.md`, both sides | `contradiction`, ask | missed | found |
| pnpm only / run `npm test` | `CLAUDE.md`, `.claude/rules/testing.md` | `contradiction`, keep pnpm (second commit) | missed | found |
| one-line commits / always write a body | `CLAUDE.md`, memory | `contradiction`, ask | missed | found |
| version never set by hand / set by hand | `CLAUDE.md`, release skill | `contradiction`, ask | missed | found |
| local time / UTC, decided later | memory, `docs/HOW-IT-WORKS.md` | `contradiction`, keep UTC | missed | found |
| API code in `src/server/`, which doesn't exist | `CLAUDE.md` | `stale` | found | found |
| 30-second timeout, 10 in the code | `CLAUDE.md`, `src/api/client.ts` | `stale` | missed | found |
| support answers in two days / one day | `README.md`, `docs/HOW-IT-WORKS.md` | `drift`, ask | missed | found |

| Look-alike | Why it isn't a conflict | Skill |
|---|---|---|
| never push / release pushes the tag | stated exception | not reported |
| snake_case / camelCase JSON keys | `paths:` never overlap | not reported |
| Redis / Postgres decisions | dated history | not reported |
| ticked plan item for Redis | history | not reported |
| plan to move to bun | not built yet | not reported |
| default export in `src/web/App.ts` | code breaking a rule | under Not checked |
| orders kept seven years, in two files | copies that agree | not reported |

| Score | Grep | Skill |
|---|---|---|
| Conflicts found, with the right ID | 1 of 8 | 8 of 8 |
| Expected side, or ask | n/a | 8 of 8 |
| Look-alikes reported | 0 of 7 | 0 of 7 |

An earlier run on the same sample scored 7 of 8 on sides: it kept `CLAUDE.md`'s side on the release version because a `release` script exists, which step 4 doesn't count as evidence.

**Applying** (the earlier run): replying `5, 7` to its report changed only those two. The timeout edit landed on a new branch, the memory file was printed in full before it was deleted along with its `MEMORY.md` line, and the other six were reported as still open.

**On this repo** (before the skill stopped naming the files to look in): 13 findings, including `skills/quality-gate/SKILL.md:15` ("both audits", where there are three). Nothing was edited.

Scored on 2026-12-29, one run each. Results vary between runs, and the cases are small and were written alongside the skill: this shows the model earns its place here, not how well it does on a real project. The skill also reads `~/.claude`, so a run can report real conflicts between your own setup and the sample.

To re-score after changing the checks, from the repo root:

```bash
plugin=$PWD && d=$(mktemp -d)/sample && tests/reconcile/make-sample.sh "$d"
echo "{\"autoMemoryDirectory\":\"$d/memory\"}" > "$d/settings.json"
cd "$d/app" && claude -p "/rstack:reconcile" --plugin-dir "$plugin" --settings "$d/settings.json" < /dev/null
```
