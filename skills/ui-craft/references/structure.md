# Structure: layout, navigation, containers

## Information architecture

- **Navigation mirrors the user's mental model**, not the org chart or the codebase. Card-sort mentally: where would this person look for it?
- **Breadth over depth for frequent tasks.** Two clicks to a common destination beats a perfectly tidy hierarchy five levels deep.
- **Show where people are.** Current location is always visible (active nav item, page title, breadcrumb for deep hierarchies).
- **State lives in the URL.** Filters, sort, selected tab, open record, and pagination should be shareable and survive refresh and the back button.

## Choosing a container

| Need | Use | Avoid when |
|---|---|---|
| Short, focused decision that blocks progress (confirm, pick one option) | **Modal dialog** | The task needs reference to the page behind it, or takes more than a minute |
| Inspect or edit one item while keeping the list in view | **Side panel / drawer** | The form is long or multi-step |
| Long or multi-step task, or content people will link to | **Full page** | It's a quick one-field edit |
| Quick edit of a single value | **Inline edit** | Changes need review or have side effects |
| Contextual actions or info for one element | **Popover / menu** | Content is essential (it can be missed) |
| Short non-blocking confirmation of something that happened | **Toast** | Action is required, or the message must not be missed |
| Persistent condition affecting the page (offline, trial ending) | **Banner** | It's about a single item |

Never stack modals. If a modal needs a modal, the first one should have been a page.

## Choosing a navigation pattern

- **Top bar or sidebar** for primary app sections. Sidebar scales to more sections (roughly 6+) and supports nesting; top bar suits fewer sections and content-heavy pages.
- **Bottom tab bar** on mobile for 3 to 5 top-level destinations.
- **Tabs** switch between views of the same object. Not for steps in a process.
- **Segmented control** switches a small number of modes or filters within one view.
- **Stepper** for a linear process where order matters and people benefit from seeing progress.
- **Command palette** as an accelerator for keyboard-heavy, frequent users, in addition to (never instead of) visible navigation.

## Displaying data

| Content | Use |
|---|---|
| Many records compared across the same attributes | **Table**: sortable headers, right-aligned numbers, tabular figures, sticky header, row actions on hover plus a visible menu |
| Records with one dominant visual (media, products) | **Grid of cards** |
| Records scanned by one main attribute with light metadata | **List** |
| A single trend, comparison, or distribution | **Chart**, with the takeaway in the title ("Signups up 12% this week") |
| One number that answers the question | **Large figure** with its comparison (vs last period, vs target). A number without context means nothing |

Tables on small screens: keep the identifying column fixed and let the rest scroll horizontally, or collapse to a stacked list showing the 2 to 3 attributes people actually need. Don't just shrink the text.

## Layout mechanics

- Build on a consistent grid or column system; align edges deliberately. Misalignments of a few pixels read as carelessness.
- **Content width:** prose about 45 to 75 characters; forms usually one column, 400 to 600px wide; dashboards use the full width but group related items.
- **Responsive means re-composing**, not shrinking: sidebars collapse, tables restack, multi-column becomes single-column, secondary content moves below or behind disclosure.
- Use container queries for components that appear in different-width slots; use media queries for page-level layout.
- Reserve space for content that loads late (images, async data, ads) so the page doesn't jump.

## Hierarchy check

For any screen, list its elements and label each P (primary), S (secondary), or T (tertiary). Expect roughly one P per region, a few S, and everything else T. If the visual weight doesn't match the labels, change the visual weight, not the labels.
