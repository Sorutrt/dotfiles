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
5. For REQUEST_CHANGES, use the same `dir:` workspace for a repair coder card and create a new review and decision. Stop after two repairs of the same finding, six auto-added cards per objective, or a 20-minute card cap unless an explicit plan changes it. Use only supported `kanban_create` fields: when no explicit per-task retry field exists, read the dispatcher owner's effective `failure_limit` from its source of truth and inherit it only when it is a finite positive integer no greater than two; otherwise stop before child creation.
6. Treat these as initial operational resource defaults, not an exact monetary cap. Ordinary execution cost inside the approved resource envelope does not need another approval; only an expansion of that envelope does.
7. Report meaningful state changes only as Completed, Unverified, Next, and Your decision. Blocks also state Impact, Reversible, Recommendation, and Resume when.
8. Do not assume gateway activity delivers to the CLI. Board receipts remain after CLI exit; external notification configuration is not implied.
9. Preserve protected-file and live-sudo approvals. Do not bypass the prompt, timeout, or normal approval path.
10. An authorized, in-scope next action with no genuine blocker must execute. Card or phase completion is not objective completion, and a meaningful intermediate report is not final closure. A terminal review requires an explicit `APPROVE`; `done` alone is not approval.

## Boundaries

Do not start old backlog or another objective without authorization. Keep human gates for push, deployment, activation, protected files, live sudo, provider changes, privileges, money risk, and resource-envelope expansion. Use the project workflow source of truth and templates where the repository provides them.
