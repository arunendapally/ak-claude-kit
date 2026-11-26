---
name: "todo-keeper"
description: "Keep the user's Todoist as the single to-do list for every project: capture action items, resume work from tasks, update status, run weekly reviews. Use whenever a to-do, follow-up or 'resume' comes up, and at the end of every working session to close the loop."
---

# Todo Keeper

Todoist, through the Todoist connector, is the one place for every action item: any project, any surface (chat, Cowork, Claude Code). Nothing that needs doing lives only in a chat.

## Structure (don't change it without asking the user)

- **Projects:** `Personal` (home and family) and `Work`. Create no other projects unless the user asks (the free plan allows 5).
- **Labels = streams:** `portfolio`, `plugin`, `fitness-app`, and more as needed. Give each task exactly one stream label. Check `find-labels` first and reuse an existing label. If none fits, create a new stream label (short, lowercase, kebab-case) without asking, and mention it in the one-line summary.
- **Board columns (sections):** Backlog → Next → In progress → Waiting. Keep In progress to 3 or fewer per project. Completing a task means Done.
- **Priority = Eisenhower quadrant:**
  - P1 Do: urgent and important, at most 3 a day
  - P2 Schedule: important; it must have a date
  - P3 Delegate: Claude or someone else can do it; say who in the description
  - P4 Later: not yet triaged
- **Saved filter `Eisenhower Matrix`** (`#Personal | #Work`, board grouped by priority). All 3 free filter slots are in use, so don't add filters.

## Task anatomy

The title starts with a verb and is specific. The description opens with:

```
**Next step:** one concrete action
**Pick up from:** file and section, link, or what to tell Claude
**Done when:** the finish line
```

Then any context. Waiting tasks start with `**Waiting on:** …`. Set a due date when the task is time-bound; add a time (which triggers a reminder) only when the timing really matters. Keep confidential company details out of Work tasks.

## Capture: whenever an action item comes up

1. Search for an existing task first (`find-tasks` with searchText or the stream label). Update it rather than creating a duplicate.
2. Create the task with a project, one stream label, a section (Next by default; Waiting if it's blocked), a priority quadrant and a due date if it has one.
3. Tell the user in one line what you added and where.

## Close the loop: at the end of every working session

The user shouldn't have to ask. Before giving the final answer of any session that produced decisions, open questions or follow-ups, and without waiting to be asked:

1. Scan the session for:
   - open questions left for the user
   - decisions they still have to make
   - next steps someone has to do
   - things you or the user promised to do later
   - issues or PRs that were opened
2. Check Todoist for existing tasks that already cover each one (`find-tasks` by stream label and keywords). Update or comment on those rather than adding duplicates.
3. Add whatever is left as tasks, following Capture and Task anatomy. A multi-step follow-up gets one subtask per step.
4. End your reply with one line on what you added, or say that nothing needed recording.

Skip this only for quick Q&A with no action items.

## Resume: "resume from my to-do list", "what's next", "what's pending"

1. Pull the tasks for the stream or project the user names, or for everything if they don't, in this order: In progress → Waiting → overdue and today's P1 → Next.
2. Brief the user in at most 5 lines: what's in progress (with its last comment), what's waiting and on whom, and the top 3 next.
3. Take the top item, or ask which one if it's unclear. Move it to In progress, read its **Pick up from** and continue the work.

## While working and at the end of a session

- Move a task between columns only when its status changes (to move it, send `sectionId` to `update-tasks`; never resend fields that haven't changed).
- Use `reschedule-tasks` to change dates, never `update-tasks`.
- At milestones, add a dated comment with `add-comments`, e.g. "2 Oct: basket built in Kite; waiting on the user to execute".
- Before ending a session, for every task you touched:
  - update its Next step or add a comment
  - complete it if it's finished
  - turn any loose ends into new tasks

## Weekly review: "weekly review"

- P4: delete each task or promote it, with the user's OK for deletes.
- P2 tasks without a date: give each one a date.
- Waiting: chase each blocker or unblock it.
- In progress over 3: move the extras back to Next.
- Summarise what got done this week (`find-activity`, completed, initiator = the user).

## Rules

- Never let an action item stay only in chat.
- Ask before deleting tasks, or creating projects or filters. New stream labels don't need asking.
- Any order or money movement a task mentions still needs the user's explicit confirmation at the time it's done.