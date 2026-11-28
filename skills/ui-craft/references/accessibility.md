# Accessibility: WCAG 2.2 AA checklist (selected criteria)

The target is WCAG 2.2 Level AA, the bar referenced by the European Accessibility Act (via EN 301 549) and most procurement rules. Success criterion numbers are given so findings can cite them. 2.2 additions are marked **(new in 2.2)**.

## Perceivable

| SC | Check |
|---|---|
| 1.1.1 Non-text content | Meaningful images have alt text describing their purpose; decorative ones have `alt=""`. Icon-only buttons have an accessible name. |
| 1.3.1 Info and relationships | Structure is in the markup: headings, lists, tables with headers, `<label>` tied to inputs, fieldsets for groups. |
| 1.3.5 Identify input purpose | Personal-data fields use the right `autocomplete` values. |
| 1.4.1 Use of color | Color is never the only way to convey meaning (errors, status, links in body text, chart series). |
| 1.4.3 Contrast (minimum) | Text 4.5:1; large text (24px, or 18.66px bold) 3:1. Includes placeholder text and text on images. |
| 1.4.4 Resize text | Usable at 200% browser zoom without loss of content. |
| 1.4.10 Reflow | No horizontal scrolling at 320 CSS px width (except data tables, maps, and similar). |
| 1.4.11 Non-text contrast | Input borders, focus indicators, icons that carry meaning, and chart elements reach 3:1 against neighbors. |
| 1.4.12 Text spacing | Layout survives increased line height, letter, word, and paragraph spacing (no fixed-height text boxes that clip). |
| 1.4.13 Content on hover or focus | Tooltips and popovers can be dismissed (Esc), can be hovered without vanishing, and stay until dismissed or no longer relevant. |

## Operable

| SC | Check |
|---|---|
| 2.1.1 Keyboard | Everything works with a keyboard alone. Custom widgets follow the ARIA Authoring Practices keyboard patterns. |
| 2.1.2 No keyboard trap | Focus can always leave a component (modals trap focus intentionally but close with Esc). |
| 2.2.1 Timing adjustable | Time limits can be extended or turned off; auto-dismissing content with actions gives enough time. |
| 2.2.2 Pause, stop, hide | Auto-moving, blinking, or auto-updating content can be paused. |
| 2.4.1 Bypass blocks | Skip link or landmarks to jump past repeated navigation. |
| 2.4.2 Page titled | Each page or view has a descriptive `<title>`; SPAs update it on navigation. |
| 2.4.3 Focus order | Tab order follows the visual and logical order. Opening a dialog moves focus into it; closing returns focus to the trigger. |
| 2.4.6 Headings and labels | Headings and labels describe the content and purpose. |
| 2.4.7 Focus visible | Keyboard focus is always visible. Use `:focus-visible`; never remove outlines without a replacement. |
| 2.4.11 Focus not obscured (minimum) **(new in 2.2)** | The focused element isn't fully hidden by sticky headers, footers, cookie banners, or chat widgets. Use `scroll-padding` to compensate for sticky bars. |
| 2.5.3 Label in name | A control's accessible name contains its visible label text (voice control users say what they see). |
| 2.5.7 Dragging movements **(new in 2.2)** | Anything done by dragging (reorder, slider, map pan) also has a single-pointer alternative (buttons, click-to-move, inputs). |
| 2.5.8 Target size (minimum) **(new in 2.2)** | Targets are at least 24×24 CSS px, or have enough spacing that a 24px circle around each doesn't overlap another. For touch-first UI, aim for 44×44. |

## Understandable

| SC | Check |
|---|---|
| 3.1.1 Language of page | `<html lang="…">` is set. |
| 3.2.1 / 3.2.2 On focus / On input | Focusing or changing a control doesn't trigger unexpected navigation or submission. |
| 3.2.6 Consistent help **(new in 2.2)** | Help mechanisms (contact link, chat, help page) appear in the same relative place across pages. |
| 3.3.1 Error identification | Errors are identified in text and tied to the field (`aria-describedby`, `aria-invalid`). |
| 3.3.2 Labels or instructions | Inputs have labels; format requirements are stated before input, not only after an error. |
| 3.3.3 Error suggestion | Error messages suggest a fix when one is known. |
| 3.3.4 Error prevention (legal, financial, data) | Important submissions can be reviewed and confirmed, corrected, or reversed. |
| 3.3.7 Redundant entry **(new in 2.2)** | Don't make people re-enter information already given in the same process (offer it pre-filled or selectable). |
| 3.3.8 Accessible authentication (minimum) **(new in 2.2)** | Login doesn't require a cognitive test (memorizing, transcribing, puzzles) without an alternative. Allow paste and password managers; support passkeys or email links where possible. |

## Robust

| SC | Check |
|---|---|
| 4.1.2 Name, role, value | Custom controls expose correct role, name, and state (`aria-expanded`, `aria-pressed`, `aria-selected`, `aria-checked`). Prefer native elements so you get this free. |
| 4.1.3 Status messages | Results, saves, errors, and toasts that appear without focus change are announced via `role="status"` / `aria-live="polite"` (or `role="alert"` for urgent errors). |

## Beyond the minimum

- **Contrast method:** WCAG 2 ratios are the legal baseline. APCA (the proposed WCAG 3 method) models perceived contrast better, especially for dark mode and thin text; you can use it as an extra check, but don't report APCA alone as compliance.
- **User preferences:** honor `prefers-reduced-motion`, `prefers-color-scheme`, `prefers-contrast`, and `forced-colors` (Windows High Contrast; test that focus rings and borders still show, using `outline` rather than `box-shadow` for focus).
- **Screen reader smoke test:** navigate the main flow with VoiceOver or NVDA by headings, landmarks, and Tab. Listen for unlabeled buttons, duplicate announcements, and silent state changes.
- **Automated tools** (axe, Lighthouse) catch only about a third of issues; they're a floor, not a sign-off.

## Rule of thumb for ARIA

Use a native element if one exists (`<button>`, `<a href>`, `<dialog>`, `<details>`, `<select>`, `<input type="checkbox">`). Add ARIA only to fill gaps, and test it. Wrong ARIA is worse than none.
