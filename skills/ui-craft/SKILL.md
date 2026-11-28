---
name: ui-craft
description: "Design and build UI, and settle design decisions, starting from the job the screen does for a real person: job, structure, system, surface, behavior, proof. Use when building, restyling or polishing a page, component, form, dashboard or flow, or when asked \"how should this look or work\". Used by /rstack:next for items that change UI. To review or audit existing UI for defects, use /rstack:ui-audit. Web, mobile and desktop; not for backend-only work."
---

# rstack ui-craft

A screen is an answer to a question someone has in the middle of a task. Get the question right and most design decisions follow from it. Get it wrong and no amount of polish saves the screen.

Work through six layers in order. Each layer constrains the next, so a problem found late usually means an earlier layer was skipped.

```
1 Job  →  2 Structure  →  3 System  →  4 Surface  →  5 Behavior  →  6 Proof
```

Pick a mode first:

| Mode | Trigger | Do |
|---|---|---|
| **Build** | New screen, component, or page | All six layers. Write the job brief before any markup. |
| **Decide** | "Should this be a modal or a page?", "what do you think of this design?" | Write the job brief, then judge the options against layers 1 to 5. Answer with the biggest problems first as `Now / Change / Why`. Don't edit unless asked. For a defect review of existing UI, use `rstack:ui-audit`. |
| **Polish** | "Polish / tighten / finish this" | Layers 5 and 6 on existing work, plus a hierarchy pass from layer 2. Keep the existing visual language. |

## Before anything: read what exists

In an existing codebase, the project's design system wins. Before writing UI:

- Find the tokens (CSS variables, Tailwind config, theme file) and one or two representative components.
- Reuse existing tokens and components. Add a token only when no existing one fits, and name it in the project's existing convention.
- If the request conflicts with the system (an off-scale spacing value, a new color), say so and propose the closest system-compliant option instead of silently overriding.
- The system doesn't win over accessibility. If an existing token or global style fails `references/accessibility.md` (low contrast, focus rings removed), use a passing value for your change and report it.

Greenfield work has no system yet; layer 3 builds one.

The references are written for the web. On native platforms keep the layers, and use the platform's controls, accessibility APIs and size units.

---

## 1. Job

Write a short brief, in the response or a comment, before building:

- **Person and moment.** Who is here, what they just did, what they'll do next. "Ops engineer paged at 2am, opened from a Slack alert" designs a different screen than "manager doing a weekly review."
- **The question this screen answers.** One sentence. "Which deploy broke checkout?" "Is my order on its way?" If you can't write it, the screen is probably two screens.
- **Primary action.** The one thing most people should do next. Exactly one per screen; everything else is visibly secondary.
- **Frequency.** First-run, occasional, daily, or many times an hour. Frequency decides density, how much to explain, and whether anything should animate.
- **Context of use.** Device, input (touch, mouse, keyboard-heavy), environment (bright office, phone in a car park), and connection quality.

Ask one clarifying question only when the answer would change the structure. Otherwise state the assumption in the brief and proceed.

## 2. Structure

Decide what goes where before deciding what it looks like. Build with real or realistic content, never lorem ipsum, because content length and shape drive layout.

- **Order by the question.** The answer to the screen's question goes where eyes land first. Supporting detail follows. Rarely-needed controls move to menus, disclosure, or settings.
- **Group by meaning.** Proximity, alignment, and shared containers signal what belongs together (Gestalt). Spacing between groups must be clearly larger than spacing within them.
- **One level of emphasis per region.** If everything is bold, nothing is. Rank each element: primary, secondary, tertiary. Most elements are tertiary.
- **Put frequent and destructive actions deliberately.** Frequent actions are large and close to where attention already is (Fitts). Destructive actions are separated from frequent ones and never the default.
- **Fewer choices at decision points.** More options slow decisions (Hick). Offer a sensible default and progressive disclosure rather than a wall of equal options.
- **Use conventions people already know.** Familiar patterns cost zero learning (Jakob's law). Invent a pattern only when the job truly needs one, and then make it discoverable.

For choosing containers and navigation (modal vs drawer vs page, tabs vs segmented control, table vs cards), see `references/structure.md`.

## 3. System

A small set of tokens, decided once and applied everywhere. Consistency is what makes an interface feel trustworthy.

- **Spacing** on one base unit (4px is a safe default). A short named scale, not arbitrary values.
- **Type scale** of 5 to 7 steps from a single ratio. Denser, more frequent tools use a tighter ratio.
- **Color** as roles, not swatches: text (3 to 4 levels), surfaces (2 to 4 elevation steps), borders (2 to 3 strengths), one primary action color, and status colors (danger, warning, success, info). Define in OKLCH so lightness steps are perceptually even.
- **Radius, shadow, and motion** each as a short scale.
- **Light and dark** defined together from the start, via `light-dark()` or theme-scoped variables. Each theme is checked for contrast on its own.

Details, starter values, and naming guidance: `references/system.md`.

## 4. Surface

Visual choices should be explainable from the job brief. "It looks modern" is not a reason. "Data-dense and read many times a day, so a compact type scale, tabular numbers, and borders instead of shadows" is.

- **Typography carries hierarchy first.** Size, weight, and color differences establish order before boxes or color do. Body text 16px minimum on the web, line length about 45 to 75 characters.
- **Color is for meaning.** Neutrals build the structure; color marks the primary action, status, selection, and identity. If removing a color loses no information, it is decoration and should be rare.
- **Depth tells stacking order.** Use one approach consistently (borders, shadows, or surface tint) so people can read what is on top of what.
- **Imagery and illustration must be real and specific** to the product. A generic stock image or a colored placeholder box is a gap, not a design.
- **Brand surfaces earn more expression** (landing pages, campaigns). Expression still serves the job: what should a visitor understand and do within ten seconds?

Before building, ask whether you'd have produced the same design for any similar request. Change the parts where the answer is yes. These usually mean no choice was made, so use one only when the brief asks for it:

- gradient-filled headings, purple-blue gradients, blur or glow as decoration
- a grid of identical icon-and-text cards, or cards inside cards
- a giant statistic as the default opening of a page
- small labels or step numbers above headings that carry no information
- emoji in place of a real icon set
- a light or dark theme chosen by industry stereotype instead of by where the screen is used

When the output feels generic, the fix is almost always upstream: a vague job brief or placeholder content. Go back to layer 1, not to a list of trendy styles.

## 5. Behavior

An interface is mostly states and transitions. Design every one of them.

- **Every interactive element** has default, hover (pointer devices only), focus-visible, active/pressed, disabled, and loading where relevant.
- **Every data view** has loading, empty, partial, error, and full states. An empty state explains what will appear and how to make it appear. An error says what happened and what to do next.
- **Respond fast.** Acknowledge input within about 100ms. Past about 1s, show progress. Past about 10s, show determinate progress and let people leave and come back.
- **Prefer undo over confirm.** A confirmation dialog people click through by habit protects nothing. Use confirmation only for irreversible, high-cost actions, and name the consequence in the button ("Delete 14 files").
- **Motion explains change.** Animate to show where something came from, went to, or what changed. Skip animation for actions repeated many times an hour. Always provide a reduced-motion path.
- **Forms** keep visible labels, validate on blur or submit (not on every keystroke), explain errors next to the field, and never discard what someone typed.

Timing values, motion guidance, and form detail: `references/behavior.md`. AI features (streaming, generation, agents) have their own patterns: `references/ai-features.md`.

## 6. Proof

Don't claim it works; check it. Before presenting:

- **Accessibility:** run the checklist of selected WCAG 2.2 AA criteria in `references/accessibility.md`. Contrast, keyboard path, focus visibility, target size, labels, and status announcements at a minimum.
- **Extremes:** 320px wide, 200% zoom, very long and very short strings, empty data, 1,000 rows, slow network, RTL if the product is localized, and both color themes.
- **The question test:** show the screen (or describe the first viewport) and check that the answer to the job's question is the first thing a person would notice.
- **Look at it.** If you can run the app or open the page in a browser, take a screenshot and actually read it. Fix overlap, clipping, misalignment, and blank states before showing.
- **Platform:** use native elements and modern CSS where they fit (`references/platform.md`). Edit source files and run the project's build; never patch build output.

For web UI, then run `rstack:ui-audit` (`diff <base>` on a branch, which includes uncommitted files), unless `rstack:next` will. If you couldn't render the result, say it is unseen.

If everything passes on the first attempt, say so plainly. Don't invent problems to show iteration.

---

## Writing in the interface

Words are part of the design and often the cheapest fix.

- Name things the way the user does, not the way the database does.
- Buttons say what happens: verb + object ("Send invoice", not "Submit" or "OK").
- Links make sense out of context ("View billing history", not "Click here").
- Errors are specific and blame-free: what went wrong, why if known, how to fix it.
- Cut words that restate the heading or the obvious. Every sentence on a screen competes for attention.
- Use sentence case for UI text. Reserve all caps for very short labels, if at all.

## Reference files

Load only what the task needs.

| File | Load when |
|---|---|
| `references/structure.md` | Choosing layout, navigation, containers, or data display patterns |
| `references/system.md` | Creating or extending tokens, type scale, color, dark mode |
| `references/behavior.md` | States, feedback timing, motion, forms, errors, notifications |
| `references/accessibility.md` | Any build (the Proof layer) |
| `references/platform.md` | Writing HTML/CSS; choosing native elements and modern CSS features |
| `references/ai-features.md` | The UI includes generated content, chat, streaming, or agent actions |
