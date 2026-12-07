---
name: "wiki-maintain"
description: "Run the monthly maintenance cycle on the user's personal wiki (path from the `Wiki:` line in their instructions) — harvest new facts into captures, audit the generated wiki for contradicted and expired pages, keep the repo clean. Use when asked to maintain, refresh, or update the wiki."
---

# Maintaining the personal wiki

The wiki is mounted at `$HOME/mnt/<wiki-folder>`.
The wiki's path is the `Wiki:` line in the user's instructions (CLAUDE.md in Claude Code,
profile preferences in chat and Cowork). If there is none, ask for the path once.
`<wiki-folder>` below is that path's last folder name. In Claude Code, run in the path itself,
not under `$HOME/mnt`.
Run everything with `device_bash` — the repo is on the user's machine, not in the container.

Its shape: `captures/` (append-only source of truth) + `sources/` → `openwiki/`
(generated, Grounded Claims, never hand-edited). It is an OpenWiki **code-mode** wiki,
because host-driven runs need no API key. `scripts/capture.mjs` is the only write path
into `captures/`.

**What this session cannot do:** regenerate `openwiki/`. That needs Claude Code with the
OpenWiki MCP integration. Everything else is here. End by handing the user the regen step —
`/wiki-maintain` in the repo, which carries the same checklist for the Claude Code half.

## 1. Hygiene first

```sh
cd $HOME/mnt/<wiki-folder>
ls .git/*.lock 2>/dev/null && rm -f .git/*.lock   # stale locks silently block every commit
find .git/objects -name 'tmp_obj_*' -delete
git status --short
git log --oneline | head -3
cat openwiki/.last-update.json
```

A stale `index.lock` or `HEAD.lock` is the failure mode this repo actually hits: commits
fail, work piles up untracked for weeks, and nothing announces it. Check every time.

If deletes fail with "Operation not permitted", call `device_request_delete_permission`
on the repo root once.

## 2. Harvest what's new

Compare the newest captures against what Claude's memory store now holds
(`memory_list`, then read the files whose dates moved since the last capture). The gap
between them is the harvest: facts other surfaces learned that never reached the repo.

The bar, unchanged from `captures/README.md` — will it matter in six months?

- a **decision** and its reasoning
- a **preference** stated out loud
- a **constraint** found the hard way
- a project **state change**
- an **open question** parked

Write them grouped by topic, one call per topic:

```sh
cd $HOME/mnt/<wiki-folder> && node scripts/capture.mjs -s cowork -t "<topic>" \
  -n "<fact>" -n "<fact>"
```

The script dedupes against the same day, caps notes at 300 characters and eight per call,
and refuses credentials. A month with nothing durable in it writes nothing.

Include the *why*, not just the what — a decision without its reasoning is nearly
worthless a year later. Where a new fact overturns an old one, say so explicitly in the
note ("supersedes the June position that..."), because that is what lets the audit in
phase 3 find it.

## 3. Audit the generated wiki

Read `openwiki/` against `captures/` and report four short lists:

1. **CONTRADICTED** — a page asserts something a later capture overturns. Name page,
   claim, and superseding capture. Highest value: a wiki confidently stating a dead fact
   is worse than one that says nothing. Pages tagged `dated` or written as status
   records go stale fastest.
2. **EXPIRED** — facts whose date makes them doubtful now.
3. **UNCAPTURED** — new `sources/` files or captures no page covers yet.
4. **THIN** — areas with almost nothing, ranked by how much they'd change an agent's
   advice on the user's live work.

## 4. Commit and hand off

```sh
git add -A && git commit -q -m "<what this maintenance run captured>"
rm -f .git/*.lock
```

Commit the user's uncommitted work as its own commit, separate from captures written this run —
don't sweep weeks of their work under a maintenance message.

Then tell the user, in this order: what was captured, what the audit found (contradicted
first), and that the regen runs in Claude Code via `/wiki-maintain`.

## Judgement

- **Don't pad.** A quiet month is a real outcome. Inventing captures to look busy poisons
  the source of truth.
- **Never hand-edit `openwiki/`.** It desynchronizes the claim sidecars. Fix the capture
  and let the regen do its job.
- **Captures are append-only.** Corrections are new captures that say what they supersede.
- **Flag before filing, for anything they may not want synthesized into a wiki page** —
  health detail, family specifics, other people named in a way that reads as a dossier.
  Capture it if it's load-bearing, say plainly that you did, and let them prune before the
  regen cites it.