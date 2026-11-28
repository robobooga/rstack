# ui-audit baseline

`ui-audit` searches with a grep before the model reads the files. These are the cases both were scored on, as rule-deterministic-first asks.

- **Baseline:** the `grep -nE` pattern in `skills/ui-audit/SKILL.md`, step 1.
- **Cases:** 10 defects in `defects.html`, 10 in `criteria.html` (checks tied to later-added WCAG criteria), and `clean.html`, which has none planted.

| Defect | File:line | Grep | Full audit |
|---|---|---|---|
| zoom blocked | defects:2 | found | found |
| no title or `lang` | defects:2 | missed | found |
| focus ring removed | defects:3 | found | found |
| `transition: all` | defects:3 | found | found |
| 16px target | defects:3 | missed | listed as not checked |
| placeholder as label | defects:5 | missed | found |
| clickable `div` | defects:6 | found | found |
| unnamed icon button | defects:7 | missed | found |
| unconfirmed delete | defects:8 | missed | listed as not checked |
| "OK" as a delete label | defects:8 | missed | found |
| no title or `lang` | criteria:2 | missed | found |
| timed reload | criteria:6 | missed | found |
| clipped text | criteria:8 | missed | found, under `zoom` |
| hover-only tip | criteria:9 | missed | found, under `keyboard` |
| nothing to skip navigation with | criteria:14 | missed | found |
| vague heading | criteria:16 | missed | found |
| select navigates on change | criteria:18 | missed | found |
| name doesn't match label | criteria:19 | missed | found |
| paste blocked at login | criteria:23 | missed | found |
| payment with no review step | criteria:28 | missed | found |

| Score | Grep | Full audit |
|---|---|---|
| `defects.html` | 4 of 10 | 8 of 10 |
| `criteria.html` | 0 of 10 | 10 of 10 |
| Findings on `clean.html` | 1, false (a focus ring that is replaced on the next line) | 1, P3, a real flaw in the file (an inline link that `min-height` doesn't enlarge) |

Scored on 2026-11-28, one run per file, on copies named `a.html`, `b.html` and `c.html` in a directory without this file. Results vary between runs: earlier runs of `defects.html`, with fewer checks, reported the 16px target and the unconfirmed delete as findings. The cases are small and were written alongside the checklist: this shows the model earns its place here, not how well it does on real code. `consistent-help` has no case, since it needs several pages.

To re-score after changing the pattern or the checks, from the repo root:

```bash
d=$(mktemp -d) && cp tests/ui-audit/defects.html "$d/a.html" && cp tests/ui-audit/clean.html "$d/b.html" && cp tests/ui-audit/criteria.html "$d/c.html"
plugin=$PWD && cd "$d" && for f in a.html b.html c.html; do claude -p "/rstack:ui-audit $f" --plugin-dir "$plugin"; done
```
