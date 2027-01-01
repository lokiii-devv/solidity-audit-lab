# Release-readiness register — educational security lab

**Classification:** educational repository. It is not a production protocol and its patched examples are not certified production components.

## Implemented case studies

| Topic | Deliberately vulnerable fixture | Safer teaching companion | Verification |
|---|---|---|---|
| Reentrancy | ETH vault updates credit after callback | Checks-effects-interactions vault | Exploit PoC and regression test |
| Authorization | `tx.origin` wallet authorization | `msg.sender` owner authorization | Forwarder phishing PoC and regression tests |
| Oracle response validation | No intentionally vulnerable production oracle is supplied | Chainlink-compatible adapter validates answer, round, timestamps, freshness and decimals | Unit and fuzz tests |
| Signature replay | Signed transfer with no nonce or domain | EIP-712 chain/contract domain, nonce, deadline, low-s/v validation and reentrancy lock | 9 replay/edge-case tests |
| Signature replay | Signed transfer with no nonce or domain | EIP-712 chain/contract domain, nonce, deadline, low-s/v validation and reentrancy lock | 9 replay/edge-case tests |

## Fixture isolation policy

- Files below `src/vulnerable/` are intentionally exploitable teaching materials.
- Never deploy, fund, import, or reuse vulnerable fixtures as application components.
- Deployment scripts must only import the explicitly approved patched/testnet contracts.
- CI rejects vulnerable-fixture imports from Solidity deployment scripts.
- The Base Sepolia demo configuration is restricted to the patched vault and mock oracle components.
- Vulnerability PoCs should run only in local tests with mock balances and isolated test state.

## Residual risks

| Area | Current status | Required work |
|---|---|---|
| Patched examples | Demonstrate selected safer patterns only | Review compiler assumptions, integrations, access control, and operational behavior before reuse |
| Oracle adapter | Validates response structure and freshness | Select and verify feed identity, denomination, heartbeat, chain and governance for any application |
| L2 sequencer protection | Not built into the generic Audit Lab adapter | Add sequencer uptime and grace-period controls before use in an L2 lending context |
| Economic oracle manipulation | Not implemented | Add an application-specific threat model and manipulation-cost analysis |
| Test breadth | Unit/fuzz PoCs for included labs, including signature replay edge cases | Add stateful invariants and cross-contract composition tests for future labs |
| Independent review | Not obtained | Obtain an external review for any proposed production adaptation |

## CI evidence

Main-branch GitHub Actions [run #53158622734](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53158622734) passed build, 27 Foundry tests, vulnerable-fixture deployment guard, gas report, Slither over nine contracts/102 detectors, severity gate, and JSON artifact upload.

A clean pipeline does not mean the deliberately vulnerable fixtures are safe; expected High findings in those fixtures are part of the teaching purpose. It also does not certify the patched examples or replace an independent review.

## Release gates

- [x] Separate vulnerable fixtures from patched examples.
- [x] Include exploit/regression tests for the documented reentrancy and `tx.origin` cases.
- [x] Add a signature-replay case study with a nonce/domain/deadline-bound companion and deterministic replay, cross-domain, expiry, malleability, rollback and reentrancy tests.
- [x] Keep vulnerable fixtures out of Solidity deployment scripts through a CI guard.
- [x] Deploy workflow targets patched/testnet examples only (workflow not executed here).
- [x] Document oracle-adapter assumptions and the absence of generic L2 sequencer protection.
- [ ] Add application-specific L2 sequencer and feed configuration before using the adapter in an L2 protocol.
- [ ] Add stateful invariants for any new case study.
- [ ] Obtain independent review before any patched example is integrated into a real application.
- [ ] Deployment and interactive testnet demonstration (tracked separately and intentionally not performed in this work).

## Go/no-go statement

This repository is appropriate as an educational smart-contract security portfolio. The vulnerable examples are intentionally unsafe; the patched examples are teaching references, not plug-and-play production contracts.
