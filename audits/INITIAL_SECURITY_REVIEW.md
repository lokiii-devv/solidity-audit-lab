# Initial Security Review — Solidity Audit Lab

**Review type:** repository-internal, manual source review plus test design  
**Status:** preliminary; not an independent audit or certification  
**Review date:** 2027-01-01  
**Scope:** `src/vulnerable/ReentrancyVault.sol`, `src/patched/ReentrancyVault.sol`, `src/oracles/OracleAdapter.sol`, `src/testnet/TestnetFeed.sol`, `src/vulnerable/TxOriginWallet.sol`, and `src/patched/OwnerWallet.sol`  
**Out of scope:** deployment configuration, key management, external feed governance, economic design, compiler toolchain supply chain, and any code not listed above.

## Executive summary

The repository includes an intentionally vulnerable reentrancy example and checks-effects-interactions variant, a `tx.origin` authorization phishing example and `msg.sender`-based correction, and a minimal Chainlink-compatible price adapter with freshness and answer validation. The vulnerable contract is deliberately exploitable and must never hold real assets. The patched withdrawal updates user credit before making the external call. The oracle adapter rejects non-positive answers, stale/future timestamps, incomplete rounds, and unsupported decimal scales.

This is a narrow teaching-project review. It is not a third-party audit, does not provide a security guarantee, and must not be represented as an audit of a production protocol.

## Findings

### LAB-001 — Reentrant withdrawal drains other depositors' ETH

- **Severity:** Critical (intentional vulnerable fixture only)
- **Location:** `src/vulnerable/ReentrancyVault.sol::withdraw`
- **Status:** Confirmed by design; regression PoC included.
- **Root cause:** the vault sends ETH before clearing `credit[msg.sender]`. A receiver can re-enter while its credit remains non-zero.
- **Impact:** repeated withdrawals can transfer ETH belonging to other depositors.
- **Reproduction:** `forge test --match-test test_ReentrancyDrainsMoreThanAttackerDeposit -vvv`
- **Remediation:** apply checks-effects-interactions and/or a well-reviewed reentrancy guard. The companion `src/patched/ReentrancyVault.sol` zeroes credit before calling the receiver; the regression test verifies the nested call cannot withdraw again.
- **Disposition:** retained only as a deliberately vulnerable teaching example.

### LAB-002 — Oracle adapter cannot establish feed suitability or governance safety

- **Severity:** Informational / deployment configuration risk
- **Location:** `src/oracles/OracleAdapter.sol`
- **Status:** Architectural limitation, not a demonstrated exploit in this adapter.
- **Description:** freshness and answer checks do not establish that a selected feed is economically appropriate for a particular asset, chain, market, or collateral policy. They also do not protect against a compromised or unsuitable upstream oracle.
- **Impact:** a correctly formatted but economically wrong feed can still produce unsafe downstream valuations.
- **Recommendation:** pin feed addresses per chain and asset; document feed decimals, heartbeat, deviation thresholds, sequencer assumptions where relevant, and owner/configuration controls. Add integration tests against the exact selected feed and downstream risk logic.

### LAB-003 — `tx.origin` authorization permits phishing through an intermediary\n\n- **Severity:** High (intentional vulnerable fixture only)\n- **Location:** `src/vulnerable/TxOriginWallet.sol::withdraw`\n- **Status:** Demonstrated by a forwarder-based exploit test.\n- **Root cause:** authorization checks `tx.origin`, allowing an untrusted intermediary contract to invoke the wallet when the owner is the transaction origin.\n- **Impact:** a malicious contract can induce an owner to interact with it and redirect wallet funds.\n- **Remediation:** authorize the immediate caller with `msg.sender`; the companion `src/patched/OwnerWallet.sol` demonstrates this check.\n- **Disposition:** retained only as a deliberately vulnerable teaching example.\n\n## Positive observations

- The patched teaching vault applies effects before the external ETH transfer.
- The adapter rejects zero/negative answers, stale/future timestamps, and incomplete rounds.
- The fuzz test checks normalization over a range of positive feed answers.

## Verification and static-analysis evidence\n\nThe additional `tx.origin` case study adds three regression tests: a successful phishing reproduction against the vulnerable wallet, rejection by the patched wallet when called through a forwarder, and a successful direct owner withdrawal. These tests require a new CI run; the historical run below predates this addition.

GitHub Actions run [#56](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53113669486) completed successfully on 2027-01-01. It compiled with Solidity 0.8.26 and reported **12 tests passed, 0 failed**: three `tx.origin` authorization tests, two reentrancy tests, and seven oracle-adapter tests. Build, unit/fuzz tests, gas report, Slither, and JSON artifact upload passed. The CI workflow performs a non-mutating whitespace/patch check; it does not claim a strict formatter gate.

Workflow: https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53113669486

The [Slither triage](SLITHER_TRIAGE.md) records four detector results: one High reentrancy finding confined to the intentionally vulnerable fixture, one Low timestamp-use warning for oracle freshness checks, and two Informational low-level-call notices for native ETH payouts. The Medium ignored-`startedAt` result and Low missing-event result from the earlier scan were addressed.

This is automated CI/static-analysis evidence for the recorded commit only. It is not a third-party audit, formal verification, or coverage guarantee. No on-chain deployment is claimed.

## Required before claiming production readiness

1. Run all unit and fuzz tests on the pinned compiler and dependency versions.
2. Run static analysis and triage every result, including intentional findings in the vulnerable fixture.
3. Add integration and invariant tests for any production protocol using this adapter.
4. Obtain an independent review from a qualified reviewer and publish its signed report.
5. Re-review all changes made after that review.

## Disclaimer

This document records a limited repository-internal review. It is not an independent smart-contract audit, formal verification, investment advice, or guarantee that the code is free from vulnerabilities.
