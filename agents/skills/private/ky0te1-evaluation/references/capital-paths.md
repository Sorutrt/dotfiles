# Correlated capital-path evaluation

Inspect the record simulator, chronological metrics, risk gate, ranking and CLI/config hash. Keep deterministic legacy metrics compatible when adding a simulation.

Use validated configuration for initial capital, seed/path count, explicit simulated horizon, block definition, floor, minimum executable stake and fraction caps. Preserve the project's actual monthly/per-race limits. Do not invent risk thresholds not in PROJECT_GOALS or explicit instructions; reject unsupported block lengths instead of silently accepting them.

Resample complete ordered correlation blocks (normally days), not independent races when within-day dependence matters. Keep random state local and record seed/config identity. For each event, compute current permitted budget and reconstruct selected tickets under that cap; scaling historical P/L does not simulate dynamic staking. Skip unaffordable actions and stop at the floor/minimum actionable capital. An artificial max(1,equity) is not bankruptcy handling. An optional maximum of zero must not bypass the capital cap.

Record signed terminal P/L percentiles, worst-tail mean, drawdown in currency and percentage, worst day, deficit/large-loss/depletion probability, and distinct streak definitions. Preserve the implementation's documented conventions:

- final_profit = ending_capital - initial_capital.
- final_loss_p99 = max(0, -final_profit_p1); report both signs clearly.
- CVaR95 is mean final P/L of the worst ceil(5% × path_count) paths.
- Drawdown uses running peak; depletion means actual execution stop, not merely negative final profit.
- A paid but net-losing event resets no-hit streak and extends negative-P/L streak. A paid break-even event resets negative-P/L streak but extends non-positive-P/L streak.

Apply hard eligibility gates before performance ranking. Keep rejected candidates and explicit reasons in output. Persist all effective parameters, overrides, defaults and seeds in CLI/config/output identity. Resampling estimates are not guarantees; many simulated paths do not compensate for few observed days or races.

Choose checks for touched behavior: validation; fixed-seed complete-block determinism; stop at unusable capital; hand-computable tail/streak metrics; high-return risk-failing candidate ranked below eligible one; actual CLI and persisted outputs. If profiling justifies caching, cache immutable record inputs only, never a selection that depends on changing bankroll.
