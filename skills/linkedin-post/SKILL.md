---
name: "linkedin-post"
description: "Create a LinkedIn post or carousel for the user: hook, caption, slides, review pass, PDF export and an unpublished draft. Use for any LinkedIn post, carousel or caption request."
---

# LinkedIn post

Goal: become known for useful posts about building systems with AI, positioned on the user's own expertise. Every post must be useful to *everyone*, not just developers, and should make readers want to ask about their system.

## 1. Pick one message first
- Write the post's single idea as one sentence before anything else. Every slide and paragraph must serve it. If two ideas compete, split them into a series.
- Ground it in something the user actually built or did. Real artefacts beat claims.

## 2. Hard rules (never break)
- No employer names, past or present. No work projects. Nothing that implies the system runs on company code. Only exception: career-move posts (section 7).
- No PII or personal life detail: no money figures, broker names, policies, family, job-change paperwork. Generic and useful only. The user's own side-project names are fine.
- No engagement bait ("Comment SETUP", "Like if…"). No em dashes.
- No overused hooks ("Stop chatting with AI", "10x"). Check the hook isn't a phrase everyone is using.
- No claim they can't defend in the comments. Prefer plain proof ("a feature from spec to PR overnight") over raw numbers that need context.
- Be honest about gaps ("X is still in progress"). It builds trust.

## 3. Caption structure
1. Hook: 3 to 5 short pain-point questions the reader recognises, one per line. Only the first 2 to 3 lines show before "see more".
2. Twist: one line that reframes the pain.
3. Personal line in the user's own voice (e.g. "It feels like I have ten hands"). No filler openers like "Honestly", no hedges like "some days".
4. The idea, then numbered steps if it's a framework. Steps must match the slides word for word.
5. One short story as proof.
6. Honest gap.
7. Close with ONE question that invites people to ask about the system (e.g. "Which part should I break down next: X, Y or Z?"). Its answers seed the next posts.
8. 3 to 4 hashtags.

## 4. Slides (carousel)
- Build them on a Design canvas from the Design type, 1080x1350 portrait, one page per post.
- 2 to 3 slides: a cover that works alone (most people won't swipe), an overview, then a dense proof slide for those who want detail.
- Palette and type consistent across all slides of a post (current set: Space Grotesk headlines, Inter body, one accent colour for Claude and one for the user).
- Readable on a phone: body 17px or more, headlines 46px or more. Only the proof slide may go smaller.
- Avoid AI-design tells: no single highlighted word in a headline, no chip soup on the cover, no tags on everything. One bold element per slide.
- Measure every card for overflow after each edit; fix by trimming words, never by shrinking text.

## 5. Review pass before posting (always do it)
Read slides and caption in order as one story and fix:
- Repeated phrases across slides or between a slide and the caption.
- Contradictions (e.g. "don't build agents" next to a slide full of agents).
- Steps or questions that differ between slides and caption.
- Jargon a general reader won't know.
- Anything that fails the hard rules.
Push back honestly if the post has drifted or a claim is weak. The user wants to be grilled before posting, not after.

## 6. Deliver
1. Export the slides to ONE PDF (render with the real fonts; Space Grotesk is available from npm `@fontsource/space-grotesk` if Google Fonts is blocked). Send only the PDF unless images are asked for.
2. Draft the caption in the LinkedIn composer through the browser, unpublished. Never press Post. Tell the user to attach the PDF via **+ → Add a document** (not the image button).
3. Give the final caption in a copyable text block too, in case the browser disconnects.
4. Close the loop in Todoist: a task for posting this one (subtasks: attach PDF, final read, post) and tasks for the next posts in the series, without duplicates, label `linkedin`.

## 7. Career-move posts (leaving or joining a company)
A different kind of post: no carousel, no hook questions, no hashtags, no closing question. Employer names are fine here. The other hard rules still apply.

**Split it.** Post the farewell first and keep the new company to a line like "On to the next chapter, more on that soon." Save a draft paragraph for a separate joining post about a month in, once there is something real to say.

**Get the work right.** Build from the latest resume, then let the user correct it. Never invent how they worked: if they say they did backend, not UI, or groomed PRDs into C4 designs rather than "writing specs", use their words. A paragraph that reads like a resume list is a drag: tell it as a story.

**Keep it safe.**
- No internal system or project names, metrics, audit results or review-board approvals, even if they are on the resume. Write an internal feature name in lowercase so it reads as a description. Product names the company markets publicly are fine.
- Nothing negative about the company, its process or anyone there. Describe a process change neutrally ("moved from SAFe to…"), not as a knock.
- Name or tag only people the user confirms, and default to no tags. Tagging a long list reads as fishing for reach.
- Leave out retention or relocation offers the user turned down.

**Shape and tone.**
- About 250 words. The first line carries the news and the thanks, so it shows before "see more". No teaser line like "I have a small announcement".
- Order: thanks, the work they are proudest of (with "we" for team wins), how the way of working changed, what the domain taught them, the people, a close that ties back to what they learned.
- Humble and natural. One human moment, such as a light pun, is worth keeping. Make sure a joke reads as a joke.
- Watch wording that undersells or sounds negative: "most of my days went into" sounds slow, "AI changed the job" sounds like a complaint, "owned" sounds stiff. Prefer "the fun really started with…".
- Before posting, check the user's composer preview: blank lines between paragraphs, the company tag linked, no word repeated in back-to-back sentences.
