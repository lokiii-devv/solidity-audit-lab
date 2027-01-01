# Slither Static-Analysis Triage — Solidity Audit Lab

**Tool:** Slither 0.11.6 via GitHub Actions  
**Run:** [#59 — static-analysis pipeline](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53114561720)  
**Artifact:** `slither-static-analysis` (JSON)  
**Scope:** seven repository contracts; dependencies excluded  
**Status:** automated analysis and internal triage; not an independent audit.

## Scan summary

Slither analyzed seven contracts and reported eight result entries across five detector categories.

| Detector | Impact / location | Triage |
|---|---|---|
| `arbitrary-send-eth` | Vulnerable `TxOriginWallet.withdraw` | Intentional teaching fixture: recipient is caller-supplied and authorization is deliberately flawed. Never deploy or fund this contract. |
| `reentrancy-eth` | Vulnerable `ReentrancyVault.withdraw` | Confirmed, intentional teaching vulnerability. External ETH transfer occurs before credit is cleared; exploit PoC demonstrates the failure. |
| `tx-origin` | Vulnerable `TxOriginWallet.withdraw` | Confirmed, intentional teaching vulnerability. The PoC demonstrates that an intermediary can exploit `tx.origin` authorization. The patched wallet uses `msg.sender`. |
| `timestamp` | `OracleAdapter.getPrice` | Expected use: timestamp comparisons reject future-dated and stale oracle rounds. Not used for randomness or time-dependent rewards. |
| `low-level-calls` | Vulnerable and patched native ETH payout functions | Expected native ETH transfers. Vulnerable fixtures intentionally retain unsafe ordering; patched vault updates credit before the callback. The owner wallet uses `msg.sender` authorization. |

High detector findings are confined to intentionally vulnerable teaching fixtures. Informational low-level-call notices also include the patched examples because native ETH payouts use recipient callbacks. Static analysis does not prove the patched examples or any other code secure.

## CI verification

GitHub Actions [run #59](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53114561720) compiled with Solidity 0.8.26 and passed build, 12 unit/fuzz tests, gas reporting, Slither, and artifact upload. The CI workflow performs a non-mutating whitespace/patch check; it does not claim a strict formatter gate.

## Reproduction

```bash
python -m pip install --upgrade slither-analyzer
slither . --exclude-dependencies --fail-none --json slither-report.json
```

See [INITIAL_SECURITY_REVIEW.md](INITIAL_SECURITY_REVIEW.md), [EXTERNAL_REVIEW_SCOPE.md](EXTERNAL_REVIEW_SCOPE.md), and [the repository README](../README.md).


## Signature replay case study follow-up

The vulnerable `ReplayableSignatureWallet` intentionally omits replay protection and is isolated under `src/vulnerable/`; expected High findings in this fixture remain intentionally allowlisted only when every reported source path belongs to that directory. The patched `NonceBoundSignatureWallet` binds typed data to chain ID and verifying contract, includes a sequential nonce and deadline, rejects non-canonical high-s signatures, consumes the nonce before the ETH callback, and uses a reentrancy lock. Any High/Medium finding in the patched file remains blocking pending specific review; the vulnerable-fixture allowlist must not be broadened to cover the patched directory.
