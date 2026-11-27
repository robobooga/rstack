---
name: rule-deterministic-first
description: "Apply before adding an LLM call, or any step that classifies, extracts, routes, or judges. Try a rule, lookup, or script first, and use the model only where that baseline measurably fails."
disable-model-invocation: true
---

# Deterministic first

## The rule

Before calling an LLM, try a rule, lookup, regex or script. Use the model only for the cases that baseline measurably gets wrong, and keep the baseline as the score the model has to beat.

## When it applies

Classifying, extracting, routing, validating or matching. Any new call to an LLM or model API. Any skill step that asks the model to judge something a command could decide.

## Bad

```python
def is_invoice(email: Email) -> bool:
    return llm(f"Is this an invoice? yes/no\n{email.body}").strip() == "yes"
```

## Good

```python
INVOICE = re.compile(r"\b(invoice|inv[-#]?\d+|amount due)\b", re.I)

def is_invoice(email: Email) -> bool:
    return bool(INVOICE.search(email.subject + " " + email.body))
```

On the labelled emails in `fixtures/`, the regex scores 0.97. An LLM call is added only for the cases it misses, and only if it beats 0.97 on the same set.

## Gate

Every new LLM call in the diff has its baseline written down beside it: the rule it replaces or backs up, the labelled cases both were scored on, and both scores. No baseline, no LLM call.
