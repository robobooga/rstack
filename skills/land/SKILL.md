---
name: land
description: Merge a finished rstack branch back into the default branch in your own projects — rebase onto the latest default branch, re-run verify, fast-forward merge, delete the branch, and confirm the plan is up to date. Does not push unless asked. Use when the user says "land it", "merge it to main", "merge this branch back", or after /rstack:next finishes an item they're happy with.
---

# rstack land

Land one branch onto the default branch, keeping history linear and main always green. `rstack:fleet` lands each of its branches with steps 2–4 of this skill, so a change here changes both.

## 1. Check it's landable

Read the `<!-- rstack:map -->` block from `CLAUDE.md` (or `CLAUDE.local.md`) for the default branch and verify commands.

- **Foreign mode** → stop. Someone else's repo takes changes through their process: tell the user to push the branch and open a PR.
- **On the default branch** → stop and ask which branch to land.
- **Dirty working tree** → stop and ask. Never stash or discard changes.

## 2. Rebase

1. If the default branch tracks a remote: `git fetch`, then update the local default branch with `git pull --ff-only` (checked out on it, or `git fetch origin <main>:<main>`).
2. `git rebase <main>` on the branch.
3. Resolve conflicts:
   - **Plan**: keep both sides' ticks and both sides' Follow-ups. If both sides minted the same ID or number for a new row, renumber the later one.
   - **Rows both sides added** to docs (decisions, tables, lists): keep both, in a sensible order.
   - **Code**: resolve when the intent of both sides is clear. If it isn't, `git rebase --abort` and report the conflicting files. Don't guess.

## 3. Re-verify

Run every verify command from the map on the rebased branch. All must pass. A failure here means the branch and main interact badly: fix the root cause on the branch, commit it with `rstack:commit` (usually `fix(<component>): …`), and re-verify. A fix of more than a few lines gets `rstack:crossfire` before merging. If the fix isn't small and obvious, stop and report.

`verify: none` → land it, but say it landed unverified.

## 4. Merge

```
git checkout <main>
git merge --ff-only <branch>
```

Use `--squash` or a merge commit only if the user asks or the map's conventions say so.

## 5. Clean up

- `git branch -d <branch>` (lowercase `-d`: refuses if anything is unmerged).
- Confirm on main that the plan item is ticked and the follow-ups are present. If the branch somehow missed them, fix that on main in a small commit.

## 6. Report and stop

```
✓ Landed <branch> → <main>  (<n> commits, fast-forward)
Verify:  <command> ✓ …
main is <n> commits ahead of origin/<main>
Next up: <next unchecked plan item>
```

**Do not push.** Pushing is the user's call — offer it in one line.
