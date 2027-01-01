# Lab authoring and safety standard

## Required structure for every case study

1. **Learning objective:** one precise vulnerability class or security property.
2. **Threat model:** assets, actors, assumptions, preconditions, and trust boundaries.
3. **Vulnerable fixture:** isolated under `src/vulnerable/`, clearly labeled, and never imported by deployable code.
4. **Exploit proof:** deterministic local Foundry test showing the failure mode.
5. **Patched companion:** isolated under `src/patched/` and implementing the chosen mitigation.
6. **Regression proof:** a test demonstrating the corresponding exploit path no longer succeeds.
7. **Limitations:** explain what the patch does not protect against.
8. **Static-analysis triage:** distinguish intentional fixture findings from findings in patched/example code.
9. **Reproduction:** exact commands, compiler version, dependency versions, and expected test names.

## Safety rules

- Never deploy or fund vulnerable fixtures.
- Never reference vulnerable fixture artifacts from deployment scripts.
- Use local mocks and test-only balances for exploit proofs.
- Do not describe a patched teaching example as audited or production-ready.
- Avoid exploit instructions against live third-party contracts; demonstrations must remain in isolated local tests.
- A new lab is not complete until both exploit and regression tests exist.

## Current scope boundaries

The existing labs cover reentrancy, `tx.origin` authorization, signature replay, and oracle response validation. The oracle adapter's response checks do not establish that a particular feed is economically suitable, and it does not provide L2 sequencer uptime protection. Any new case study must state its own chain, oracle, token, and application assumptions rather than inheriting a false universal-security claim.
