# Slither Static-Analysis Triage — Solidity Audit Lab

**Tool:** Slither, run from GitHub Actions  
**Run:** [CI + Slither run #23](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53026667203)  
**Artifact:** `slither-static-analysis` (JSON)  
**Status:** automated analysis and internal triage; not an independent audit.

## Scan summary

The latest scan completed successfully and reported four detector results:

| Detector | Impact | Triage |
|---|---|---|
| `reentrancy-eth` in `src/vulnerable/ReentrancyVault.sol::withdraw` | High | **Confirmed, intentional teaching vulnerability.** External ETH transfer occurs before credit is cleared. The exploit test demonstrates the failure. This source is kept only for education and must never be deployed or funded. |
| `timestamp` in `OracleAdapter.getPrice` | Low | Expected false positive for this use: `updatedAt` is checked against the current block time to reject future-dated and stale oracle rounds. It is not used for randomness or time-dependent rewards. |
| `low-level-calls` in vulnerable vault | Informational | Same intentionally vulnerable training fixture; expected. |
| `low-level-calls` in patched vault | Informational | Native ETH payout requires a recipient callback. Credit is zeroed before the external call (checks-effects-interactions), and the regression test verifies a nested withdrawal fails. |

The earlier `unused-return` result for the oracle round's `startedAt` value was addressed: the adapter now rejects a zero `startedAt`. The mock test feed now emits `AnswerUpdated`, addressing the earlier missing-event detector result.

No Medium impact detector result remains in this scan. The High result is intentionally retained in the vulnerable fixture; it is not a vulnerability in the patched sample. Static analysis does not prove the patched sample or any other contract secure.

## CI verification

Run #23 compiled with Solidity 0.8.26 and passed formatting, build, tests, gas reporting, Slither, and artifact upload. The tests reported **9 passed, 0 failed**, including 256 fuzz runs for positive price normalization.

Workflow: https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53026667203

## Reproduction

```bash
python -m pip install --upgrade slither-analyzer
slither . --exclude-dependencies --fail-none --json slither-report.json
```

See [INITIAL_SECURITY_REVIEW.md](INITIAL_SECURITY_REVIEW.md) for the scoped manual review and [the repository README](../README.md) for build instructions.
