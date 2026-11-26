# Compression

Token optimization is not the same as making the prompt shorter. A prompt can lose half its words and get *better*, or lose one clause and become useless. The distinction is whether the removed text was carrying information the model couldn't otherwise obtain.

The test for any candidate cut: **would any plausible model output change if this were deleted?** If no, it was decoration.

## Safe to cut

**Politeness and framing.** "I was hoping you could help me with something — if it's not too much trouble, could you please..." → the request itself. Courtesy is for humans; it costs tokens and buys nothing here.

**Restated instructions.** People often say the same thing three ways out of anxiety that the model won't listen. Repetition doesn't increase compliance meaningfully, and it dilutes the surrounding instructions. Keep the clearest phrasing, delete the others.

**Hedges and softeners.** "maybe", "I think", "sort of", "if possible" make requirements look optional. If it's a requirement, state it flatly. If it's genuinely optional, say "optional" once.

**Scripted thinking.** "Think step by step", "first analyze, then plan, then answer", "take your time and think carefully" — models with adaptive thinking already scale reasoning to task difficulty, so these instructions cost tokens and can actively constrain the model to a worse approach than it would have chosen. Cut them. If a task genuinely warrants more deliberation, one high-level line ("think thoroughly about the trade-offs first") does the job. The exception is when the user wants the reasoning *visible in the output* — that's a formatting requirement, and should be phrased as one.

**Role-play preambles that don't constrain anything.** "You are a world-class expert senior principal engineer with 20 years of experience" mostly doesn't earn its tokens. A role that carries real constraints — "you are reviewing this as the on-call engineer, so prioritize what could page someone tonight" — does, because it tells the model what to prioritize.

**Redundant negatives.** Listing ten things not to do, when one positive specification of what to do covers all ten.

**Filler scaffolding.** Headers, bullets, and XML tags on a prompt too short to need navigation. Structure helps a 600-word prompt and clutters a 40-word one.

**Boilerplate the model already does.** "Make sure the code is correct and free of bugs." Yes.

## Never cut

- **Domain nouns and proper names** — library names, filenames, table names, the actual company. These are irreplaceable context.
- **Numbers and thresholds** — lengths, limits, versions, dates.
- **Success criteria** — the thing that defines a good output.
- **Examples of desired output**, when format matters. These are token-expensive and usually the best value in the whole prompt.
- **Explicit prohibitions with real consequences** — "don't modify the migrations directory."
- **The "why"**, in agent and system prompts. Understanding the purpose is what lets a model handle cases the author didn't enumerate. Cutting rationale from a system prompt to save tokens is usually a bad trade.

## Rewrites, not just deletions

Some savings come from saying the same thing more compactly:

| Verbose | Compact |
|---|---|
| "Please make sure that the output that you produce is formatted as a JSON object" | "Return JSON." |
| "It would be great if you could keep it relatively brief, maybe around 3 paragraphs or so" | "3 paragraphs." |
| "I want you to look at the following code and identify any issues you see" | "Review this code for issues:" |
| "The tone should be professional but not overly formal or stiff" | "Tone: professional, conversational." |

Prose describing a constraint is nearly always longer than the constraint stated directly. Look for sentences that could be a label and a value.

## Reporting

Give an approximate before/after count — roughly 0.75 words per token for English — and call it approximate. If you kept something expensive on purpose (an example, a pasted file), say so in one line: "kept the sample output at ~180 tokens; format consistency depends on it." That turns an invisible judgment call into one the user can overrule.
