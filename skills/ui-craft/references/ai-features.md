# AI features: generated content, chat, agents

AI output is slow, variable, and sometimes wrong. The interface's job is to make that workable: show progress, let people steer and stop, make it easy to check the output, and keep people in control of consequential actions.

## Input

- **Start from the task, not a blank box.** Offer example prompts, templates, or task-specific entry points ("Summarize this thread", "Draft a reply"). A bare chat box makes people guess what's possible.
- **Show what the model will see.** Make attached context visible and removable (selected text, files, current page) so people know what the answer is based on.
- **Structured controls beat prompt tricks.** If people often say "shorter" or "more formal", make those buttons or options.

## While generating

- **Stream output** so people can start reading and decide early whether it's on track. Keep the scroll position stable: don't yank the view to the bottom if the person has scrolled up to read.
- **Always offer Stop.** It's the most important control during generation; place it where the send button was.
- **Show stages for long tasks** ("Searching 12 sources", "Reading results", "Writing"), with real progress, not a fake timer.
- **Reserve space** for content that's coming so the layout doesn't jump with each chunk; render markdown progressively without flicker.

## Output

- **Make it checkable.** Cite sources inline and link to them. Show what was changed (a diff) rather than only the final result. Mark uncertain or unverified parts.
- **Make it editable.** Generated text should be directly editable, not locked in a bubble. Edits and regenerations shouldn't destroy earlier versions; let people compare and go back.
- **Offer next steps** that fit the result: copy, insert, refine, regenerate, use as a draft.
- **Be honest about limits.** If the model can't do something or isn't sure, say so plainly in the UI; don't dress up a failure as a confident answer.
- **Distinguish AI-generated content** from human-written or source content where it matters (shared documents, messages sent to others).

## Agents and actions

When the AI can take actions (send, edit, buy, delete, run code):

- **Preview before commit** for anything external, costly, or hard to undo: show exactly what will happen ("Send this email to 3 people") and let people edit or cancel.
- **Scale confirmation to risk.** Reading and drafting need no approval; sending, paying, deleting, and publishing do. Let people grant standing permission for low-risk repeated actions.
- **Show the work.** A readable log of steps taken, with the ability to inspect each, builds trust and helps people spot where it went wrong.
- **Undo** wherever technically possible, and say clearly when an action can't be undone.
- **Background work** needs a status surface (task list, progress indicator) and a notification on completion or when input is needed.

## Errors and failure

- Distinguish failure types: the request failed (retry), the model refused (say why and what's possible instead), the output was poor (refine or regenerate), a limit was reached (say which and when it resets).
- Keep the user's prompt and context after any failure so they can retry without retyping.

## Feedback

- Lightweight feedback (thumbs, "this was wrong") sits near each output. Make it optional and fast; ask for detail only after the first tap.
