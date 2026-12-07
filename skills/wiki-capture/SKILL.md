---
name: wiki-capture
description: "Append a durable fact about the user to their personal wiki (path from the `Wiki:` line in their instructions). Use at the end of a session that produced a decision, a stated preference, a hard-won constraint, a project state change, or a parked question."
---

# Capturing to the personal wiki

The user keeps a personal wiki (OpenWiki, code mode).
The wiki's path is the `Wiki:` line in the user's instructions (CLAUDE.md in Claude Code,
profile preferences in chat and Cowork). If there is none, ask for the path once.
`<wiki-folder>` below is that path's last folder name. In Claude Code, run in the path itself,
not under `$HOME/mnt`.
`captures/` is its append-only source of truth; `openwiki/` is generated from it and must
never be hand-edited.

## When to capture

At the end of a session, ask: will this still matter in six months?

Capture-worthy:

- a **decision** and the reasoning behind it
- a **preference** stated out loud ("always X, never Y")
- a **constraint** discovered the hard way
- a project's **state change** — started, shipped, abandoned, blocked
- an **open question** parked for later

Not capture-worthy: what a command printed, a path, a bug fixed and forgotten,
"we discussed X", anything the next session could rediscover in seconds. Most sessions
produce nothing durable, and writing nothing is the correct outcome — never pad the log
to feel productive.

Two or three notes is a normal capture. Eight is the hard ceiling.

## How to capture

The folder must be connected to the session. It mounts at `$HOME/mnt/<wiki-folder>`:

```sh
cd $HOME/mnt/<wiki-folder> && node scripts/capture.mjs \
  -s cowork -t "<short topic>" \
  -n "<one durable fact, one line>" \
  -n "<another>"
```

Run it with `device_bash`, not the container shell — the repo lives on the user's machine.

The script appends to `captures/YYYY/MM/YYYY-MM-DD.md`, skips notes already logged that
day, refuses notes over 300 characters, and refuses anything that looks like a
credential. Add `--dry-run` to preview.

If the folder is not connected, say so and offer the exact command for the user to run — do
not write the capture anywhere else.

## Writing the notes

- Third person, present tense, plain. "Decided X because Y" beats "We had a discussion
  about X and eventually landed on..."
- Include the *why*. A decision without its reasoning is nearly worthless a year later.
- One fact per note. Do not chain three facts into one line with semicolons.
- Date-stamp anything that will expire ("as of Sept 2026, ...").
- Corrections are new captures, not edits: `captures/` is append-only, and the wiki is
  instructed to let the later date win.

## Reading before answering

When a question turns on context about the user — their projects, preferences, decisions or
open loops — read `openwiki/index.md` first, then the specific page. Go to `captures/`
only when the wiki is missing the detail, stale, or contradicted.