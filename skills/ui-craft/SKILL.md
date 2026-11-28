---
name: ui-craft
description: "Design and build UI, and settle design decisions: direction, layout, type, color, states, motion, copy, and which pattern to use. Use when building or reshaping a page, component, form, dashboard, or flow, or when asked \"how should this look or work\". Used by /rstack:next for items that change UI. To check existing UI for defects, use /rstack:ui-audit. Web, mobile and desktop; not for server-side code."
---

# rstack ui-craft

Good UI is a set of decisions you can explain. Each one (layout, type, color, spacing, pattern) should have a stated effect on the person using it. If the only answer is "that's the usual way", you haven't decided yet.

## 1. Read what exists

In an existing product, read the theme or token file, the component library, and two nearby screens before changing anything. Reuse them. The project's established look beats the style advice in sections 3, 6 and 7, never the floor in section 5. If an existing token or global style fails the floor, use a passing one for your change and report it. A new product has nothing to read yet.

## 2. Write the brief

Four lines, before any code:

- **Person:** who is using this, where, and what they were doing just before.
- **Job:** the one thing they came to do, as a verb. Rank everything on screen by how much it serves that.
- **Kind:** *tool* (dashboard, admin, settings, editor) or *showcase* (landing page, campaign, portfolio). A tool should feel familiar, stay dense where the work is dense, and get out of the way. A showcase should be memorable and can take risks.
- **Feel:** two or three words that rule something out. "Quiet and dense, like a ledger" does. "Sleek and intuitive" doesn't.

Ask only if the job is unclear. Otherwise state your assumption and go on.

## 3. Plan, then challenge the plan

Sketch the direction in a few lines: color roles, type, spacing unit, layout, how depth is shown, and one detail you couldn't lift into a different product. Then ask whether you'd have produced the same plan for any similar request. Change the parts where the answer is yes, and say what changed.

Habits that usually mean no choice was made. Use one only when the brief asks for it:

- gradient-filled headings, purple-blue gradients, blur or glow as decoration
- a grid of identical icon-and-text cards, or cards inside cards
- a giant statistic as the default opening of a page
- small labels or step numbers above headings that carry no information
- emoji in place of a real icon set
- a light or dark theme chosen by industry stereotype instead of by where the screen is used

## 4. Decide the pattern

**Modal, side panel, or page?**

| Situation | Use |
|---|---|
| A short confirmation or a few fields | modal |
| Editing while the list or canvas behind stays useful | side panel |
| Long, multi-step, or needs a link of its own | page |
| Reversible destructive action | do it, offer undo |
| Irreversible destructive action | confirm, naming what will be lost |

**How loud should a message be?**

| Situation | Use |
|---|---|
| Nothing can continue until it's handled | modal dialog |
| Ongoing condition (offline, expired plan) | banner that stays |
| A field is wrong | message beside the field |
| Something finished | brief toast |
| A toast with an action, or an error | stays until dismissed |

For anything else, prefer the pattern people already know from the platform. A new one has to earn the learning it costs.

## 5. Build to the floor

Stated in web terms. On native platforms use the platform's controls, accessibility APIs and size units.

In priority order. When time or space forces a trade, the higher line wins.

1. **Operable.** Native elements first (`button`, `a`, `label`, `dialog`), ARIA only where none fits. Every action works by keyboard, the focused element can always be seen, even under sticky bars, and drag or swipe has a click alternative.
2. **Readable.** Text contrast at least 4.5:1 (3:1 for large text and for the edges of controls), checked in each theme. Pair color with text, an icon or a shape wherever it carries meaning.
3. **Reachable.** Touch targets at least 24×24 CSS px; aim for 44×44 on touch screens.
4. **Every state.** Controls: resting, hovered, focused, pressed and disabled. Loading, empty, partial, error and success for data. An empty state says what to do next. An error says what happened and how to fix it.
5. **Forms.** Visible labels, the right input type and `autocomplete`, errors beside the field, input preserved after a failure.
6. **Layout holds.** 320px wide, 200% zoom, long and translated strings, zero items and thousands.
7. **Stable and fast.** Reserve space for images and late content, lazy-load what's off screen, virtualize long lists.

## 6. Make it look intended

- **Tokens.** Name colors by role (text, surface, border, accent, status). Components use tokens, not raw values.
- **Spacing.** One 4px or 8px scale. Tight inside a group, generous between groups.
- **Type.** One or two families. Levels differ clearly in size and weight. Keep running text near 45–75 characters per line, and use tabular figures in number columns.
- **Hierarchy.** One primary action per view. Squint: the order of importance should survive.
- **Depth.** Pick borders, shadows, or surface shades as the main method and stay with it.
- **Color.** Neutrals build the structure; accent marks action, status and identity.

## 7. Motion and words

- Animate only to show what changed, where something went, or that input registered. The more often someone sees it, the shorter it is, and keyboard-driven actions get none.
- Most interface transitions take 150–300ms, ease out on entry, and animate `transform` and `opacity`. Respect `prefers-reduced-motion`.
- Buttons name their action ("Delete project", not "OK"). An action keeps one name from button to confirmation. Write in the user's words, not the system's.

## 8. Look before you show it

Render it when you can, screenshot it, and read the screenshot: narrow and wide, each theme, keyboard only, empty and error states. Fix what you see. If you can't render it, say the result is unseen.

For web UI, then run `/rstack:ui-audit` (`diff <base>` on a branch, which includes uncommitted files), unless `rstack:next` will.

## Reviewing a design

When reviewing someone's design choices, give the biggest problems first as `| Now | Change | Why |`.
