# Preparation, deployment and single-writer cutover

Use the current repository runbook and an exact reviewed source. The saved separated candidate is historical; `docs/NEXT_ACTION.md` identifies its current state and scope.

## Preparation versus activation

Prepare an immutable artifact, explicit target identity, isolated source/data/cache/audit/lock roots, service account/runtime, intended unit changes, verification and rollback before asking for a necessary production decision. Inactive install/staging is not enable/start and does not prove collector health. Do not silently combine them.

Check every prerequisite against actual code/CLI signatures and rendered unit properties. Nix/store roots are immutable; launchers/caches must be writable outside them. A successful build or mock does not prove the installed runtime imports the changed modules. Focused runtime checks should exercise the real boundary without starting collection.

Systemd service and timer properties differ: a timer can omit MainPID; a stopped service must meet its own PID contract. Differentiate missing unit from manager/connection error. Expand values that systemd does not expand in directives. Verify mutable paths are writable as the service user. A source revision different from current main calls for a minimal reviewed unit delta, not copying all current files.

## Updating an existing inactive shadow checkout

Only within approved deployment scope: prove clean tracked state, old revision ancestry, recorded rollback revision, inactive service/PID0/no writer, and sufficient time before the next timer. Do not force cleanliness with reset/clean or copy individual changed source files.

When a no-push transfer is authorized, use an immutable bundle advertised by a collision-safe temporary ref. Verify bundle/list-heads/hash locally and remotely (`git -C <repo> bundle verify` requires a repository). Recheck old HEAD, cleanliness and inactivity in the guarded import operation. Never overwrite a divergent checkout or occupied staging path. Verify new exact HEAD, environment-selected executable/cwd, preflight as the service user, unchanged data and waiting timer. Clean only owned temporary refs/bundles after readback. Let the next natural run validate execution; do not start it just to prove deployment.

## Cutover

Immediately before an authorized operation, freshly read the target host, source/artifact hashes, all old/shadow/production services/timers/processes, cgroups, roots, locks, next triggers and rollback prerequisites. Historical permission does not establish unchanged target state; if material conditions changed, report the concrete difference. Ordinary preparation already authorized does not need repeat consent.

Do not interrupt a finite collector because staging finished. Preserve the single-writer boundary over the actual data roots, not merely hostnames. For an already-stopped collector whose boot startup is being disabled, do not silently add `--now`. On a real approval denial/timeout, preserve the exact attempted action and state; do not rewrite it into a wrapper or have a parent answer the child's prompt.

After operation, independently read files/hashes, ownership/modes, backup identity, effective units, enabled/active/PID state and unrelated writer identity. Access denied to a root-owned backup is a privilege boundary, not proof of failure; use the authorized readback path without weakening permissions. Process exit 0 or timer-enabled alone is not success. Verify semantic audit/coverage from a natural run with expected work >0. State explicitly what is prepared, deployed, active, verified and still pending.

A valid local review permits only the scope it reviewed. Production apply/start/stop/enable/reload, data adoption and retirement keep their separate authorization. No credentials belong in prompts, command arguments or evidence logs.
