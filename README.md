# Solidity Audit Lab

A hands-on smart-contract security repository with intentionally vulnerable fixtures, exploit PoCs, safer variants, oracle validation examples, and written review notes.

> **Status:** reentrancy, `tx.origin` authorization, and oracle-validation case studies are implemented. GitHub Actions run [#55](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53114461324) passed build, 12 unit/fuzz tests, gas reporting, and Slither artifact upload. A safe Base Sepolia demo deployment workflow is published; no on-chain deployment or independent audit is claimed.

## Implemented case studies

| Case | Included implementation | Evidence |
|---|---|---|
| Reentrancy | Vulnerable ETH vault and checks-effects-interactions variant | Exploit and regression tests |
| Oracle validation | Chainlink-compatible adapter with freshness, round, timestamp, positive-answer, and decimal checks | Unit and fuzz tests |
| `tx.origin` authorization | Vulnerable wallet and `msg.sender`-based owner-only variant | Forwarder phishing PoC and regression tests |

Future case studies: oracle manipulation economics, flash-loan composition, signature replay, and precision/rounding issues.

## Repository layout

```text
src/
  vulnerable/
  patched/
  oracles/
  testnet/
test/
audits/
  INITIAL_SECURITY_REVIEW.md
.github/workflows/
deployment/
```

## Build and test

```bash
forge install foundry-rs/forge-std --no-commit
forge fmt
forge build --sizes
forge test -vvv
forge test --gas-report
```

The CI workflow builds, runs unit/fuzz tests, collects a gas report, and uploads a Slither JSON report. [Latest successful run #55](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53114461324) used Solidity 0.8.26 and reported 12 passed / 0 failed. This includes three `tx.origin` phishing/regression tests, two reentrancy tests, and seven oracle-adapter tests.

## Preliminary security review

Read [audits/INITIAL_SECURITY_REVIEW.md](audits/INITIAL_SECURITY_REVIEW.md) and [audits/SLITHER_TRIAGE.md](audits/SLITHER_TRIAGE.md). The [independent review scope](audits/EXTERNAL_REVIEW_SCOPE.md) defines what an external reviewer should cover. The confirmed High reentrancy detector result is isolated to the deliberately vulnerable fixture. The `tx.origin` case study is intentionally vulnerable and demonstrates why authorization must use the immediate caller; its patched companion checks `msg.sender`.

The report is deliberately scoped. It does not audit unrelated protocols, does not certify the patched sample as production-ready, and is not a third-party audit. See [the independent review scope](audits/EXTERNAL_REVIEW_SCOPE.md) for an external reviewer brief.

## Base Sepolia demonstration

A manual deployment workflow is provided in [deployment/base-sepolia.md](deployment/base-sepolia.md), with a [deployment evidence template](deployment/RECORD_TEMPLATE.md). It deploys only the patched vault, a mutable mock feed, and the oracle adapter. The intentionally vulnerable vault is deliberately excluded from deployment.

The workflow requires repository secrets `BASE_SEPOLIA_RPC_URL` and `TESTNET_DEPLOYER_PRIVATE_KEY`. Use a fresh test-only wallet and never commit or share its private key. No deployment address or transaction hash is published yet.

## Safety note

The vulnerable contracts are educational PoC fixtures. Never fund or deploy them with real assets. Static analysis and tests do not replace independent review, economic threat modeling, and production controls.

## License

MIT
