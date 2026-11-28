# Platform: native HTML and modern CSS

The web platform now does natively much of what used to need JavaScript libraries. Native features are usually more accessible, faster, and less code. Check current browser support (caniuse, MDN Baseline) for anything marked *newer*, and use progressive enhancement: the experience should still work where the feature is missing.

## Native elements first

| Need | Use | Why |
|---|---|---|
| Modal dialog | `<dialog>` + `showModal()` | Focus trapping, Esc to close, top layer, `::backdrop`, background made inert |
| Non-modal popup (menu, popover, picker) | `popover` attribute + `popovertarget` | Top layer, light dismiss, Esc, no z-index fights |
| Disclosure / accordion | `<details>` / `<summary>` (shared `name` for exclusive accordions) | Keyboard and screen reader support for free |
| Making background content unreachable | `inert` attribute | Removes from tab order and accessibility tree in one step |
| Progress | `<progress>`, `<meter>` | Correct semantics for assistive tech |
| Form controls | Native inputs with correct `type`, `inputmode`, `autocomplete`, `enterkeyhint` | Mobile keyboards, autofill, validation |

## Layout

- **Grid and flexbox** for all layout; `gap` instead of margins between siblings.
- **Subgrid** (`grid-template-rows: subgrid`) aligns content across sibling cards (titles, prices, buttons line up).
- **Container queries** let a component adapt to the slot it's in:
  ```css
  .card-slot { container-type: inline-size; }
  @container (min-width: 28rem) { .card { grid-template-columns: 8rem 1fr; } }
  ```
- **Viewport units:** `dvh` / `svh` instead of `vh` on mobile, so browser chrome doesn't cut content off.
- **Logical properties** (`margin-inline`, `padding-block`, `inset-inline-start`) so layouts flip correctly in RTL.
- `scrollbar-gutter: stable` prevents layout shift when scrollbars appear.
- `scroll-padding-top` equal to a sticky header's height keeps anchored and focused content visible (helps WCAG 2.4.11).

## Selectors and logic

- **`:has()`** styles a parent based on its children: `.field:has(input:invalid:not(:placeholder-shown))`, `form:has(:focus-visible)`. Replaces many JS class toggles.
- **`:focus-visible`** for keyboard focus rings without showing them on mouse click.
- **`:user-invalid`** shows validation styles only after the user has interacted with the field.
- **Cascade layers** (`@layer reset, tokens, components, utilities;`) make specificity predictable, especially when mixing a component library with custom styles.
- **Native CSS nesting** is widely supported; keep nesting shallow.

## Color and theming

- `oklch()` for perceptually even palettes.
- `color-mix(in oklch, …)` for tints, overlays, and hover states.
- Relative color syntax `oklch(from var(--c) l c h)` to derive variants from one token.
- `color-scheme: light dark` plus `light-dark(<light>, <dark>)` for theme pairs.
- `accent-color` to brand native checkboxes, radios, range, and progress in one line.

## Motion and transitions

- **`@starting-style`** defines the "before" state for elements entering the page (including those going from `display: none`), so entry transitions need no JS.
- **`transition-behavior: allow-discrete`** lets `display` and `overlay` participate in transitions, so dialogs and popovers can animate out.
- **View Transitions:** `document.startViewTransition()` for same-document state changes; `@view-transition { navigation: auto; }` for cross-page transitions in multi-page apps (*newer*). Give elements a `view-transition-name` to morph between states.
- **Scroll-driven animations** (`animation-timeline: scroll()` / `view()`) for progress indicators and reveal effects without scroll listeners (*newer*; always respect reduced motion).
- **`interpolate-size: allow-keywords`** enables animating to `height: auto` (*newer*, Chromium first).

## Positioning

- **Anchor positioning** (`anchor-name`, `position-anchor`, `position-area`, `position-try-fallbacks`) tethers tooltips and menus to their trigger and flips them when out of space, replacing positioning libraries (*newer*; keep a library fallback if you must support older browsers).

## Typography

- `text-wrap: balance` for headings (evens out line lengths); `text-wrap: pretty` for paragraphs (avoids orphans).
- `font-variant-numeric: tabular-nums` for tables, timers, and prices.
- `font-display: swap` (or `optional` for non-critical fonts) and preloading the main font file to limit layout shift.
- Variable fonts give many weights in one file.

## Forms

- `field-sizing: content` lets textareas and inputs grow with their content (*newer*).
- Customizable `<select>` via `appearance: base-select` lets you fully style native selects while keeping their accessibility (*newer*, Chromium first; falls back to the normal select).

## Performance basics

- Set `width` / `height` or `aspect-ratio` on images and embeds to prevent layout shift (target CLS < 0.1).
- `loading="lazy"` for below-the-fold images and iframes; `fetchpriority="high"` for the main above-the-fold image.
- Responsive images with `srcset` / `sizes` and AVIF or WebP formats.
- `content-visibility: auto` for long off-screen sections; virtualize very long lists.
- Target Core Web Vitals: LCP < 2.5s, INP < 200ms, CLS < 0.1.
