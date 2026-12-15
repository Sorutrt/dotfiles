# Policy sweep and selection

Establish what exists before designing: exposed flags, comparison runner, generated candidate grid, risk-gated ranking, leakage-safe selection, sensitivity reporting are different capabilities. Verify executable generators, actual ranking artifacts and enforced splits; many flags or a holdout column alone prove none of them.

A candidate identity includes model/engine, policy/mode, every threshold, ordering/tie-break, ticket/stake cap, odds/timing rule, simulation config and dataset/split identity. Use stable full-config hashes. All candidates must use the same records, predictions, odds snapshots, settlement coverage and evaluation window. Keep inference, selection, settlement, capital replay and ranking separate.

Freeze provenance and splits first. Begin with coarse values and reject invalid/no-purchase/hard-risk failures. Refine only justified eligible regions; do not default to a huge Cartesian product. Persist rejected candidates and reasons. Select on the prescribed training/validation data only, freeze the complete winner, then evaluate once on untouched holdout. Subsequent retuning is a new experiment requiring a new future holdout. Preserve existing repository split names/contracts rather than transplanting generic terminology over code.

For sensitivity work, show effective race/purchase sample sizes, points/stakes, hit/payout/profit/ROI, risk/streak metrics, baseline one-parameter deltas and material interactions, exclusions/missing payouts and adoption/rejection status. A ranking alone does not explain why a parameter helps.

Relevant checks: grid/pruning, stable IDs, one-config parity with the existing selector, same-input comparisons, cap order/dedup/tie-breaks, gate-before-rank, split enforcement and persisted artifacts. Include a realistic case where the apparent ROI winner is rejected for risk. Do not describe a framework as exercised without a corresponding run artifact.

Related historical project knowledge is retained in the local migration archive under `files/.hermes/profiles/orchestrator/skills/.archive/`. It predates current source/config; current repository evidence governs. Use `docs/project-context.md` for known already-consumed periods and existing rejected results.

## Historical module map to recheck

The archived investigation at revision `73ea13e9178185acc89613d415f42a2c2cb25231` identified these components. Re-read current source before describing them as today's capability:

- `src/kyotei/evaluation/conditional_compare.py`: same-input engine/policy comparison, one parameter set per run; generic hybrid 3 probability + 7 EV tickets differed from comparison override 5+5. Those effective overrides must have distinct candidate identities.
- `baseline.py`: base-policy Cartesian candidates and risk-first ranking.
- `live_sweep.py`: EV/probability/deadline grid; fixed odds/stake per invocation and ROI-oriented ranking were not full capital-risk gating.
- `policy_replay.py` / `policy_score.py`: ticket reconstruction under dynamic bankroll and correlated paths.
- `conditional_fixed_split.py`: validation-NLL model selection, not a unified v3 purchase-parameter sweep.

The archived investigation did not find a comprehensive engine × policy × mode × thresholds × timing × risk ranking artifact. Treat that as a dated observation, not permission to implement a sweep now. Resolve the current collection/evidence frontier first.
