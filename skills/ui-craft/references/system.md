# System: tokens, type, color

## Principles

- **Fewer tokens, used everywhere**, beats many tokens used inconsistently. Every value in components should come from a token.
- **Two tiers.** Primitive tokens hold raw values (`--blue-600`, `--space-4`). Semantic tokens say what they're for (`--color-action`, `--color-text-muted`, `--space-gap-section`). Components use only semantic tokens, so themes and rebrands change one layer.
- **Name by role, not appearance**, at the semantic tier: `--color-danger` survives a palette change; `--color-red` doesn't.

## Spacing

A 4px base with a short scale covers almost everything:

```css
--space-1: 4px;  --space-2: 8px;  --space-3: 12px; --space-4: 16px;
--space-5: 24px; --space-6: 32px; --space-7: 48px; --space-8: 64px;
```

Use smaller steps inside components and larger steps between groups and sections. Gap between groups must be visibly larger than gap within a group, or grouping disappears.

## Type

- Pick a scale ratio and generate 5 to 7 sizes. Dense, frequent-use tools: about 1.125 to 1.2. Editorial and marketing pages: about 1.25 to 1.333 or more.
- Body: 16px minimum on the web; line height about 1.4 to 1.6 for body, tighter (1.1 to 1.25) for large headings.
- Differentiate levels with more than size: weight and color too. Two sizes that differ by one step and nothing else look like a mistake.
- One family is often enough; two at most for most products (plus monospace for code). Choose fonts for legibility at the sizes you'll actually use and for the product's character. System font stacks are a fine, fast choice for tools.
- Numbers that are compared or change in place use `font-variant-numeric: tabular-nums`.
- Use fluid type (`clamp()`) for large display headings on marketing pages; keep app UI text at fixed steps so density stays predictable.

## Color

Define in OKLCH. Lightness steps are perceptually even, so a ramp from L 0.98 to L 0.2 looks like even steps, which hex/HSL ramps don't.

Semantic roles to define:

| Role | Levels |
|---|---|
| Text | primary, secondary, muted (and disabled) |
| Surface | page, raised (cards), overlay (menus, dialogs), sunken (wells, inputs if the style uses them) |
| Border | subtle (dividers), default (inputs, cards), strong (hover/selected) |
| Action | primary background, primary text-on, hover, pressed |
| Focus | focus ring (must reach 3:1 against adjacent colors) |
| Status | danger, warning, success, info, each with a background, a border, and a text/icon tone |

Guidelines:

- Neutrals do most of the work. Use the action color for the primary action and selection, not for decoration.
- Status colors always come with an icon or text label; color alone fails color-blind users and grayscale screens.
- Derive hover and pressed states with relative color syntax or `color-mix()` instead of hand-picking more swatches:
  ```css
  --color-action-hover: oklch(from var(--color-action) calc(l - 0.06) c h);
  --color-action-tint: color-mix(in oklch, var(--color-action) 12%, transparent);
  ```
- Check every text/background pair you actually use for contrast (see accessibility.md), in both themes.

## Dark mode

- Define both themes together. Use `color-scheme: light dark` and `light-dark()` for simple pairs, or a `[data-theme]` attribute for full control and a user toggle.
- Dark surfaces are dark gray, not pure black; raised surfaces get *lighter* as they come forward, because shadows barely show on dark backgrounds.
- Reduce saturation of large colored areas in dark mode; fully saturated colors vibrate against dark backgrounds.
- Images and illustrations may need dark variants or a slight dimming.
- Respect the OS setting by default; let people override it.

## Radius, shadow, motion tokens

- **Radius:** 3 to 4 steps (e.g. 4, 8, 12, full). Nested elements use a smaller radius than their container (inner radius ≈ outer radius minus padding) so corners look concentric.
- **Shadow:** 2 to 4 elevation steps, each tied to a surface role (raised, overlay, dialog). Use one depth approach throughout.
- **Motion:** a few durations (fast ~120ms, base ~200ms, slow ~320ms) and 2 to 3 easing curves; see behavior.md.

## Recording the system

When you create a system in a greenfield project, write the tokens to one file (`tokens.css`, the Tailwind theme, or the framework's equivalent) and add a short comment explaining each semantic group. That file is the source of truth for later work.
