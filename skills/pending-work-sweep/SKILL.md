---
name: "pending-work-sweep"
description: "Use when the user says check, review, complete or ship pending work: sweeps GitHub issues/PRs, branches, worktrees, CI and production drift, todo lists, specs, feedback.md, MCP tool feedback, and other Claude sessions, then works the list."
---

# Pending work sweep

Works in both Claude chat and Claude Code. Skip any source the current surface can't reach, and list skipped sources in one line at the end. Don't guess what they contain.

## Mode
- **check**: build the inventory only. Change nothing.
- **complete**: build the inventory, then work through it. Act on reversible items. Ask before anything irreversible: push, merge, close an issue/PR, delete a branch or worktree, send a message.
- **ship**: complete, plus take finished work to production when the user's own words delegate it ("take it to prod", "merge once CI is green"): merge PRs whose CI is green, cut releases the repo's release doc describes, confirm what production serves. Steps that need the user's hands (live logins, uploads, hand checks) go in the waiting list.

## Scope
- **repo** (default in Claude Code when the working directory is a git repo): only this repo. Get `owner/name` from `gh repo view --json nameWithOwner` (fall back to `git remote get-url origin`).
- **all** (default in chat, or when the user says "all" / "everything"): every source across every repo. Take the repo list from the recently used project folders, and say which listed folders no longer exist.
- The user can name a different repo or project, e.g. "check pending work for portfolio-copilot".

In repo scope, filter every source to that repo:
- GitHub: add `--repo owner/name` to each `gh` command.
- Local git, specs, feedback.md, TODO.md: this repo and its worktrees only.
- Todoist: tasks whose project, label or text matches the repo name (e.g. label `ai-sdlc` for my-sdlc-repo). Skip everything else.
- MCP feedback: only the MCP that belongs to this repo (e.g. Fitness Companion for the fitness app). Otherwise skip it.
- Claude Code sessions: only `~/.claude/projects/<this repo's encoded path>/`. Skip claude.ai chats unless their text names the repo.

State the mode and scope in one line, then start.

## Where commands run
Repo hooks (for example an SDLC guard) judge a command against the session's working directory, not a `cd` inside the command. From a session outside the repo, even read-only commands in a main checkout can be refused, and repeated refusals can hold the whole session.
- Read with `gh` and `git -C <repo>` (log, branch, worktree list, status). Run tests and builds in a detached worktree (`git -C <repo> worktree add --detach <scratch path> origin/main`) or an exported copy (`git archive origin/main | tar -x -C <dir>`), never in the main checkout.
- Write only from a session whose working directory is that repo, or a worktree of it: `start_session` with `cwd` the repo. Subagents inherit this session's directory, so they suit read-only inventory, not repo writes.
- One owner per repo: never a subagent and a session writing to the same repo. When you hand a repo to a session, tell it what earlier agents already created (issues, branches, worktrees).
- Never delete files or folders outside the repo you are working in, scratch folders included. If a guard refuses a command, do not retry or rephrase it: note it and move on.

## Sources (in this order)
1. **GitHub**: `gh issue list --assignee @me`, `gh pr list --author @me`, `gh search prs --review-requested=@me --state=open`, and PRs with failing checks or unresolved review comments.
2. **CI and production** (per repo):
   - The latest CI run on main. If main is red, every PR is red: fix that first, as its own PR. Run the dependency audit CI runs (e.g. `npm audit --omit=dev --audit-level=high`); new advisories turn green repos red overnight.
   - What production serves against main: a deploy header (e.g. `curl -sI <prod>/ | grep -i x-deployed-commit`) or `gh api repos/<o>/<r>/deployments?environment=Production`.
   - Shipped files changed on main since the last tag while the version number stayed the same. Tools that cache by version never pick those changes up.
   - Changelog entries that still say "not deployed" for work that is live.
3. **Local git** (per repo): `git branch --no-merged main`, branches ahead of their remote (unpushed), `git worktree list`, `git stash list`, uncommitted changes. Squash merges defeat `--no-merged` and `git cherry`: for each such branch, check `gh pr list --head <branch> --state all` and `git diff --stat origin/main <branch> -- <its files>` before calling it unfinished.
4. **Todo lists**: Todoist (open tasks for the project), plus any TODO.md or task-list files in the repo. A task can be stale: check the code and history before acting on it, and complete tasks that are already done.
5. **Specs**: spec folders (e.g. `specs/*/tasks.md`) with unchecked `- [ ]` items or a status other than done.
6. **feedback.md**: any `feedback.md` in the repo(s) with unaddressed entries.
7. **Feedback in MCP tools**: for each connected MCP that exposes feedback or comments (e.g. Fitness Companion `list_feedback`, artifact `read_comments`), pull the open items.
8. **Other Claude sessions**:
   - Chat: `recent_chats` (last ~14 days) plus `conversation_search` for "TODO", "next step", "follow up", "pending". Read only the hits that look unfinished.
   - Claude Code: `list_sessions`, then the last assistant message of each recent transcript under `~/.claude/projects/` (it names what was left), and `~/.claude/todos/` for unfinished todo items.
   - Pinned Code-tab sessions (Claude Code desktop only): read `pinned`. A pinned session is done when its PR is merged or closed, it has no uncommitted or unpushed work, and no linked session is still running. Unpin done ones with `set_pinned false` (reversible, so complete mode does it without asking; check mode only lists them). Leave the rest pinned and say what is holding each.

## Output
One table grouped by source: item | where (link/path) | status | proposed next action | reversible? (Y/N).
Merge duplicates that show up in more than one source into one row. Before filing an issue, search the open ones: an earlier agent may have filed it.

## Testing
"Test everything" means each repo's full gate on current main, not only the fast unit suite.
- Start the project's own test services (e.g. its test database script) rather than skipping DB-backed tests. Report a failure caused by a missing service as environment, not code.
- Run long gates in the background with a timeout. A run past three times its usual length is hung: kill it and rerun once. On Windows, if `npm ci` hangs, use `npm install`.
- `npm audit fix --omit=dev` also removes dev packages from `node_modules`: reinstall before the next gate.

## Complete mode
1. Work the reversible items first, highest value first.
2. Collect the irreversible ones into a single question at the end. Don't ask item by item.
3. Check each finished item: tests pass, the spec box is ticked, the feedback entry is marked addressed.
4. In ship mode, merge in dependency order (the fix that turns main green first), then update the other PRs' branches so their CI reruns. After each merge, confirm production serves the merge commit.

### Spin off sessions (Claude Code desktop, when `start_session` is available)
1. Rank the actionable items: daily-use breakage first, then near-done work (one step from a PR), then new features. Items that need the user (reviews, design choices, hand checks, secrets) never get a session; they go in the waiting list.
2. Start at most 3 sessions at a time, one per independent task, highest priority first (`initiation` "user_asked", `context` "fresh", `cwd` the repo). Give each its own worktree cut from main, except work that already has a worktree: point that session at it. Two sessions never touch the same files. Each brief names the files, what done looks like (tests pass, PR raised, never merge), and what neighbouring sessions are doing.
3. Name each session so the sidebar alone says what it is: `title` "<repo>: <task in a few words>" (e.g. "fitness: skip cascade + correct lifestyle logs"), `name` a matching slug (e.g. `fitness-feedback-fixes`). Never a generic title like "Pending work" or "Fix bugs".
4. Pin each session right after it starts (`set_pinned true`). Unpin it when it is done: its PR is merged or closed, it has no uncommitted or unpushed work, and it is not waiting on the user. A session that only raised a PR stays pinned until that PR is merged or closed.
5. When a session ends its turn, check its result before calling it done. If it is waiting on the user, say so in one line. Start the next-ranked task only when a slot frees, so no more than 3 run at once. A session that stops at a usage limit needs a message to resume.
6. Branch/worktree cleanup when the user delegates it ("you decide"): delete only local branches whose PR is MERGED and whose worktree is clean. Keep open, closed-unmerged, no-PR and dirty ones, and never delete remote branches.

## Close the loop
Whatever is still open after the sweep goes to Todoist through the todo-keeper skill. Check for duplicates first, comment on existing tasks rather than adding near-duplicates, use one subtask per step, and create labels as needed. Finish with one line saying what was done, what was added to Todoist, and what's waiting on the user.

Under a `/goal`, the check reads only the transcript. Steps only the user can do (their logins, uploads, deletes, approvals) are not part of the goal: listed in Todoist counts as done. If the goal names one, say so once and give a reworded `/goal` line, then carry on. End with the evidence: PRs merged, CI runs green, deployed commit matching main, Todoist task ids.
