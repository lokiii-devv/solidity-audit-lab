# Initial Security Review — Solidity Audit Lab

**Review type:** repository-internal, manual source review plus test design  
**Status:** preliminary; not an independent audit or certification  
**Review date:** 2027-01-01  
**Scope:** `src/vulnerable/ReentrancyVault.sol`, `src/patched/ReentrancyVault.sol`, and `src/oracles/OracleAdapter.sol`  
**Out of scope:** deployment configuration, key management, external feed governance, economic design, compiler toolchain supply chain, and any code not listed above.

## Executive summary

The repository includes an intentionally vulnerable reentrancy example, a checks-effects-interactions variant, and a minimal Chainlink-compatible price adapter with freshness and answer validation. The vulnerable contract is deliberately exploitable and must never hold real assets. The patched withdrawal updates user credit before making the external call. The oracle adapter rejects non-positive answers, stale/future timestamps, incomplete rounds, and unsupported decimal scales.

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

## Positive observations

- The patched teaching vault applies effects before the external ETH transfer.
- The adapter rejects zero/negative answers, stale/future timestamps, and incomplete rounds.
- The fuzz test checks normalization over a range of positive feed answers.

## Verification status

GitHub Actions CI run #14 for commit `9b0bd90b1f34c77db416a4dc9922c3de175df0fc` completed successfully on 2027-01-01. It compiled with Solidity 0.8.26 and reported **8 tests passed, 0 failed**: 2 reentrancy tests and 6 oracle-adapter tests, including 256 fuzz runs for positive-answer normalization. Formatting, build, test, and gas-report steps completed successfully. The build includes the safe Base Sepolia deployment script and testnet mock-feed source.

Workflow: https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53025455441

No Slither output, coverage figure, independent audit, or on-chain deployment is claimed. This CI result applies only to the commit recorded above.

## Required before claiming production readiness

1. Run all unit and fuzz tests on the pinned compiler and dependency versions.
2. Run static analysis and triage every result, including intentional findings in the vulnerable fixture.
3. Add integration and invariant tests for any production protocol using this adapter.
4. Obtain an independent review from a qualified reviewer and publish its signed report.
5. Re-review all changes made after that review.

## Disclaimer

This document records a limited repository-internal review. It is not an independent smart-contract audit, formal verification, investment advice, or guarantee that the code is free from vulnerabilities.
