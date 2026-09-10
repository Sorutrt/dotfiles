---
name: bounded-continuation
description: "Use when continuing an approved multi-card task after a CLI session ends."
version: 1.0.0
license: private
---

# Bounded Continuation

## Purpose

Use existing Kanban dependency promotion for a bounded objective; do not add a daemon, hook, plugin, or workflow engine.

## Procedure

1. Put scope, non-goals, acceptance, remaining work, full exact base, unique flow ID, owner, initial resource limits, stop conditions, and approvals on the durable objective card.
2. Create coder, separate reviewer, and orchestrator decision cards at the beginning. Give dependencies at creation only to prerequisites, never an incomplete root objective merely because it owns the work.
3. Use an idempotency key built from flow, phase, attempt, and role. Only one decision/integration owner may exist per attempt.
4. Require a reviewer receipt with full exact revision, direct parent, changed files, checks, and explicit APPROVE. Review done is not approval.
5. For `REQUEST_CHANGES`, use the same `dir:` workspace for a repair coder card and create a new review and decision. Before continuing, read the repository's canonical workflow resource limits and preserve the complete objective-wide receipt ledger; its counters do not reset by stage.
6. Verify the public Kanban API before relying on a capability. Do not treat an unsupported per-task field written in a card body as configured: set supported fields through the API and read them back. Where a permitted existing finite limit must be inherited, read and confirm its source-of-truth value or block; never bypass the CLI/API through direct database writes. Record the owner, confirmation time, and effective value in the ledger. Resource limits are not a strict financial hard-cap guarantee. Normal in-scope execution cost within the agreed resource envelope does not require serial approval; obtain a separate decision only before expanding that agreed resource envelope.
7. Report meaningful state changes using the repository template's four fields: 完了 (Completed), 未確認 (Unverified), 次の作業 (Next), and あなたの判断 (Your decision). Respect localized labels used by another project's template. Blocks also state 影響 (Impact), 戻せるか (Reversible), 推奨 (Recommendation), and 再開条件 (Resume when).
8. Do not assume gateway activity delivers to the CLI. Board receipts remain after CLI exit; external notification configuration is not implied.
9. Preserve protected-file and live-sudo approvals. Do not bypass the prompt, timeout, or normal approval path. For project-specific limits, card shapes, and receipt requirements, use the repository's canonical `docs/bounded-continuation-workflow.md` and `docs/templates/bounded-continuation-cards.md` rather than duplicating them here.

## Boundaries

Do not start old backlog or another objective without authorization. Keep human gates for push, deployment, activation, privileges, money risk, and cost. Use the project workflow source of truth and templates where the repository provides them.
