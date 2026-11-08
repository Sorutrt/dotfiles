---
name: ky0te1-evaluation
description: "Use when reviewing or extending ky0te1 capital-path evaluation, policy sweeps, or leakage-safe model comparisons."
metadata:
  version: 1.0.0
---

# ky0te1 evaluation

Read the repository's `PROJECT_GOALS.md`, `docs/project-context.md`, `docs/NEXT_ACTION.md` and current training/evaluation config before acting. This skill preserves related Hermes archive knowledge; it does not authorize a new training run, paid API, parameter search, deployment or purchase.

The predictive holdout for 2026-04..05 has already been opened. Historical plans are not the current split/config. Never reclassify used data as untouched or tune thresholds against its outcomes. A failed/no-adoptable-policy result is valid; do not loosen capital constraints to produce a winner. Historical result CSVs without pre-deadline odds cannot establish purchase-time ROI.

- For capital simulation and metric contracts, read [capital paths](references/capital-paths.md).
- For candidate generation, comparison and frozen selection, read [policy sweeps](references/policy-sweeps.md).

Find the current implementation before adding functionality: root `src/kyotei/`, compatibility modules in `0_base/`, and conditional-model code in `katerukun_ver3/`. Search symbols/CLI subcommands and current manifests; the old archive module map predates package migration. Existing ignored runs and model artifacts matter even when absent from tracked-file listings. Do not unpickle an artifact merely to inventory it.

Use same-input evidence and independent review proportional to changed financial/data boundaries. Preserve existing metric semantics unless an explicit change is approved. Test the actual capital stop, train/holdout boundary, rejected candidate and persisted result, rather than a test mirroring implementation text. Successful code/tests are not evidence of a profitable or deployable policy.
