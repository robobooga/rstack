---
name: rule-two-strikes
description: "Apply when two fixes that rest on the same premise have failed the same check. Write the premise down and test it before writing a third fix."
disable-model-invocation: true
---

# Two strikes

## The rule

Two failed fixes on one premise make the premise the suspect, not the fixes. Write it down in one sentence and test it directly before any third fix.

## When it applies

Two attempts at the same gate (a verify command, a reproduction, a test) have failed, and both assumed the same thing about the system.

## Bad

```python
# attempt 1 was timeout(10). Attempt 2, same premise ("the request is slow"), bigger number:
@pytest.mark.timeout(30)
@flaky(max_runs=3)
def test_jobs_load(client): assert client.get("/jobs").json()["done"]
# attempt 3 would add a sleep. Nobody has checked that the request is slow.
```

## Good

```python
# premise: "the request is slow". Test it:
start = time.monotonic(); client.get("/jobs"); print(time.monotonic() - start)  # 0.04
```

The request takes 40 ms, so the premise is false. The test waits on an event that is never emitted, and that is what gets fixed.

## Gate

Before a third attempt, the decision log has a `premise` row: the premise in one sentence, the command that tested it, and whether it held. No row, no third fix.
