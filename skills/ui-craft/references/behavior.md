# Behavior: states, feedback, motion, forms

## Response time

Classic thresholds (Nielsen, from Miller 1968 and Card et al. 1991), still the right mental model:

| Delay | Perception | Do |
|---|---|---|
| < ~100ms | Instant | Nothing extra; just respond |
| ~100ms to 1s | Noticeable, flow kept | Immediate acknowledgement (pressed state, optimistic update) |
| 1s to 10s | Attention starts to wander | Show progress: skeleton for content, spinner or progress bar for actions |
| > 10s | Attention lost | Determinate progress, time estimate, let people do something else and notify on completion |

- Delay showing a spinner by ~200 to 300ms so fast responses don't flash one; once shown, keep it visible briefly so it doesn't flicker.
- Skeletons should match the layout that will load, so nothing jumps when content arrives.
- **Optimistic updates** for low-risk, usually-successful actions (like, rename, reorder): apply immediately, reconcile on response, and roll back visibly with an explanation if it fails.

## State inventory

For every component, check:

- **Interactive:** default, hover (gate behind `@media (hover: hover)`), focus-visible, active/pressed, selected, disabled, loading.
- **Data:** loading, empty (first use), empty (no results for this filter, with a way to clear it), partial, error, full, stale/offline.
- **Content extremes:** one item, thousands of items, missing optional fields, very long names, user-generated content with emoji and unusual characters.

Disabled controls should say why, either in nearby text or a tooltip that is also reachable by keyboard. Often the better choice is leaving the control enabled and explaining what's missing on click.

## Errors

- Prevent first: constrain inputs, offer defaults, confirm before irreversible actions.
- When an error happens: say what happened in plain words, why if known, and what to do. Keep the user's work.
- Place the message where the problem is (next to the field, on the failed row) and also summarize at the top for long forms.
- Network and server errors offer a retry. Don't show raw error codes as the only message; include them as secondary detail for support.

## Forms

- Visible labels above or beside fields. Placeholder text is a hint, not a label.
- Mark optional fields (or required ones, whichever is rarer), consistently.
- Use the correct `type`, `inputmode`, and `autocomplete` values so mobile keyboards and autofill work.
- Validate on blur or on submit, not on each keystroke. Clear an error as soon as it's fixed.
- On a failed submit, move focus to the first invalid field (or an error summary that links to each field).
- Keep the submit button enabled; on click, show progress and prevent double submission.
- Never block paste. Never clear the form on error.
- Long forms: group into sections; for many steps, save progress and allow going back without losing data.

## Notifications

| Situation | Pattern |
|---|---|
| Confirmation of an action the user just took | Toast, auto-dismiss after ~4 to 6s |
| A toast with Undo or another action | Stays until dismissed |
| Error the user must act on | Inline, persistent, near the problem |
| Ongoing condition (offline, maintenance) | Banner until resolved |
| Something happened while they were away | Notification center / badge |

Toasts are announced with a live region and don't steal focus.

## Motion

Ask why it moves. Good reasons: show where something came from or went (spatial continuity), show what changed, give feedback that input was received, soften an otherwise jarring change. "Looks nice" alone is not enough for anything people see often.

- **How often is it seen?** Frequent actions get little or no animation; one-time moments (onboarding, completion) can afford more.
- **Durations:** small feedback ~100 to 150ms; menus, popovers, tooltips ~150 to 200ms; panels and dialogs ~200 to 300ms; large page transitions up to ~400ms. Exits slightly faster than entrances.
- **Easing:** things entering or responding to input decelerate (ease-out family). Things moving from one on-screen place to another accelerate then decelerate (ease-in-out). Pure ease-in feels sluggish for UI because the slow part happens while the user waits.
- **Motion should be interruptible.** CSS transitions retarget smoothly when the state flips mid-way; keyframe animations restart. Prefer transitions for toggled UI.
- **Animate cheap properties.** `transform` and `opacity` stay on the compositor. Animating `width`, `height`, `top`, or `margin` triggers layout and stutters on slower devices. Never use `transition: all`.
- **Reduced motion:** under `@media (prefers-reduced-motion: reduce)`, replace movement with an opacity change or no transition. Don't remove feedback entirely.
- Avoid motion that runs without user action (looping, parallax, auto-advancing carousels) unless it can be paused (WCAG 2.2.2).

```css
:root {
  --dur-fast: 120ms; --dur-base: 200ms; --dur-slow: 320ms;
  --ease-enter: cubic-bezier(0.2, 0.8, 0.2, 1);
  --ease-move: cubic-bezier(0.6, 0, 0.3, 1);
}
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation-duration: 1ms !important; transition-duration: 1ms !important; }
}
```

The global reduced-motion rule is a backstop; designing a specific reduced alternative for important transitions is better.
