# Initial Security Review — Solidity Audit Lab

**Review type:** repository-internal, manual source review plus test-evidence summary  
**Status:** preliminary; not an independent audit or certification  
**Review date:** 2027-01-01  
**Scope:** vulnerable and patched reentrancy examples, vulnerable and patched `tx.origin` wallet examples, vulnerable and patched signature wallet examples, `src/oracles/OracleAdapter.sol`, and `src/testnet/TestnetFeed.sol`  
**Out of scope:** deployment configuration, key management, external feed governance, economic design, compiler toolchain supply chain, and any code not listed above.

## Executive summary

The repository contains three intentionally vulnerable teaching examples: reentrant ETH withdrawal, `tx.origin`-based authorization, and replayable signed transfers. Each has a safer companion and exploit/regression tests. It also includes a Chainlink-compatible oracle adapter with freshness, round, timestamp, positive-answer, and decimal checks.

The vulnerable contracts are deliberately exploitable and must never hold real assets. This is a teaching lab, not a production protocol. This document is not a third-party audit and must not be represented as one.

## Findings

### LAB-001 — Reentrant withdrawal drains other depositors' ETH

- **Severity:** Critical (intentional vulnerable fixture only)
- **Location:** `src/vulnerable/ReentrancyVault.sol::withdraw`
- **Status:** Confirmed by design; regression PoC included.
- **Root cause:** the vault sends ETH before clearing `credit[msg.sender]`. A receiver can re-enter while its credit remains non-zero.
- **Impact:** repeated withdrawals can transfer ETH belonging to other depositors.
- **Reproduction:** `forge test --match-test test_ReentrancyDrainsMoreThanAttackerDeposit -vvv`
- **Remediation:** apply checks-effects-interactions and/or a well-reviewed reentrancy guard. The companion `src/patched/ReentrancyVault.sol` zeroes credit before calling the receiver.
- **Disposition:** retained only as a deliberately vulnerable teaching example.

### LAB-002 — Oracle adapter cannot establish feed suitability or governance safety

- **Severity:** Informational / deployment configuration risk
- **Location:** `src/oracles/OracleAdapter.sol`
- **Status:** Architectural limitation, not a demonstrated exploit in this adapter.
- **Description:** freshness and answer checks do not establish that a selected feed is economically appropriate for a particular asset, chain, market, or collateral policy. They also do not protect against a compromised or unsuitable upstream oracle.
- **Impact:** a correctly formatted but economically wrong feed can still produce unsafe downstream valuations.
- **Recommendation:** pin feed addresses per chain and asset; document feed decimals, heartbeat, deviation thresholds, sequencer assumptions where relevant, and owner/configuration controls. Add integration tests against the exact selected feed and downstream risk logic.

### LAB-003 — `tx.origin` authorization permits phishing through an intermediary

- **Severity:** High (intentional vulnerable fixture only)
- **Location:** `src/vulnerable/TxOriginWallet.sol::withdraw`
- **Status:** Demonstrated by a forwarder-based exploit test.
- **Root cause:** authorization checks `tx.origin`, allowing an untrusted intermediary contract to invoke the wallet when the owner is the transaction origin.
- **Impact:** a malicious contract can induce an owner to interact with it and redirect wallet funds.
- **Remediation:** authorize the immediate caller with `msg.sender`; the companion `src/patched/OwnerWallet.sol` demonstrates this check.
- **Disposition:** retained only as a deliberately vulnerable teaching example.



### LAB-004 — Signed transfer can be replayed

- **Severity:** High (intentional vulnerable fixture only).
- **Location:** `src/vulnerable/ReplayableSignatureWallet.sol::execute`.
- **Status:** Deterministic replay PoC included.
- **Root cause:** the signed payload has no nonce, deadline, chain ID, or verifying-contract domain. The same valid signature can be submitted repeatedly while the wallet remains funded.
- **Impact:** a transfer authorization can be consumed more than once.
- **Reproduction:** `forge test --match-test test_ReplayableSignatureCanBeExecutedRepeatedly -vvv`.
- **Remediation:** use domain-separated typed data, a sequential nonce, deadline, canonical low-s signature validation, and consume the nonce before the external call. `src/patched/NonceBoundSignatureWallet.sol` demonstrates these controls.
- **Regression evidence:** tests reject same-signature replay and cross-wallet replay, reject expiry and high-s signatures, verify failed payouts roll back the nonce, and block callback reentrancy.
- **Disposition:** retained only as a deliberately vulnerable teaching fixture.

## Positive observations

- The patched teaching vault applies effects before the external ETH transfer.
- The patched owner wallet checks `msg.sender` rather than `tx.origin`.
- The patched signature wallet binds owner-approved transfers to EIP-712 chain/contract domain, nonce and deadline; it rejects high-s signatures and blocks callback reentrancy.
- The adapter rejects zero/negative answers, stale/future timestamps, incomplete rounds, and unsupported decimal scales.
- Regression tests cover the exploit and patched behavior for both vulnerable examples.

## Verification and static-analysis evidence

GitHub Actions main-branch [run #53158622734](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53158622734) completed successfully on 2027-01-01 after the signature-replay case study was merged. Solidity 0.8.26 build and **27 Foundry tests passed, 0 failed**: three `tx.origin` tests, three reentrancy tests, nine signature-replay tests, and twelve oracle-adapter tests. Vulnerable-fixture deployment guard, gas report, Slither analysis, severity gate, and JSON artifact upload all passed. The CI workflow does not enforce a strict formatter gate.

The [Slither triage](SLITHER_TRIAGE.md) records 15 result entries across 102 detectors; the severity gate passed with no untriaged High/Medium findings. The signed-wallet arbitrary-recipient finding has a narrow exact-function allowlist because both recipient and amount are authenticated in the EIP-712 digest. Intentional vulnerabilities in the teaching fixtures remain isolated.

This is automated CI/static-analysis evidence for the recorded commit only. It is not a third-party audit, formal verification, or coverage guarantee. No on-chain deployment is claimed. The signature replay case study is scoped to the exact main-branch implementation and test commit; it has not received an independent review.

## Required before claiming production readiness

1. Run all unit and fuzz tests on pinned compiler and dependency versions.
2. Run static analysis and triage every result, including intentional findings in vulnerable fixtures.
3. Add integration and invariant tests for any production protocol using these examples.
4. Obtain an independent review from a qualified reviewer and publish its signed report.
5. Re-review material changes made after that review.

## Disclaimer

This document records a limited internal review. It is not an independent smart-contract audit, formal verification, investment advice, or guarantee that the code is free from vulnerabilities.
