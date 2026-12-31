# Solidity Audit Lab

A hands-on smart-contract security repository with intentionally vulnerable fixtures, exploit PoCs, safer variants, oracle validation examples, and written review notes.

> **Status:** reentrancy lab and oracle adapter are implemented. GitHub Actions CI run #7 completed successfully: formatting, build, 8 unit/fuzz tests, and gas-report steps passed. The included report is an internal preliminary review, not independent audit sign-off.

## Implemented case studies

| Case | Included implementation | Evidence |
|---|---|---|
| Reentrancy | Vulnerable ETH vault and checks-effects-interactions variant | Exploit and regression tests |
| Oracle validation | Chainlink-compatible adapter with freshness, round, timestamp, positive-answer, and decimal checks | Unit and fuzz tests |

Future case studies: oracle manipulation economics, flash-loan composition, signature replay, access-control mistakes, and precision/rounding issues.

## Repository layout

```text
src/
  vulnerable/
  patched/
  oracles/
test/
audits/
  INITIAL_SECURITY_REVIEW.md
.github/workflows/
```

## Build and test

```bash
forge install foundry-rs/forge-std --no-commit
forge fmt
forge build --sizes
forge test -vvv
forge test --gas-report
```

The CI workflow formats, builds, runs unit/fuzz tests, and collects a gas report. [Successful run #7](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53024071718) used Solidity 0.8.26 and reported 8 passed / 0 failed, including 256 fuzz runs.

## Preliminary security review

Read [audits/INITIAL_SECURITY_REVIEW.md](audits/INITIAL_SECURITY_REVIEW.md). It records a confirmed reentrancy exploit in the intentionally vulnerable fixture, the patched checks-effects-interactions behavior, and the oracle adapter's feed-suitability limitation.

The report is deliberately scoped. It does not audit unrelated protocols, does not certify the patched sample as production-ready, and is not a third-party audit.

## Safety note

The vulnerable contracts are educational PoC fixtures. Never fund or deploy them with real assets. Static analysis and tests do not replace independent review, economic threat modeling, and production controls.

## License

MIT
