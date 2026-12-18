# ak-claude-kit

Shared Claude instructions (`CLAUDE.md`) and skills.

## Contents

| Path | What it is |
|---|---|
| `CLAUDE.md` | Global behavioral guidelines for Claude |
| `CHANGELOG.md` | What changed in each plugin version |
| `skills/prompt-optimizer` | Rewrites a rough prompt so it works on the first try |
| `skills/pending-work-sweep` | Sweeps issues, PRs, branches, worktrees, CI, production drift and todos for pending work, then works or ships it |
| `skills/todo-keeper` | Keeps Todoist as the single to-do list across projects |
| `skills/wiki-capture` | Appends durable facts to a personal OpenWiki |
| `skills/wiki-maintain` | Monthly maintenance cycle for that wiki |
| `skills/linkedin-post` | Plans, reviews and drafts a LinkedIn post or carousel, unpublished |

Some skills assume a particular setup. Adjust before use:
- `wiki-capture` and `wiki-maintain`: add a line `Wiki: <path to your OpenWiki repo>` to your CLAUDE.md (Claude Code) and to your profile preferences (chat, Cowork).
- `todo-keeper`: describes one Todoist layout (projects, stream labels, board columns). Change it to match yours.

## Install

### Claude Code

Install the skills as a plugin from this repo's marketplace:

```
/plugin install ak-kit --marketplace <owner>/ak-claude-kit
```

Or copy the CLAUDE.md to your user config, and each skill folder to your skills folder:

```powershell
Copy-Item CLAUDE.md "$HOME\.claude\CLAUDE.md"
Copy-Item -Recurse skills\* "$HOME\.claude\skills\"
```

On macOS or Linux:

```sh
cp CLAUDE.md ~/.claude/CLAUDE.md
cp -r skills/* ~/.claude/skills/
```

Copying CLAUDE.md overwrites your existing one. Merge by hand if you already have one.

### Claude.ai / desktop app

Add the marketplace under Customize > Plugins > Add > Add marketplace (`<owner>/ak-claude-kit`, the GitHub owner/repo you cloned) and turn on `ak-kit`. Or zip a skill folder (the folder itself, with `SKILL.md` at its root) and upload it under Settings > Capabilities > Skills. Paste CLAUDE.md content into your profile preferences or a project's instructions.

## Contributing

Each skill is a folder with a `SKILL.md` that has `name` and `description` frontmatter. Add a row to the table above when you add one.

### Versioning

The plugin follows [Semantic Versioning](https://semver.org). The version lives only in `.claude-plugin/plugin.json`, never in `marketplace.json`. Installed copies update only when that number changes, so a change pushed without a bump never reaches anyone.

| Bump | When |
|---|---|
| Major (`2.0.0`) | A skill is removed or renamed, or its setup changes in a way users must act on (for example a new required line in CLAUDE.md). |
| Minor (`1.2.0`) | A new skill, or a skill gains new behaviour. |
| Patch (`1.1.1`) | Wording, fixes and clarifications that don't change what a skill does. |

To release a change to a skill or to `plugin.json`:
1. Raise `version` in `.claude-plugin/plugin.json`.
2. Move the notes under `## [Unreleased]` in `CHANGELOG.md` to a new `## [x.y.z] - YYYY-MM-DD` section, and update the compare links at the bottom.
3. Commit and open a PR. `scripts/check-version.sh` runs in the pre-commit hook and in CI, and fails if the version isn't higher or has no changelog section.
4. Merge to `main`. CI tags the commit `ak-kit--v<version>` with `claude plugin tag` and publishes a GitHub release with that version's notes.

Users get the update when they refresh the marketplace, or automatically if they turned on auto-update in `/plugin`.

### Leak guard

A pre-commit hook refuses any commit that adds a term from `.githooks/blocklist.local` (names, emails, local paths). The list is gitignored, so it stays on your machine. After cloning:

```sh
git config core.hooksPath .githooks
```

Then create `.githooks/blocklist.local` with one term per line. The hook refuses to commit until the file exists.
