# ui-audit baseline

`ui-audit` searches with a grep before the model reads the files. These are the cases both were scored on, as rule-deterministic-first asks.

- **Baseline:** the `grep -nE` pattern in `skills/ui-audit/SKILL.md`, step 1.
- **Cases:** 9 defects planted in `defects.html`, and `clean.html`, which has none.

| Planted defect | Line | Grep | Full audit |
|---|---|---|---|
| zoom blocked | 2 | found | found |
| focus ring removed | 3 | found | found |
| `transition: all` | 3 | found | found |
| clickable `div` | 6 | found | found |
| 16px target | 3 | missed | found |
| placeholder as label | 5 | missed | found |
| unnamed icon button | 7 | missed | found |
| unconfirmed delete | 8 | missed | found |
| "OK" as a delete label | 8 | missed | found |

| Score | Grep | Full audit |
|---|---|---|
| Defects found | 4 of 9 | 9 of 9 |
| Findings on `clean.html` | 1, false (a focus ring that is replaced on the next line) | 2, both P3: an inline link that `min-height` doesn't enlarge (a real flaw in the file), and a disabled button with no reason given (a judgment call) |

Scored on 2026-11-28, one run per file, on copies named `a.html` and `b.html` in a directory without this file, so neither the names nor this table could give the answers away. An earlier run under the original names reported nothing on `clean.html`, so expect some variation between runs. The cases are small and were written alongside the checklist: this shows the model earns its place here, not how well it does on real code.

To re-score after changing the pattern or the checks, from the repo root:

```bash
d=$(mktemp -d) && cp tests/ui-audit/defects.html "$d/a.html" && cp tests/ui-audit/clean.html "$d/b.html"
plugin=$PWD && cd "$d" && for f in a.html b.html; do claude -p "/rstack:ui-audit $f" --plugin-dir "$plugin"; done
```
