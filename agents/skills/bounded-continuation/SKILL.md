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
5. For `REQUEST_CHANGES`, use the same `dir:` workspace for a repair coder card and create a new review and decision. Before continuing, read the repository's canonical workflow resource limits and preserve the complete objective-wide receipt ledger; its counters do not reset by stage. Stop after two repairs of the same finding, six auto-added cards per objective, or a 20-minute card cap unless an explicit plan changes it.
6. Verify the public Kanban API before relying on a capability. Do not treat an unsupported per-task field written in a card body as configured: set supported fields through the API and read them back. When no explicit per-task retry field exists, read the dispatcher owner's effective `failure_limit` from its source of truth and inherit it only when it is a finite positive integer no greater than two; otherwise stop before child creation. Never bypass the CLI/API through direct database writes. Record the owner, confirmation time, and effective value in the ledger.
7. Treat resource limits as initial operational defaults, not a strict financial hard-cap guarantee. Normal in-scope execution cost within the agreed resource envelope does not require serial approval; obtain a separate decision only before expanding that envelope.
8. Report meaningful state changes using the repository template's four fields: 完了 (Completed), 未確認 (Unverified), 次の作業 (Next), and あなたの判断 (Your decision). Respect localized labels used by another project's template. Blocks also state 影響 (Impact), 戻せるか (Reversible), 推奨 (Recommendation), and 再開条件 (Resume when).
9. Do not assume gateway activity delivers to the CLI. Board receipts remain after CLI exit; external notification configuration is not implied.
10. Preserve protected-file and live-sudo approvals. Do not bypass the prompt, timeout, or normal approval path. For project-specific limits, card shapes, and receipt requirements, use the repository's canonical `docs/bounded-continuation-workflow.md` and `docs/templates/bounded-continuation-cards.md` rather than duplicating them here.
11. An authorized, in-scope next action with no genuine blocker must execute. Card or phase completion is not objective completion, and a meaningful intermediate report is not final closure. A terminal review requires an explicit `APPROVE`; `done` alone is not approval.

## Coder Handoff Contract

Coder prose is not an authoritative handoff. Complete a coder card with the fixed summary/result `handoff: see metadata`; put every required fact in structured metadata, not only in a comment. Metadata must contain `exact_revision`, `direct_parent`, `changed_files`, `workspace`, `checks`, `reviewer_boundary_check`, and `unresolved`.

Each `checks` entry is executable evidence with `command`, `cwd`, `exit`, `result`, and `purpose`. Commands must use stable repository-owned entrypoints and derive pinned tool paths themselves; do not put ephemeral `/nix/store/...` paths in card receipts. `reviewer_boundary_check` names the distinct cheap command that proves the built runtime wrapper/closure imports the patched modules.

Comments are only for progress, blockers, and diagnosis; they are not a final handoff. A reviewer must fail fast with `REQUEST_CHANGES` if any required executable metadata is missing and must not rediscover the environment.

## Boundaries

Do not start old backlog or another objective without authorization. Keep human gates for push, deployment, activation, protected files, live sudo, provider changes, privileges, money risk, and resource-envelope expansion. Use the project workflow source of truth and templates where the repository provides them.

## Agent Model Routing Changes

When changing an agent-role model or provider, follow the shared [`model-routing-policy-sync`](../model-routing-policy-sync/SKILL.md) procedure. Keep that skill as the single source of truth for discovery, policy synchronization, independent readback/review, protected-file approval, and session-boundary checks; do not duplicate those steps here.
