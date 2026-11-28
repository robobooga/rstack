---
name: ui-audit
description: "Read-only audit of web UI for accessibility, keyboard and focus, forms, states, layout, motion, performance and interface copy, with findings ranked P0 to P3. Call /rstack:ui-audit for recently changed UI files; /rstack:ui-audit diff [base] for what the branch changed relative to base (defaults to the repo's default branch); /rstack:ui-audit <path> for a file or directory; /rstack:ui-audit full to sweep the codebase. Run by /rstack:next and the Review route of /rstack:go when UI files change."
---

# rstack ui-audit

Find defects that make a web interface harder or impossible to use. Report only: don't edit, stage or commit. Taste is out of scope: colors, fonts, visual style, title case against sentence case. Design decisions belong to `rstack:ui-craft`.

Skip and never read sensitive files, `node_modules`, `.git`, build output, vendored or generated files, and anything `.gitignored`.

## Modes

| Invocation | Mode | Scope |
|---|---|---|
| `/rstack:ui-audit` | **Targeted** | UI files in `git diff HEAD --name-only` and `git ls-files --others --exclude-standard` |
| `/rstack:ui-audit diff [base]` | **Diff** | UI files in `git diff <base>...HEAD`, `git diff HEAD`, and `git ls-files --others --exclude-standard`. `base` defaults to the repo's default branch (`origin/HEAD`, else `main`/`master`). Read each file in full, but report only findings on changed lines or caused by them |
| `/rstack:ui-audit <path>` | **Targeted** | That file or directory |
| `/rstack:ui-audit full` | **Full sweep** | Every UI file. Report the 15 most severe findings and count the rest |

UI files are `.html`, `.css`, `.scss`, `.less`, `.jsx`, `.tsx`, `.vue`, `.svelte`, `.astro`, `.sass`, `.mdx`, `.svg`, server-rendered templates, script files that build or style DOM, theme and design-token files in any format, and UI message catalogs. Native UI (SwiftUI, Compose, Flutter, and files that import `react-native`) isn't covered: skip it and name it under Not checked. None in scope → say `no UI files in scope` and stop.

## 1. Gather evidence

1. **Patterns.** Search the files in scope, then judge each hit in context and tag real ones `pattern`:

   ```bash
   grep -nE 'user-scalable *= *no|maximum-scale *= *1([^0-9]|$)|outline *: *(none|0)|outline-none|transition *: *all|transition-all|<(div|span)[^>]*on[Cc]lick' <files>
   ```

2. **Linter.** If the project already configures an accessibility, markup or style linter, check the script first: call the tool without `--fix` or `--write`, and skip it if a fix can't be turned off. Verify its findings in context and tag them `lint`. Don't install one.
3. **Source.** Read the files against the checks below. Follow shared components and tokens far enough to know a defect is real: a `Button` wrapper may add the label or focus ring.
4. **Rendered page.** If the app is running, or a map verify or documented dev command starts it, and you have browser tools: view each changed screen at 320px and desktop width, at 200% zoom, in each theme, by keyboard only, with empty, long and error content where you can produce them without writing real data. Never submit, delete, buy or send anything. Stop any server you started.

## 2. Checks

Cite the ID, so the same defect is named the same way every time.

| ID | Fails when | Usual severity |
|---|---|---|
| `a11y-name` | a control, input, image or icon button has no accessible name, or a decorative one is announced | P1 |
| `a11y-semantics` | a `div` or `span` acts as a button or link, headings skip levels, or ARIA contradicts the element | P1 |
| `a11y-announce` | a status, validation or async result changes on screen with no live region | P2 |
| `keyboard` | an action can't be reached or run by keyboard, focus order is illogical, focus is trapped or lost, a dialog can't be closed, or drag or swipe has no alternative | P0 |
| `focus` | the focus ring is removed without a replacement, or sticky UI covers the focused element | P1 |
| `contrast` | text is under 4.5:1 (large text 3:1), or a control edge or meaningful icon is under 3:1. Disabled controls, decorative text and logos are exempt | P1 |
| `color-only` | color is the only sign of state, error or category | P1 |
| `target-size` | a pointer target is under 24×24 CSS px with no spacing or other WCAG 2.5.8 exception | P1 |
| `target-comfort` | a touch target passes 24px but is under 44px | P3 |
| `zoom` | the viewport blocks zoom, or content is clipped at 200% | P1 |
| `form-label` | a placeholder is the only label | P1 |
| `form-input` | wrong input type, missing `autocomplete`, or paste blocked | P2 |
| `form-error` | an error is away from its field, gives no fix, or a failed submit loses input | P1 |
| `state-gap` | loading, empty, error or disabled state is missing | P2 |
| `destructive` | an irreversible action runs with neither confirmation nor undo | P0 |
| `overflow` | long text, many items or a narrow screen breaks the layout | P2 |
| `motion` | non-essential movement ignores `prefers-reduced-motion`, or moving content can't be paused | P2 |
| `motion-cost` | `transition: all`, or layout properties are animated | P3 |
| `layout-shift` | images or late content have no reserved space | P2 |
| `perf` | a long list isn't virtualized or paged, or layout is read inside a render or loop | P2 |
| `nav-state` | navigation isn't a real link, or a filter, tab or page that should be shareable is lost on reload | P2 |
| `theme` | a hardcoded value breaks a theme, or bypasses the project's tokens | P2 |
| `i18n` | dates, numbers or currency are formatted by hand in a localized product | P2 |
| `copy` | a button or link doesn't say what it does, or system jargon reaches the user | P3 |

A defect that fits no ID is `other`.

## 3. Rank

| Severity | Meaning |
|---|---|
| **P0** | Someone can't finish the task, or loses data |
| **P1** | Serious barrier for some users, usually a WCAG 2.2 A or AA failure |
| **P2** | Friction with a workaround |
| **P3** | Polish |

A poor but usable focus order is P1, not `keyboard`'s P0. Start from the table and move a finding up or down by its effect here, saying why.

## Evidence rules

- Every finding points to a `file:line`, or a screen and viewport, that you saw.
- A check you couldn't settle from what you saw goes under Not checked, including one that needs a rendered page or an action you mustn't take. Typical without a render: `contrast` and `target-size` (unless literal values settle them), `overflow`, 200% `zoom`, focus order and traps, `layout-shift`, `a11y-announce`, and `form-error` after a submit.
- Report a repeated defect once, with its locations.
- Never report a guess as a finding. No findings is a valid result.

## Report

```
UI audit: <mode>, <n> files, rendered: yes | no (<why>)

[P1] `path/to/file:line` — `a11y-name` Icon button has no name; screen readers say "button".
     → Fix: add aria-label="Close".

Summary:     P0 <n> · P1 <n> · P2 <n> · P3 <n>
Not checked: <checks the evidence couldn't cover, and what would cover them>
```

Order by severity. In a full sweep, add `<n> more not listed` when the list was cut.
