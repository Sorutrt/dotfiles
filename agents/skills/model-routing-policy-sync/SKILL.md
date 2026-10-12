---
name: model-routing-policy-sync
description: Use when changing agent-role model routing.
version: 1.0.0
license: private
---

# Model Routing Policy Sync

Use this tool-neutral procedure whenever an agent role's model or provider is changed or its routing policy is revised.

1. Discover and read approved, effective model/provider settings for every affected role. Treat those settings as the source of truth; do not infer them from stale prose. Read the active role instructions, project `AGENTS.md`, card templates, shared skills, and managed source/publication rules that duplicate routing policy.
2. Update the requested settings only with explicit authorization, then synchronize the active rules and templates to the approved settings. Keep ordinary-card defaults distinct from exceptional escalation triggers. Preserve explicit no-override inheritance rules, reviewer independence, and no-fallback behavior; never propagate an override to unrelated cards.
3. Search active policy sources for stale model/provider labels and update them. Exclude historical receipts and immutable records. Do not alter existing cards, prior runs, or unrelated configuration.
4. Independently review the exact settings readback and policy diff together. Verify each role's model/provider via supported CLI readback without exposing secrets, check preservation of exceptional routing and safety boundaries, and record exact revision, direct parent, changed files, checks, and a hash of any protected-file candidate.
5. Keep protected SOUL/AGENTS live-file edits behind the attended approval path. A reviewed candidate is not activation: require explicit protected-file approval, apply only in the attended session, and read back the exact result. Respect session boundaries; a new session may be needed before changed instructions govern an agent.
6. Avoid repeated smoke/provider calls when settings are unchanged. Do not run provider/live smoke tests solely to validate prose synchronization. Report unverified live discovery honestly; a static publication-enumeration check is not proof of runtime activation.

For bounded multi-card continuation receipts, use the canonical [bounded-continuation procedure](../bounded-continuation/SKILL.md); this skill is the sole source for model-routing synchronization steps.
