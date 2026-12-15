# Evidence, data preservation and handoff

## Data/host retirement

Prove these separately: durable copies; canonical usability; future collection continuity; old-host retirement readiness. A writer cutover proves neither archived history nor input quality. A local archive on the same disk does not prove survival of that disk's loss.

Inventory unit/timer/cron/boot triggers, actual roots/output literals/checkpoints, last semantic success, generated top-level files and ignored data/runs/audits/models. An inactive boot one-shot with Result=success can still be stale. Do not assume the replacement host captures equivalent fields.

For authorized archival transfer, first establish source quiescence or a supported consistent snapshot. Build path/size/hash/mtime/schema/rows/date-range manifests. Exclude credentials, environments and live locks; retain required generated artifacts. Copy to unique no-clobber temporary locations in independent failure domains when host retirement requires durability. Verify source before/after and both destination manifests, then publish atomically. Keep conflicting candidates separate rather than resolving them during preservation.

Replacement continuity needs explicit date/timezone/output roots, errors distinguished from no-race, schema/key/date validation, deterministic deduplication, atomic validated writes/receipt rollback, semantic day audits and same-root exclusion. Prove actual natural runs before describing an old host as removable.

## JJ integration and cleanup

Use native JJ workspace identity, exact revision and revision-qualified diff. A nonempty JJ change is not necessarily an uncommitted/dirty Git checkout. Recheck current main immediately before authorized local integration, preserve unrelated concurrent work, and validate the resulting ancestry and file identities. A changed/rebased candidate needs review of its new exact revision. Empty candidate work may consist of artifacts/receipts and need no merge.

Read durable output files and hashes before cleaning up. A promised path in a receipt is not proof of saved output. Use the repository guard to remove only integrated/empty workspaces. Explicitly authorized discard of unintegrated work is separate: enumerate affected revisions/descendants/bookmarks and remaining artifacts, handle stale workspace state with supported JJ operations, then verify remaining references. Never discard the user's other work to simplify cleanup.

## Evidence and proportional review

Record observation date, source, confirmed facts, unknowns, important commands/cwd/exit and the next action. Label historical receipt, fresh verification and proposal distinctly. For executable changes, pin the full revision/parent/files and explicit verdict. Do not fabricate tests, repair a failed review into an APPROVE, or count a model/provider/approval failure as a code rejection. Check the literal command's actual coverage: importing a helper does not prove collector import or deployed execution.

Use small relevant checks for docs; focused behavior/boundary tests for implementation; installed runtime checks for packaging; broader tests for shared contracts when justified. Reuse successful same-revision evidence. Parallel work needs disjoint writes and explicit ownership of shared files; validate the combined change.

If asked whether reviews are useful, record actual accepted defects, false positives, elapsed effort and human interventions. Count explicit final review verdicts, not occurrences of APPROVE/REQUEST_CHANGES in the request. Report undecided/blocked attempts separately and state whether re-reviews count individually. No dashboard or mandatory multi-stage review is implied.

Keep handoff in the repo's NEXT_ACTION with concrete remaining steps and sources. Continue authorized safe independent work while another path waits; do not turn a progress report into closure. Saved state is not automatic wakeup or notification. Preserve real provider/cost limits and never add paid fallback or endless retries to resolve an infrastructure failure.

## Existing package transition

The related archived brownfield skill adds these concrete compatibility checks: inspect tracked source separately from generated artifacts; inventory both canonical and legacy packaging manifests, console scripts and compatibility-module lists. A legacy-only passing suite can miss a missing root distribution module.

For any later authorized relocation, trace installed CLI/import paths, systemd cwd/commands, schemas, config defaults and every producer/consumer of mutable paths. Defaults derived from `__file__` can silently move output into site-packages. Verify default and explicit roots from the real service cwd and an installed/extracted wheel. Preserve passive collection, separate structural moves from model/policy changes, and migrate cohesive domains with compatibility adapters. Test the independently installable distributions actually affected; remove adapters only under the project's separately satisfied P6 conditions. The historical suggestion to prioritize restructuring does not override today's NEXT_ACTION.
