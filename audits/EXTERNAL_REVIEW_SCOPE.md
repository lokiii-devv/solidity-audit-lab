# Independent Review Scope — Solidity Audit Lab

**Status:** no independent audit has been completed or commissioned. This document is a reviewer brief for educational examples, not an audit certification.

## Review target

Review the exact commit supplied by the repository owner. Initial scope:

- Vulnerable and patched reentrancy examples under `src/vulnerable/` and `src/patched/`
- Vulnerable and patched `tx.origin` authorization examples
- Oracle adapter and testnet feed examples
- Exploit/regression tests under `test/`
- Internal security notes and deployment workflow

## Required focus areas

1. Confirm each vulnerable fixture demonstrates the stated weakness and is clearly marked unsafe.
2. Confirm each patched fixture addresses the intended issue without introducing a misleading security claim.
3. Validate the reentrancy and `tx.origin` proof-of-concept tests.
4. Review oracle round, freshness, timestamp, answer, and decimal handling.
5. Review testnet-only ownership/configuration assumptions.
6. Check documentation for accurate severity, scope, reproducibility, and limitations.

## Expected independent deliverables

- Reviewer identity and relevant experience.
- Exact commit hash and files reviewed.
- Methodology and tools/versions.
- Findings with severity, affected locations, impact, and reproducible proof of concept.
- Remediation recommendations and retest status.
- Explicit limitations and exclusions.
- Signed report or a verifiable public report URL.

This repository is a teaching lab, not a production protocol. Internal reviews, tests, and static-analysis results must not be represented as independent audits. Re-review material changes made after the reviewed commit.


## Additional case study added

The lab now includes an intentionally replayable signed-transfer wallet and a safer EIP-712 companion. A reviewer should verify domain separator encoding, chain/contract binding, nonce lifecycle, deadline boundary behavior, low-s/v checks, external-call rollback semantics and callback reentrancy. This addition is a teaching implementation, not an independent review.
