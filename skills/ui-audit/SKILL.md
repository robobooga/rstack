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

Cite the ID, so the same defect is named the same way every time, and the WCAG criterion where the table gives one. Cite only the criterion that failed. `../ui-craft/references/accessibility.md` summarizes most of them. It and this table cover selected criteria, not all of WCAG 2.2 AA.

| ID | Fails when | WCAG | Usual severity |
|---|---|---|---|
| `a11y-name` | a control, input, image or icon button has no accessible name, or a decorative one is announced | 1.1.1, 4.1.2 | P1 |
| `a11y-semantics` | a `div` or `span` acts as a button or link, headings skip levels, or ARIA contradicts the element | 1.3.1, 4.1.2 | P1 |
| `a11y-announce` | a status, validation or async result changes on screen with no live region | 4.1.3 | P2 |
| `keyboard` | an action can't be reached or run by keyboard, focus order is illogical, focus is trapped or lost, a dialog can't be closed, or drag or swipe has no alternative | 2.1.1, 2.1.2, 2.4.3, 2.5.7 | P0 |
| `focus` | the focus ring is removed without a replacement, or sticky UI covers the focused element | 2.4.7, 2.4.11 | P1 |
| `contrast` | text is under 4.5:1 (large text 3:1), or a control edge or meaningful icon is under 3:1. Disabled controls, decorative text and logos are exempt | 1.4.3, 1.4.11 | P1 |
| `color-only` | color is the only sign of state, error or category | 1.4.1 | P1 |
| `target-size` | a pointer target is under 24×24 CSS px. Exempt: enough spacing, an equivalent control, a link in running text, unstyled browser controls, or an essential size | 2.5.8 | P1 |
| `target-comfort` | a touch target passes 24px but is under 44px | — | P3 |
| `zoom` | the viewport blocks zoom, or content is clipped at 200% | 1.4.4, 1.4.10 | P1 |
| `form-label` | a placeholder is the only label | 3.3.2 | P1 |
| `form-input` | wrong input type, missing `autocomplete` (1.3.5), or paste blocked outside login (login is `auth`) | 1.3.5 | P2 |
| `form-error` | an error is away from its field, gives no fix, or a failed submit loses input | 3.3.1, 3.3.3, 3.3.7 | P1 |
| `state-gap` | loading, empty, error or disabled state is missing | — | P2 |
| `destructive` | an irreversible action runs with neither confirmation nor undo | — | P0 |
| `overflow` | long text, many items or a narrow screen breaks the layout | — | P2 |
| `motion` | non-essential movement ignores `prefers-reduced-motion` (no criterion at AA), or moving, blinking or auto-updating content can't be paused (2.2.2) | 2.2.2 | P2 |
| `motion-cost` | `transition: all`, or layout properties are animated | — | P3 |
| `layout-shift` | images or late content have no reserved space | — | P2 |
| `perf` | a long list isn't virtualized or paged, or layout is read inside a render or loop | — | P2 |
| `nav-state` | navigation isn't a real link, or a filter, tab or page that should be shareable is lost on reload | — | P2 |
| `theme` | a hardcoded value breaks a theme, or bypasses the project's tokens | — | P2 |
| `i18n` | dates, numbers or currency are formatted by hand in a localized product | — | P2 |
| `copy` | a button or link doesn't say what it does, or system jargon reaches the user | — | P3 |
| `page-meta` | the page or view has no descriptive title, or no `lang` | 2.4.2, 3.1.1 | P1 |
| `bypass` | repeated navigation can't be skipped by a link or landmarks | 2.4.1 | P2 |
| `text-spacing` | increased line, letter, word or paragraph spacing clips or hides text | 1.4.12 | P2 |
| `hover-content` | a tooltip or popover can't be dismissed or hovered, or vanishes on its own | 1.4.13 | P2 |
| `timing` | a time limit can't be extended or turned off, or a message with an action disappears too soon. Real-time, essential and over-20-hour limits are exempt | 2.2.1 | P1 |
| `label-in-name` | a control's accessible name doesn't contain its visible label | 2.5.3 | P2 |
| `context-change` | focusing or changing a control navigates or submits unexpectedly | 3.2.1, 3.2.2 | P1 |
| `auth` | login needs memorizing, transcribing or a puzzle with no alternative, or blocks paste or password managers | 3.3.8 | P0 |
| `submit-safety` | a legal, financial or personal-data submission can't be reversed, checked or confirmed. Deleting is `destructive` | 3.3.4 | P1 |
| `consistent-help` | help moves to a different relative place between pages | 3.2.6 | P3 |
| `headings-labels` | a heading or label doesn't say what its content or field is, or two can't be told apart | 2.4.6 | P2 |

A defect that fits no ID is `other`.

## 3. Rank

| Severity | Meaning |
|---|---|
| **P0** | Someone can't finish the task, or loses data |
| **P1** | Serious barrier for some users, usually a WCAG 2.2 A or AA failure |
| **P2** | Friction with a workaround |
| **P3** | Polish |

Some A and AA rows start below P1 because there's usually a way around them. A poor but usable focus order is P1, not `keyboard`'s P0. Start from the table and move a finding up or down by its effect here, saying why.

## Evidence rules

- Every finding points to a `file:line`, or a screen and viewport, that you saw.
- A check you couldn't settle from what you saw goes under Not checked, including one that needs a rendered page or an action you mustn't take. Typical without a render: `contrast` and `target-size` (unless literal values settle them), `overflow`, 200% `zoom`, focus order and traps, `layout-shift`, `a11y-announce`, `text-spacing`, `hover-content`, `timing`, `consistent-help` (needs several pages), and `form-error` after a submit. When the scope has media, gestures or page-to-page navigation, say that captions, audio control, flashing, orientation, pointer gestures, single-key shortcuts and cross-page consistency beyond help have no check here.
- Report a repeated defect once, with its locations. Where several findings share a cause (a shared component, a token, a missing state), report the cause once.
- Never report a guess as a finding. No findings is a valid result.

## Report

```
UI audit: <mode>, <n> files, rendered: yes | no (<why>)

[P1] `path/to/file:line` — `a11y-name` (WCAG 4.1.2) Icon button has no name; screen readers say "button".
     → Fix: add aria-label="Close".

Summary:     P0 <n> · P1 <n> · P2 <n> · P3 <n>
Not checked: <checks the evidence couldn't cover, and what would cover them>
```

Order by severity. In a full sweep, add `<n> more not listed` when the list was cut.
