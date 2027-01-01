# Solidity Audit Lab

A hands-on smart-contract security repository with intentionally vulnerable fixtures, exploit PoCs, safer teaching variants, signature-replay protections, oracle validation examples, and written review notes.

> **Status:** educational security lab covering reentrancy, `tx.origin` authorization, signature replay, and oracle-response validation. CI builds and tests the examples, runs Slither with a severity gate, and blocks vulnerable-fixture imports from Solidity deployment scripts. Main-branch CI [run #53158622734](https://github.com/lokiii-devv/solidity-audit-lab/actions/runs/53158622734) passed 27 Foundry tests, the vulnerable-fixture deployment guard, gas reporting, Slither and the severity gate. No independent audit or on-chain deployment is claimed.

## Implemented case studies

| Case | Vulnerable teaching fixture | Safer companion | Evidence |
|---|---|---|---|
| Reentrancy | ETH vault that performs the external call before clearing credit | Checks-effects-interactions vault | Exploit PoC and regression tests |
| Oracle response validation | No live feed or market-suitability guarantee is provided | Chainlink-compatible adapter with positive-answer, round, timestamp, freshness, and decimal checks | Unit and fuzz tests |
| Signature replay | Personal-sign transfer without nonce or domain separation | EIP-712 domain, chain/contract binding, nonce, deadline, low-s signature, and reentrancy lock | Replay exploit plus replay, cross-wallet, expiry, signature-malleability, payout-rollback and reentrancy tests |
| `tx.origin` authorization | Wallet with origin-based authorization | Owner wallet using `msg.sender` | Forwarder phishing PoC and regression tests |

Future topics such as oracle manipulation economics, flash-loan composition, and precision/rounding are not claimed as implemented.

## Safety boundary

- Contracts in `src/vulnerable/` are deliberately exploitable educational fixtures. Never deploy or fund them.
- Vulnerable fixtures must not be imported by Solidity deployment scripts.
- The CI workflow checks deployment-script imports and enforces Slither's severity gate.
- Only explicitly designated patched/testnet examples are included in the demo deployment script; this workflow has not been executed.
- Patched teaching examples are not certified production components.

## Repository layout

```text
src/
  vulnerable/   # intentionally exploitable; never deploy or fund
  patched/      # safer educational variants
  oracles/
  testnet/
test/
audits/
script/
.github/workflows/
deployment/
docs/
```

## Build and test

```bash
forge install foundry-rs/forge-std --no-commit
forge fmt
forge build --sizes
forge test -vvv
forge test --gas-report
python -m pip install --upgrade slither-analyzer
slither . --exclude-dependencies --fail-none --json slither-report.json
python script/ci/check_slither.py slither-report.json
```

The CI workflow compiles with Solidity 0.8.26, runs the Foundry test suite and gas report, checks that vulnerable fixtures are not imported by Solidity deployment scripts, runs Slither, enforces a severity gate, and uploads the JSON artifact. Expected high-impact findings in intentionally vulnerable teaching fixtures are not evidence that those fixtures are safe; the triage must be read alongside each lab.

## Signature replay case study

The new `ReplayableSignatureWallet` fixture demonstrates repeated execution of a signed transfer because it omits nonce, deadline, and EIP-712 domain separation. `NonceBoundSignatureWallet` demonstrates a safer pattern using chain ID + verifying-contract domain separation, sequential nonce, expiry, canonical low-s signatures, checks-effects-interactions and a reentrancy lock. See [signature replay tests](test/SignatureReplay.t.sol). Neither teaching contract is an audited production wallet.

## Security and authoring documentation

- [Initial internal security review](audits/INITIAL_SECURITY_REVIEW.md)
- [Slither static-analysis triage](audits/SLITHER_TRIAGE.md)
- [Independent review scope](audits/EXTERNAL_REVIEW_SCOPE.md)
- [Threat model](audits/THREAT_MODEL.md)
- [Lab authoring and safety standard](docs/LAB_AUTHORING_STANDARD.md)
- [Release-readiness register](docs/RELEASE_READINESS.md)

The oracle adapter validates response structure and freshness. It does not establish feed suitability for a specific asset or chain, does not protect against compromised upstream governance, and does not include generic L2 sequencer uptime protection.

## Base Sepolia demonstration

**Not performed.** The manual workflow and deployment evidence template are documented under `deployment/`. The workflow is limited to the patched vault, a mutable mock feed, and the oracle adapter. Intentionally vulnerable examples are excluded. Deployment and the interactive on-chain demonstration remain separate pending tasks.

## License

MIT
