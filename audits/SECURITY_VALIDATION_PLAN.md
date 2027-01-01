# Solidity Audit Lab Validation Plan

**Status:** Educational validation plan — not an audit report.  
**Baseline reviewed:** `main` commit `71509cd683ca06cbe6751357512f89fb636348a9` (2027-01-01).  
**Deployment status:** No on-chain deployment is evidenced by this document.

## Safety boundary

This repository intentionally contains vulnerable teaching fixtures. They must remain isolated from deployment scripts and must never be deployed with real assets. Only explicitly patched educational examples may be considered for a testnet demonstration. Mainnet deployment is unnecessary for this learning repository.

## Required validation matrix

| Topic | Required behaviour | Evidence to add |
|---|---|---|
| Reentrancy | Show exploit against vulnerable fixture and prevention in patched implementation | Paired tests; assert attacker cannot drain patched vault |
| Authorization | Demonstrate tx.origin phishing and msg.sender-based fix | Forwarder-based exploit test and patched negative test |
| Oracle validation | Reject negative, stale, future, incomplete and malformed feed data | Unit/fuzz tests covering every guard and decimals |
| Access control | Unauthorized owner/admin calls fail | Negative tests for each privileged function |
| Asset accounting | Deposits, withdrawals, rounding and failed external calls | Invariant and atomic-revert tests |
| Fixture isolation | Vulnerable examples cannot be selected by deployment scripts | Script allowlist test / CI grep or explicit import allowlist |
| Documentation | Every example states threat, exploit preconditions, impact and mitigation | Reviewed lesson template |

## Safe testnet demo

If a public demonstration is useful, deploy only patched contracts and mock feeds to Base Sepolia. Verify source and publish addresses, chain ID, transaction hashes and constructor arguments. Never deploy vulnerable PoCs, even for demonstration.

## Review and evidence workflow

1. Keep vulnerable and patched examples clearly separated.
2. Run unit/fuzz tests and static analysis; explain intentional detector results on vulnerable fixtures.
3. Ask an independent reviewer to validate the exploit reproductions and patched fixes; disclose reviewer identity and independence.
4. Publish findings and retest evidence without describing self-review as an external audit.
5. Preserve exact CI run links and commit SHAs.

## Evidence log

- Latest previously checked CI: [run #62](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53114648980) — successful; 12 tests.
- Independent external audit: **not completed**.
- On-chain deployment: **not completed**.
