---
name: ky0te1-operations
description: "Use for ky0te1 collector-gap investigations, shadow comparison, deployment preparation, or operational data preservation."
metadata:
  version: 1.0.0
---

# ky0te1 operations

Read the target repository's `AGENTS.md`, `PROJECT_GOALS.md`, and `docs/NEXT_ACTION.md` first. This skill preserves project knowledge from Hermes; it does not require Hermes, Kanban, a particular reviewer provider, or interactive child terminals.

For “次の作業を進めて”, follow the current NEXT_ACTION, not an old card or July plan. Distinguish integrated source, prepared artifacts, deployed runtime, observed natural runs, and adopted data. Date-stamp operational evidence. Prior receipts are historical evidence, not current host state.

Read only the reference relevant to the work:

- [Collection and comparison](references/collection.md): missing data, partial receipts, shadow parity, time windows, input qualification.
- [Deployment and cutover](references/deployment.md): inactive staging, exact source updates, single writer, natural-run acceptance.
- [Preservation and handoff](references/preservation.md): data archives, retiring a host, JJ integration/cleanup, evidence and proportional review.

Approved ordinary work continues without asking for “continue” at each stage. Current project policy governs local integration. Changes to production, permissions, spending, purchase policy, or destructive data operations require their actual authorization; this skill does not add approval gates to read-only/local preparation. Preserve real tool approval boundaries, and never submit a password through chat or tool arguments.

Review findings must refer to actual source/results. An infrastructure failure is not a code rejection; a completed review is not APPROVE. Reuse valid same-revision evidence, independently check the affected boundary, and avoid repetitive full suites and environment rediscovery. If a defect has sibling call sites, check those relevant siblings rather than serially rediscovering the same bug.

Source and migration coverage: the repository's `docs/hermes-to-codex-migration.md` and `docs/hermes-skill-transfer.md`. Historical instructions there are evidence, not commands to execute.
