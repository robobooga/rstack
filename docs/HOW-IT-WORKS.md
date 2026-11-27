# How it works

## Overview
## Architecture
## Key flows
## Data

- **Decision log** (map key `decisions`): a TSV, one row per checkpoint, `ts, branch, phase, decision, why, evidence, result`. Written by `rstack-next`, read by `rstack-up-to-speed`. Append-only; corrections are new rows starting `corrects row <n>:` (line number, since `ts` has one-second resolution and isn't unique).
## Decisions
<!-- Why things are the way they are. Newest first. -->

- **2026-11-28 · Plugin loads skills from the repo root.** `.claude-plugin/plugin.json` sets `"skills": "./"` instead of moving the skills into `skills/`. That keeps one directory per skill at the root, so `npx skills add` and the plugin install read the same files, and a new skill directory joins the plugin with no manifest edit. `.claude-plugin/marketplace.json` lists the repo itself (`source: "./"`), so the repo is its own marketplace.
- **2026-11-28 · Decision log is opt-in to commit.** `rstack-init` asks per repo (committed `docs/decisions.tsv` or local `.rstack/decisions.tsv`), because a committed trail is public in open-source repos. Foreign repos are always local. Evidence is a pointer with a mechanical check (SHA, path, verify command), so `rstack-next` can confirm each row before committing.
