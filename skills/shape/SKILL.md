---
name: shape
description: "Shape a request before it becomes plan items. Name the problem in the field's own words, make the task deeper rather than bigger, pick an outside check that proves it worked, then rewrite it as items with a done condition. Run by the Plan route of /rstack:go, and by the Feature route when a request is vague, big, or new ground. Also use directly when the user says \"shape this\", \"what is this called\", \"what am I missing\", or \"how would an expert do this\"."
---

# rstack shape

A request arrives in the user's words, sized to what they already know to ask for. Shape it before anything gets built: find what the problem is called, what an expert would do with it, and what outside the conversation would show the result is right. Then rewrite it.

**Deeper, not bigger.** Depth changes how the thing is built and checked, not how much gets built. Anything the passes turn up that adds scope goes under **Later**, not into the rewrite (`rule-smallest-diff`, read `../rule-smallest-diff/SKILL.md` from this skill's base directory).

Read the user's own words, the files and code they point at, and the plan and PRD sections the request touches. Work from those, not from a summary of them.

## 1. Name it

1. **Which problem.** If the request could be more than one problem, list the two or three it could be. Give each the term that names it and the sign that tells it apart from the others. Pick the most likely and say why. If the repo can't tell you, this is the one question to ask the user.
2. **Terms.** Give 5 to 8 terms for that problem, ranked by how much each would change what gets built. For each: the term, its meaning in one plain sentence, the part of the request it names, and what it lets you ask for or check that you couldn't before. Add one real project, paper or system that uses the term that way, with a link, only if you opened the link and it does. Cut any source you can't confirm; the term can stand on its definition.
3. **Neighbors.** One or two other fields that solved the same shape of problem under other names. For each: what carries over, where the analogy breaks, and any term it adds.
4. **Missing.** What the request doesn't mention but should care about: a failure mode, a constraint, a user, a cost.

## 2. Deepen it

Answer four questions about the request as named in step 1:

1. **The expert move.** What would a top professional in this field do here that the request doesn't ask for?
2. **Raw material.** What would they start from instead of what has already been digested? Real data, logs, the spec, the source, a user's actual session, not a summary or a guess.
3. **Methods.** Which specific methods and tools would they use? Name them, not "best practices".
4. **Outside check.** What, other than the agent or the user saying so, would show the result is right? A test against real input, a reference implementation, a measurement, a spec's conformance suite, a run in the real app. This becomes the done condition, so make it something that can be run.

Then sort the open choices:

- **Settle by experiment**: a choice a small prototype or measurement can decide. Don't ask the user. List it with the experiment; the build step runs it and picks from what it observed.
- **For the user**: a product or preference choice no experiment can settle. List it with the options and your recommendation.

## 3. Rewrite

Rewrite the request with the new terms, as one plan item per branch, in build order. Each item is the shape the plan already uses:

```
- [ ] **<Short name>.** <What to build, in the expert terms, starting from the raw material, by the named method>. Experiment: <choice> by <experiment>. Done when: <the outside check, runnable>.
```

Leave out `Experiment:` when there's none. Keep each item to what one branch can build and verify.

Don't write the items into the plan here. Hand them back to whoever called: the Plan route writes them, the Feature route passes the first to `rstack:next`. Run on its own, report and stop.

## Never

- Never pad: a term that doesn't change what gets built is cut, even if it's correct.
- Never cite a source you didn't open, or one that uses the term differently.
- Never ask the user a question an experiment can answer.
- Never let depth smuggle in scope. Bigger ideas go under Later.

## Report

```
Problem:    <the term that names it> (over <the other candidates>, because <sign>)
Terms:      <term> — <meaning> → <what it changes>, …
Neighbors:  <field>: carries <what>, breaks at <where>
Missing:    <what the request didn't mention>
Expert:     <the move> · from <raw material> · by <methods>
Check:      <the outside check>
Items:      <the rewritten items>
Decide:     <choice for the user>: <options>, recommend <one> (or none)
Later:      <scope the passes turned up, not built now> (or none)
```
