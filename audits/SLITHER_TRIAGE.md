# Slither Static-Analysis Triage — Solidity Audit Lab

**Tool:** Slither 0.11.6 via GitHub Actions  
**Run:** [#53158622734 — main-branch signature-replay CI and Slither gate](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53158622734)  
**Artifact:** `slither-static-analysis` (JSON)  
**Scope:** nine repository contracts; dependencies excluded  
**Status:** automated analysis and internal triage; not an independent audit.

## Scan summary

Slither analyzed nine contracts with 102 detectors and reported 15 result entries. The severity gate passed with no untriaged High/Medium findings.

| Detector | Impact / location | Triage |
|---|---|---|
| `arbitrary-send-eth` | Vulnerable `TxOriginWallet.withdraw` and `ReplayableSignatureWallet.execute`; patched `NonceBoundSignatureWallet.execute` | Vulnerable destinations are intentionally unauthenticated and remain confined to `src/vulnerable/`. The patched wallet payout destination and amount are included in an EIP-712 digest verified against the immutable owner; Slither cannot infer this signature authorization. The severity gate allowlists only this exact detector in this exact patched function/source path. |
| `reentrancy-eth` | Vulnerable `ReentrancyVault.withdraw` | Confirmed, intentional teaching vulnerability. External ETH transfer occurs before credit is cleared; exploit PoC demonstrates the failure. |
| `tx-origin` | Vulnerable `TxOriginWallet.withdraw` | Confirmed, intentional teaching vulnerability. The PoC demonstrates that an intermediary can exploit `tx.origin` authorization. The patched wallet uses `msg.sender`. |
| `timestamp` | `OracleAdapter.getPrice` | Expected use: timestamp comparisons reject future-dated and stale oracle rounds. Not used for randomness or time-dependent rewards. |
| `low-level-calls` | Vulnerable and patched native ETH payout functions | Expected native ETH transfers. Vulnerable fixtures intentionally retain unsafe ordering; patched vault updates credit before the callback. The owner wallet uses `msg.sender` authorization. |

High detector findings are confined to intentionally vulnerable teaching fixtures plus the narrowly triaged signed-recipient payout path in `NonceBoundSignatureWallet.execute`. That exception is specific to the exact EIP-712-authorized function and does not allowlist other patched payout code. Informational low-level-call notices also include patched examples because native ETH payouts use recipient callbacks. Static analysis does not prove the patched examples or any other code secure.

## CI verification

GitHub Actions main-branch [run #53158622734](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53158622734) compiled with Solidity 0.8.26 and passed build, 27 unit/fuzz tests, the vulnerable-fixture deployment guard, gas report, Slither, severity gate, and artifact upload. The CI workflow performs a non-mutating whitespace/patch check; it does not claim a strict formatter gate.

## Reproduction

```bash
python -m pip install --upgrade slither-analyzer
slither . --exclude-dependencies --fail-none --json slither-report.json
```

See [INITIAL_SECURITY_REVIEW.md](INITIAL_SECURITY_REVIEW.md), [EXTERNAL_REVIEW_SCOPE.md](EXTERNAL_REVIEW_SCOPE.md), and [the repository README](../README.md).


## Signature replay case study follow-up

The vulnerable `ReplayableSignatureWallet` intentionally omits replay protection and is isolated under `src/vulnerable/`; expected High findings in this fixture remain intentionally allowlisted only when every reported source path belongs to that directory. The patched `NonceBoundSignatureWallet` binds typed data to chain ID and verifying contract, includes a sequential nonce and deadline, rejects non-canonical high-s signatures, consumes the nonce before the ETH callback, and uses a reentrancy lock. The only patched-file allowlist is the exact `arbitrary-send-eth` result in `NonceBoundSignatureWallet.execute`; the vulnerable-fixture allowlist must not be broadened to cover the patched directory.


## Signature replay follow-up

The patched wallet's `arbitrary-send-eth` result is expected for a wallet that executes owner-authorized transfers. The destination and amount are both members of the EIP-712 struct hash; the digest is bound to chain ID and verifying contract; nonce, deadline, low-s and v checks precede the transfer; and the nonce is consumed before the external call under a dedicated reentrancy modifier. Foundry tests verify same-signature replay rejection, cross-wallet and cross-chain replay rejection, exact-deadline behavior, expiry, high-s rejection, payout-failure nonce rollback, and callback reentrancy blocking. The CI exception is limited to `arbitrary-send-eth` on `NonceBoundSignatureWallet.execute` in `src/patched/NonceBoundSignatureWallet.sol`. Reentrancy findings in this patched function are not allowlisted; the modifier refactor removed the previous High reentrancy report.
