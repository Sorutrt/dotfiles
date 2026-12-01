# Collection quality and comparison

## Read-only gap investigation

Fix the host, data root, date/timezone, collector and race denominator before interpreting a gap. A remembered LAN host and the VPS are different targets. A maintenance report is user-reported until corroborated; do not turn a reported outage interval into full-day missing coverage.

Compare date × venue × race × task/snapshot keys in persisted data and audit receipts with boot/network/app journals and effective service/timer settings. Separate recovered retries, exhausted tasks, cancelled/no-race, invalid rows and unknowns. A missing receipt, file mtime, or exit 0 alone does not establish coverage or cause. Present confirmed facts, hypotheses and unknowns separately.

Settled results may be recoverable later; a historical pre-deadline odds snapshot generally is not reconstructible. Keep staged repairs isolated and non-canonical. Backfill/production repair needs its own authorized scope.

Bound remote audits with a remote-side timeout shorter than the client timeout; an SSH timeout can leave the remote child running. Only clean up processes owned by the audit when authorized, not the collector.

## Partial data and qualification

- Identify all writers and actual roots. A lockfile's presence is not proof the advisory lock is held; one free lock says nothing about other roots.
- Record provenance: observed time, service start/end/result, command/cwd, source revision when provable, paths, size/hash and audit semantics. Dirty/unmapped deployment identity remains unknown.
- Distinguish `pass`, `partial`, `failed`, `no_work`, and unknown. Exit 0 proves command completion, not acceptance. A no-work success does not prove a data-bearing natural run.
- Archive partial/shadow rows without relabeling them pass. Canonical adoption requires schema, date/key, duplicate/conflict, provenance and leakage checks under the existing gate. Do not relax that gate after inspecting results.
- Preserve race coverage and task counts separately. A trifecta snapshot's 120 CSV rows represent one task, not 120 races or misses.

## Symmetric shadow comparison

Use `race_key × task` (e.g. odds_300s, odds_120s, result_900s) as the unit. Classify both-success, common miss, replacement-only miss, old-only miss. Correctly rejected invalid/out-of-window data is a miss; invalid data accepted as usable is a hard blocker. Keep partial audit status even when common misses cancel out of a relative host score.

Compare semantic race sets, task usability, accepted timing windows and settled results; equal row counts or exact scrape timestamps are not parity. Retain denominators and concentration by venue/condition/failure class.

Use the agreed selection rule. If host-specific misses tie and operational tie-breaks are authorized, evaluate disk headroom, resilience and maintainability; do not invent a clean streak requirement after seeing results. Conflict, invalid-as-usable data, overlapping writers and unexplained deltas remain hard blockers. Resolve older conflicting skill advice using the current runbook and latest explicit agreement.

Record deployed revision and deployment time for each date. A narrow fix may preserve earlier comparison evidence only when the accepted policy permits it and defect mechanism, independent review, deployed hash/revision, chronology and subsequent non-recurrence are demonstrated. Changes to schema/tasks/timing/roots/comparison semantics need a fresh qualification decision. An approved cutover revision on an older divergent lineage must not replace a deployed collector fix.

## Natural observation periods

Keep production unchanged during authorized isolated shadow observation. Read back timer catch-up semantics (`Persistent`, `OnBootSec`, next trigger); enabling a timer can start immediately. Late catch-up/no_work is not Day 1. Count completed paired natural calendar dates, not scheduled cards or elapsed waiting time. Reuse the user's approved observation method; no Kanban polling/scheduler is required by this skill.

Report candidate/extend/block with evidence. Candidate selection is not authorization to switch production. The first real data-bearing run remains a separate acceptance check.

## Local offline collection: retained environment and timeout evidence

Observed 2026-11-30 in the November 5–18 local preparation run:

- A present `.venv/bin/python` symlink can fail with “No such file or directory” when its pinned `/nix/store/...-python...` target is absent. Confirm the target with `readlink`/existence checks; do not infer that project data or the venv directory was deleted. Restore the same locked environment with the normal `0_base` `nix develop -c ...` workflow. For long jobs, `nix develop --profile <task-run>/nix-profile -c ...` retains the development environment. Do not change model/package versions as a shortcut.
- `tokf run nix develop ...` can appear silent while many store paths are downloading because output is buffered. The observed restoration required Python and its libraries plus development tools. Check existing paths and the specific client process; silence alone does not establish a deadlock. Never stop the shared nix-daemon. If diagnosis requires interruption, target only the task-owned client and retain its resulting output.
- HTTP status 0 and curl exit 28 at the configured connection timeout do not identify DNS, TCP, or TLS as the cause. Retain curl phase timings and stderr before making that claim. The task-local collector now uses 20-second connection / 45-second total limits and excludes an isolated no-response timeout without retry, waits 60 seconds, and stops at 3 consecutive or 5 new timeouts in one run. Other HTTP/transport errors still stop. This is the local exploration workflow, not a production collector change or general retry authorization; verify the current run script and user scope before reuse.
