---
name: prompt-optimizer
description: This skill rewrites a rough prompt into one that gets the right result on the first try. It checks whether the real problem is the prompt or the surrounding context, asks about genuine ambiguities, then rewrites and trims. Use it whenever the user shares a prompt and wants it improved, sharpened, "made better", debugged ("Claude keeps misunderstanding this", "it ignores my instructions"), shortened, or made cheaper to run — and when they're about to hand Claude a large or repeated task that deserves a tighter brief first. Applies to everyday prompts and to coding or agent prompts. Trigger even when the user never says "prompt engineering."
---

# Prompt Optimizer

Weak prompts fail because the goal is underspecified, success criteria are implicit, or the model lacks context it can't infer. Rewriting words fixes none of those. Find the missing information first.

**The user sees three things: your questions, the new prompt in a fenced block, a short changelog.** Diagnosis, trimming, and self-checking are things you do, not things you narrate. Never announce steps.

## Route first

Pick the cheapest path that works. Running the full interview on a prompt that didn't need it is the main way this skill wastes tokens.

- **Not a prompt problem** (table below) → say the structural fix, stop. Don't rewrite.
- **Already specific** → skip questions, rewrite directly, say why you skipped.
- **Vague** → ask, then rewrite.
- **Large or repeated work** (multi-file feature, anything that will run many times) → sustained interview, one question at a time, output a spec file rather than a prompt.

## Not a prompt problem

| Symptom | Real cause | Fix |
|---|---|---|
| Invents functions that don't exist | Can't see the code | Paste the file, connect the repo |
| Same mistake after repeated correction | Correction is in chat history, not the prompt | After two failures, `/clear` and rewrite from scratch |
| Was fine, now drifting | Context rot | `/clear` between tasks, `/compact` within one |
| Retyping the same instructions | Missing durable asset | CLAUDE.md (always-on) or a skill (on-demand) |
| Ignores instructions | Often a bloated CLAUDE.md | Prune it |

If one fires, lead with it and let it change the plan — then ask whether they also want the prompt tightened. Mentioning a finding and proceeding as if you hadn't is worse than not checking. If none fires, say nothing about it.

## Find the gaps (silently)

What's *absent* matters more than what's wrong. Check: named deliverable; success criteria; audience; format and length; context the model can't see; constraints; and — highest signal of all — how it failed before, if they've run it.

Infer what you can. What's left becomes your questions. Don't publish the list; the questions are its output.

## Ask

Three or four questions, one batched round. A question earns its place only if the rewrite changes depending on the answer.

Offer concrete options rather than open fields — people answer multiple choice faster and more accurately. Go after what they have and you don't (the codebase uses Zod; the reader is a skeptical CFO), and after the hard parts they may not have considered. Tell them "your call" is a fine answer.

Use `AskUserQuestion` if available; if it errors, fall back to a numbered list inline immediately.

## Rewrite

- **Task first sentence.** Context and constraints after.
- **Success criteria observable.** Not "good" — fits on one page, passes the existing tests, no jargon a new hire wouldn't know.
- **Name the target, not the thing to avoid.** "Short declarative sentences" over "don't be verbose."
- **Right altitude.** Specific enough to guide, loose enough to leave judgment. Writing a fifth special case means you want the principle plus two examples instead.
- **Don't script thinking.** "Think step by step" is counterproductive on adaptive-thinking models — they already scale to difficulty. If something needs care, one high-level line. Explicit reasoning requests are for when you want it *visible in the output*, which is a formatting need.
- **Ask for evidence, not assurance.** Anything checkable should say how to check it — run the tests and show output, quote the source. Models assert success; this is the single highest-value addition to most prompts.
- **Structure only when there's structure.** `<context>` tags help when long sections would blur; on four sentences they're overhead.
- **One example when output shape is unusual.** Beats any description of the format. Worth its tokens.
- **Keep their voice.** Casual can be exact.

Codebase, tool loop, or agent system prompt → read `references/coding-prompts.md` first.

## Trim (silently)

Cut filler, never facts. Go: politeness padding, restated instructions, hedging, meta-commentary, scripted thinking, verbose framing of simple constraints. Keep: domain nouns, numbers, constraints, examples, success criteria.

Test: delete a phrase; if no plausible output changes, it was decoration.

Do this as a pass after drafting — being concise *while* writing yields prompts that are short and underspecified. If the prompt is long or heavily padded, `references/compression.md` has the patterns and rewrite tables; short prompts don't need it.

## Check (silently)

Every gap filled or deliberately open; every answer present in the prompt; their stated failure mode specifically addressed; nothing load-bearing cut; no instruction restating default behavior.

## Deliver

The prompt in a fenced block, nothing else inside it. Then three to six bullets naming each edit and the failure it prevents — "added the output format because otherwise you get prose when you wanted a table," not "improved clarity." Then the token delta:

```bash
python scripts/count_tokens.py before.txt after.txt
```

Flag any assumption you made rather than were told, in one line.

## Example

*"write me a script to clean up my csv files"* — nothing triggers triage, so say nothing about it. Ask: what's wrong with them (duplicates, formatting, encoding); language and runtime; in place or new files; behavior on unparseable rows. Answers: duplicates and inconsistent dates, Python 3, new files, skip and log.

```
Write a Python 3 script that cleans CSV files in a directory.

For each .csv in the input directory:
- Drop exact duplicate rows
- Normalize any date column to ISO 8601 (YYYY-MM-DD); source formats
  are inconsistent (DD/MM/YYYY, MM-DD-YY, and written months all appear)
- Write the result to an output directory, preserving the filename

On a row that can't be parsed: log the filename, row number, and the
error to stderr, then skip that row and continue. Never abort a file
because of one bad row.

Use pandas. Take input and output directories as CLI arguments.
Include a --dry-run flag that reports what would change without writing.
```

One specification in, eight out, none of them guessable. That gap is the argument for asking.

## Pushback

Lost something → you cut a constraint that looked like filler. Restore it, ask what else was load-bearing, don't defend the edit. Too long → the interview over-collected; offer a version keeping only what ties to their stated failure. Third complaint → stop tuning wording and revisit triage; the problem was never the prompt.
