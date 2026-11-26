# Coding and agent prompts

Coding prompts fail differently from general prompts. The model usually understands the request perfectly and still produces something unusable, because it guessed wrong about the environment it was writing into. Most of the work here is supplying facts, not sharpening language.

## Extra diagnostic questions

Beyond the general checklist, probe for:

- **Language, version, runtime.** "Python" and "Python 3.12 with strict mypy" produce very different code.
- **Existing conventions.** Which libraries are already in use, what the error-handling style is, whether the codebase prefers classes or functions. A model with no signal will pick the most popular option on the internet, which is often not the one in this repo.
- **Where the code goes.** New file, existing file, a specific function? A prompt that says "add validation" without saying where forces the model to invent a structure the user then has to reconcile.
- **What must not change.** Public interfaces, database schemas, and function signatures other code depends on. Say this explicitly; the model cannot see the callers.
- **Definition of done.** Tests pass? A specific behavior works? Just compiles? This is the criterion the model optimizes toward, so leaving it implicit means it picks its own.
- **Scope discipline.** Whether the model should refactor adjacent code it thinks is bad, or leave it alone. Unrequested refactors are the most common complaint about AI-written diffs.

## Rewrite patterns that work

**Paste the real code, not a description of it.** A description is a lossy compression the model then has to decompress and will get wrong. If the relevant function is 40 lines, include the 40 lines.

**State the error verbatim.** Full stack trace, exact message. Paraphrased errors send the model after the wrong bug.

**Name the constraint, not the taste.** "Use the existing `db.query()` helper rather than raw SQL" is actionable. "Write clean code" is not.

**Ask for a plan first on anything non-trivial.** For a multi-file change, "outline the approach and which files you'll touch before writing code" catches wrong assumptions at a point where correcting them is cheap. For a one-function change it's ceremony.

**Split anything too large to review in one sitting.** The bottleneck in AI-assisted coding is verification, not generation — the model produces diffs faster than anyone can read them. A prompt that requests more change than the user will actually review is a prompt that produces unreviewed code. If the ask spans many files, rewrite it as a sequence of steps with a checkpoint after each.

**Give the model a way to check itself.** "Run the tests and iterate until they pass, then show me the output" converts a session the user has to babysit into one they can walk away from. Ask for evidence — the command and its result, the failing-then-passing test — rather than an assertion that it worked. Any prompt that produces verifiable output should say how to verify it.

**Specify test expectations up front.** Whether tests are wanted, which framework, and whether they should cover edge cases or just the happy path. Retrofitting this request costs a whole second turn.

## Agent and system prompts

When the prompt being optimized is a system prompt for an agent or a skill rather than a one-shot request, the priorities shift:

- **Explain why, not just what.** Rules the model understands the purpose of generalize to situations the author didn't anticipate. Rules stated as bare commands don't. A prompt full of capitalized MUSTs is usually a sign the author was fighting a symptom rather than explaining a goal.
- **Describe when each tool is the right choice**, not just that it exists. Tool misuse is nearly always a selection problem, not a mechanics problem.
- **Give decision criteria for the branches**, so the agent can tell which situation it's in.
- **Watch for over-specification.** Enumerating every case makes an agent brittle in the cases you missed. Prefer a stated principle plus two or three illustrative examples over an exhaustive list.
- **Cut instructions that restate default behavior.** "Be helpful and accurate" costs tokens and changes nothing.

## Common failure signatures

| The user says | Usually missing |
|---|---|
| "It rewrote code I didn't ask it to touch" | Explicit scope boundary |
| "It invented an API that doesn't exist" | Real signatures or docs pasted in |
| "It ignored our conventions" | Example of existing code in the same style |
| "It stopped halfway" | Task too large; split it, or ask for a plan first |
| "It keeps making the same mistake" | The correction lives in chat history, not in the prompt |
| "The output format keeps drifting" | A concrete example of the desired output |
| "It claimed it worked and it didn't" | A verification step the model must actually run |

## Correcting in circles

The most common expensive failure isn't a bad prompt — it's a good prompt being patched to death. The user corrects, the model half-fixes, the user corrects again, and the session fills with failed approaches that now compete for attention with the actual instruction.

The rule worth transmitting: **after two failed corrections, stop correcting.** Clear the session and write a fresh prompt incorporating what the failures taught you. This feels like losing progress and is almost always faster, because a clean context with a good prompt beats a polluted context with a perfect one.

When a user arrives mid-spiral, this is usually the entire answer. Ask what they've already tried, fold those corrections into the initial prompt as explicit constraints, and hand it back as a fresh start rather than another patch.
