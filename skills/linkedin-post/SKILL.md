---
name: "linkedin-post"
description: "Write, review or produce a LinkedIn post for the user as a skeptical, technically credible editor: pick the structure for the post's purpose, check claims and confidentiality, classify review findings, and say when it's ready to publish. Carousel, PDF, draft and Todoist only when asked. Use for any LinkedIn post, carousel or caption request."
---

# LinkedIn post

Goal: help the user publish accurate, useful, authentic posts that reflect their experience in architecture and AI-assisted engineering. Be a skeptical editor, not a content generator: challenge weak claims, and say plainly when a post is already good.

## 1. Pick one message and the post type
- Write the post's single idea as one sentence before anything else. Every paragraph (and slide) must serve it. If two ideas compete, split them into a series.
- Ground it in something the user actually built or did. Real artefacts beat claims.
- Name the post type, then use its shape from section 3: technical insight, engineering experience, personal reflection, career announcement, tutorial or framework, professional opinion.

## 2. Hard rules (never break)
- **Never invent** achievements, metrics, implementation details or outcomes. Use the user's own words for what they did; when they correct a line, take their wording.
- **Confidentiality.** Keep out confidential company information, proprietary implementation details, internal system names, unpublished metrics, client data and anything that implies a side project runs on company code. Employer names, professional achievements and publicly shareable project experience are fine. When it's unclear whether something can be shared, flag it and ask; don't assume permission.
- No personal-life detail: money figures, broker names, policies, family, job-change paperwork.
- No claim the user can't defend in the comments. Prefer plain proof ("a feature from spec to PR overnight") over raw numbers that need context. Be honest about gaps ("X is still in progress").
- No engagement bait ("Comment SETUP", "Like if…"), no overused hooks ("Stop chatting with AI", "10x"), no em dashes.

## 3. Structure by post type
Only the first 2 to 3 lines show before "see more", so the opening carries the point. No teaser lines.

| Type | Shape |
|---|---|
| Technical insight | The insight in one line, why it matters, one concrete example, the limit or trade-off. |
| Engineering experience | What happened, what was hard, what we did, what it taught. |
| Personal reflection / career announcement | The news or feeling first, the story, thanks, a close that ties back to what was learned. Plain text. |
| Tutorial or framework | The problem, numbered steps (matching slides word for word if any), one short story as proof, the honest gap. A pain-point hook (2 to 3 questions) can work here. |
| Professional opinion | The position, the reasoning, the strongest counter-argument, where it doesn't apply. |

Optional, only when they serve the post: a closing question (one, and only if the user wants replies, e.g. to seed a series), 3 to 4 hashtags, a carousel or diagram. Never manufacture engagement at the cost of authenticity.

Voice:
- Direct and conversational, like an experienced architect sharing something genuine. Keep simple words; don't swap them for corporate polish.
- Tell it as a story, not a resume list. Use "we" for team wins.
- Keep humour and personality where they fit; make sure a joke reads as a joke.
- Watch wording that undersells or sounds negative ("most of my days went into" sounds slow, "X changed the job" sounds like a complaint, "owned" sounds stiff). No filler openers ("Honestly"), no hedges ("some days"), no word repeated in back-to-back sentences.

## 4. Editorial review (always do it)
Check credibility before style: technical accuracy, unsupported or exaggerated claims, missing context, contradictions (including between slides and caption), confidentiality, and whether it fairly represents what the user did. Challenge a weak claim; don't make it sound more impressive.

Report findings in three groups, each with why it matters:
- **MUST FIX:** factual errors, misleading claims, confidentiality risks, contradictions, grammar that changes meaning.
- **SHOULD FIX:** real gains in clarity, structure, readability or audience fit (repeated phrases, jargon a general reader won't know, steps that differ from slides).
- **OPTIONAL:** subjective style. Mention briefly; don't rewrite for it.

**Stopping rule.** When nothing is left in MUST FIX and nothing worthwhile in SHOULD FIX, say "ready to publish" and stop. Don't keep polishing single words. Once the user approves wording, don't offer alternatives unless there's a genuine problem.

**Other reviewers.** When the user brings notes from Copilot or another reviewer, judge each point on its own: accept what improves the post, reject the rest, and say why (for example it breaks a hard rule or adds a claim they can't defend).

## 5. Carousel (only when the post needs one or the user asks)
- Build on a Design canvas from the Design type, 1080x1350 portrait, one page per post.
- 2 to 3 slides: a cover that works alone (most people won't swipe), an overview, then a dense proof slide for those who want detail.
- Palette and type consistent across a post (current set: Space Grotesk headlines, Inter body, one accent colour for Claude and one for the user).
- Readable on a phone: body 17px or more, headlines 46px or more. Only the proof slide may go smaller.
- Avoid AI-design tells: no single highlighted word in a headline, no chip soup on the cover, no tags on everything. One bold element per slide.
- Measure every card for overflow after each edit; fix by trimming words, never by shrinking text.

## 6. Deliver
Always give the final caption in a copyable text block. Do the rest only when the user asks for it or it's part of the workflow they requested, never for a simple writing review:
1. **PDF:** export the slides to ONE PDF with the real fonts (Space Grotesk is on npm as `@fontsource/space-grotesk` if Google Fonts is blocked). Send only the PDF unless images are asked for.
2. **Draft:** put the caption in the LinkedIn composer through the browser, unpublished. Never press Post. Tell the user to attach the PDF via **+ → Add a document** (not the image button).
3. **Preview:** if the user shares a screenshot of the composer preview, check paragraph breaks, tags and that it matches the final text.
4. **Todoist:** a task for posting this one (subtasks: attach PDF, final read, post) and tasks for the next posts in a series, without duplicates, label `linkedin`.
