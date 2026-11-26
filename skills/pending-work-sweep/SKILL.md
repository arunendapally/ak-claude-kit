---
name: "pending-work-sweep"
description: "Use when the user says check, review, or complete pending work: sweeps GitHub issues/PRs, branches, worktrees, todo lists, specs, feedback.md, MCP tool feedback, and other Claude sessions."
---

# Pending work sweep

Works in both Claude chat and Claude Code. Skip any source the current surface can't reach, and list skipped sources in one line at the end. Don't guess what they contain.

## Mode
- **check**: build the inventory only. Change nothing.
- **complete**: build the inventory, then work through it. Act on reversible items. Ask before anything irreversible: push, merge, close an issue/PR, delete a branch or worktree, send a message.

## Scope
- **repo** (default in Claude Code when the working directory is a git repo): only this repo. Get `owner/name` from `gh repo view --json nameWithOwner` (fall back to `git remote get-url origin`).
- **all** (default in chat, or when the user says "all" / "everything"): every source across every repo.
- The user can name a different repo or project, e.g. "check pending work for portfolio-copilot".

In repo scope, filter every source to that repo:
- GitHub: add `--repo owner/name` to each `gh` command.
- Local git, specs, feedback.md, TODO.md: this repo and its worktrees only.
- Todoist: tasks whose project, label or text matches the repo name (e.g. label `ai-sdlc` for my-sdlc-repo). Skip everything else.
- MCP feedback: only the MCP that belongs to this repo (e.g. Fitness Companion for the fitness app). Otherwise skip it.
- Claude Code sessions: only `~/.claude/projects/<this repo's encoded path>/`. Skip claude.ai chats unless their text names the repo.

State the mode and scope in one line, then start.

## Sources (in this order)
1. **GitHub**: `gh issue list --assignee @me`, `gh pr list --author @me`, `gh search prs --review-requested=@me --state=open`, and PRs with failing checks or unresolved review comments.
2. **Local git** (per repo): `git branch --no-merged main`, branches ahead of their remote (unpushed), `git worktree list`, `git stash list`, uncommitted changes.
3. **Todo lists**: Todoist (open tasks for the project), plus any TODO.md or task-list files in the repo.
4. **Specs**: spec folders (e.g. `specs/*/tasks.md`) with unchecked `- [ ]` items or a status other than done.
5. **feedback.md**: any `feedback.md` in the repo(s) with unaddressed entries.
6. **Feedback in MCP tools**: for each connected MCP that exposes feedback or comments (e.g. Fitness Companion `list_feedback`, artifact `read_comments`), pull the open items.
7. **Other Claude sessions**:
   - Chat: `recent_chats` (last ~14 days) plus `conversation_search` for "TODO", "next step", "follow up", "pending". Read only the hits that look unfinished.
   - Claude Code: recent session transcripts under `~/.claude/projects/` for the repo, and `~/.claude/todos/` for unfinished todo items.
   - Pinned Code-tab sessions (Claude Code desktop only): `list_sessions` and read `pinned`. A pinned session is done when its PR is merged or closed, it has no uncommitted or unpushed work, and no linked session is still running. Unpin done ones with `set_pinned false` (reversible, so complete mode does it without asking; check mode only lists them). Leave the rest pinned and say what is holding each.

## Output
One table grouped by source: item | where (link/path) | status | proposed next action | reversible? (Y/N).
Merge duplicates that show up in more than one source into one row.

## Complete mode
1. Work the reversible items first, highest value first.
2. Collect the irreversible ones into a single question at the end. Don't ask item by item.
3. Check each finished item: tests pass, the spec box is ticked, the feedback entry is marked addressed.

### Spin off sessions (Claude Code desktop, when `start_session` is available)
1. Rank the actionable items: daily-use breakage first, then near-done work (one step from a PR), then new features. Items that need the user (reviews, design choices, hand checks, secrets) never get a session; they go in the waiting list.
2. Start at most 3 sessions at a time, one per independent task, highest priority first (`initiation` "user_asked", `context` "fresh", `cwd` the repo). Give each its own worktree cut from main, except work that already has a worktree: point that session at it. Two sessions never touch the same files. Each brief names the files, what done looks like (tests pass, PR raised, never merge), and what neighbouring sessions are doing.
3. Name each session so the sidebar alone says what it is: `title` "<repo>: <task in a few words>" (e.g. "fitness: skip cascade + correct lifestyle logs"), `name` a matching slug (e.g. `fitness-feedback-fixes`). Never a generic title like "Pending work" or "Fix bugs".
4. Pin each session right after it starts (`set_pinned true`). Unpin it when it is done: its PR is merged or closed, it has no uncommitted or unpushed work, and it is not waiting on the user. A session that only raised a PR stays pinned until that PR is merged or closed.
5. When a session ends its turn, check its result before calling it done. If it is waiting on the user, say so in one line. Start the next-ranked task only when a slot frees, so no more than 3 run at once.
6. Branch/worktree cleanup when the user delegates it ("you decide"): delete only local branches whose PR is MERGED and whose worktree is clean. Keep open, closed-unmerged, no-PR and dirty ones, and never delete remote branches.

## Close the loop
Whatever is still open after the sweep goes to Todoist through the todo-keeper skill. Check for duplicates first, use one subtask per step, and create labels as needed. Finish with one line saying what was done, what was added to Todoist, and what's waiting on the user.