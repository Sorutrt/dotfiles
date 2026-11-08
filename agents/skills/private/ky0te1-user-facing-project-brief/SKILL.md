---
name: ky0te1-user-facing-project-brief
description: "Use when explaining ky0te1 status or plans to its user."
license: private
metadata:
  version: 1.1.0
  author: orchestrator
  created_by: orchestrator
  hermes:
    tags: [ky0te1, project-brief, html, user-facing]
    related_skills: [ky0te1-operations]
---

# ky0te1 user-facing project brief

## When to Use

Use this skill when creating or updating a project overview, status check, roadmap, or temporary HTML briefing for the ky0te1 user. Also use it for follow-up questions that must be incorporated into an existing project briefing.

## User expectations

1. Lead with what the user needs to understand, verify, or decide. Avoid implementation internals unless they materially affect that decision.
2. When the briefing is an HTML document and the user asks a follow-up question or gives feedback, update the HTML itself as part of the answer. Do not leave the answer only in chat. Reopen the updated file when the session established that workflow.
3. Prefer capabilities and outcomes over commands. The user does not operate project CLI commands, so omit setup and shell instructions unless explicitly requested.
4. Use natural label-first wording. For example, write “初期資金は100,000円” rather than presenting “100,000円” as a heading followed by its meaning.
5. Define technical terms at first use in plain Japanese. If a phrase is local shorthand rather than an official or generally standardized term, say so explicitly and replace opaque headings with descriptive wording.
6. Explain abstract evaluation methods concretely. State what data is separated, what is preserved, what is recalculated, and what failure the method is intended to detect. Examples are preferred over compressed jargon.
7. Avoid repeating the same policy in later sections when an earlier authoritative section already explains it. Later sections should focus on what is new for that topic.
8. Distinguish clearly among implemented code, migration in progress, approved-but-not-integrated changes, deployed operations, and unverified current state. Never turn an old receipt or plan into a current-state claim.
9. For architecture, explain whether the layout is final or transitional and what each area can do. In ky0te1, identify `0_base/` as the current baseline/operations foundation, `katerukun_ver3/` as the high-accuracy/conditional model comparison area, and the root package migration as transitional when supported by current evidence.
10. For plans, show dependency order and, for each stage: what will be done, what the user must confirm or decide, and the condition for proceeding. Do not invent dates, priorities, or active work. Check current `docs/NEXT_ACTION.md`, repository artifacts, and actual running work before claiming work is active. Historical Kanban receipts are dated evidence only; do not start Hermes to obtain status.
11. HTML-only changes never require an independent reviewer. Do not create or dispatch reviewer tasks for HTML-only work, even without a per-task waiver. Still run focused HTML parsing, anchor, local-link, required-content, and changed-file-boundary checks. If the same task also changes code or configuration, apply the repository's normal review rules to the whole mixed change.
12. Treat `PROJECT_GOALS.md` as authoritative for purchase policy, capital limits, evaluation gates, and prohibited behavior. Cross-check current repository and operational claims against live evidence and current documents.
13. Do not hide explanatory content behind `details`/`summary`, accordions, disclosure buttons, tabs, or other controls. The user prefers to ask a follow-up question instead, and button-like affordances create an unwanted urge to click. Keep the main explanation statically visible and calm.
14. Use a vertically connected rail/timeline for ordered plans and processes. Each step should expose its purpose, what the user checks or decides, and especially the condition for proceeding. The user finds this structured even when each step has a card-like surface.
15. Keep card layouts for independent facts, amounts, roles, and status summaries. Label-value information rows are less clear to this user than well-structured cards, so do not use them as the default replacement for cards.
16. Put any legend, status key, or reading guide before its first use. A key placed after many status labels forces the user to reinterpret earlier content.
17. Do not put incidental presentation counts in headings, such as “read the conclusion in four cards,” when the count is visually obvious and has no decision value. Use the semantic heading alone, such as “Conclusion.”
18. When the user asks what a term, metric, or count means, answer the exact misconception first and add the clarification next to that term in the active briefing. State the unit and denominator explicitly—for example, whether `p` is a first-place probability or a trifecta-ticket probability, and whether a count means rows, boats, races, or calendar days. Use a small numeric example when a formula is involved.
19. Avoid compressed labels such as “point observation” for live data. Say exactly what was recorded—for example, “a full set of trifecta odds saved at a specific time before the deadline”—and distinguish the odds snapshot from the separately collected final result.
20. When reporting local run artifacts while a server is unreachable, say that the evidence came from files already present on the current PC. Do not imply those files were fetched during the investigation, and do not claim a source host or transfer method unless provenance records it.

## Recommended workflow

1. Read `PROJECT_GOALS.md`, the current overview material, and the documents relevant to the question.
2. Check current Jujutsu revision, `docs/NEXT_ACTION.md`, and actual work state when discussing current status or plans. Read old Kanban evidence from the migration archive only when needed.
3. Replace jargon with plain wording and add a short definition where the term remains useful.
4. Update an existing HTML briefing rather than creating disconnected chat-only explanations when an HTML briefing is active.
5. Validate HTML with Python standard-library `html.parser`, anchor targets, local relative links, required/forbidden section wording, and the changed-file boundary.
6. Reopen the HTML with `xdg-open` when requested or when continuing an established temporary-document session.
7. Report the exact revision and state clearly that temporary workspace output is unintegrated unless integration was explicitly approved.

## Related archived work-map knowledge

For a work plan, expose the next action, why it comes first, the genuine wait, completion evidence, pass/fail branches, and safe parallel work. Use current repository/receipts to separate completed implementation, active operations and proposals. Historical percentages and old backlog do not establish current priorities.

Keep explicitly temporary HTML outside the repository; durable plans belong in project docs. Rendering/opening a browser is not proof of visual inspection: report which check actually happened. Use the established presentation preferences above; the old archived skill's design-agent dependencies are not required.

## Common pitfalls

- Writing amount-first metric cards that read like “100,000円 — initial capital.”
- Listing shell commands instead of explaining what the system can do.
- Using unexplained terms such as “shadow comparison,” “installer,” “writer,” “receipt,” or “gate.”
- Calling a local shorthand a formal project or industry term.
- Repeating “no automatic purchase” in every operational section after it is already established.
- Presenting a proposed roadmap as an active or deadline-bound plan.
- Treating package migration completion as production cutover or old-layout removal.
- Hiding explanations behind accordions or button-like disclosure controls; keep them visible and let the user ask for more detail.
