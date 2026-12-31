# Solidity Audit Lab

A practical smart-contract security lab containing intentionally vulnerable examples, exploit demonstrations, hardened alternatives, and concise audit write-ups.

> **Portfolio positioning:** Smart-contract security research and audit-practice lab covering vulnerability analysis, exploit reproduction, and remediation. The repository is educational; it does not represent a completed third-party audit.

## Learning objectives

- Recognize common Solidity failure modes and their preconditions.
- Build minimal, reproducible proof-of-concept tests.
- Compare vulnerable and patched implementations.
- Practice threat modeling, severity assessment, and remediation writing.
- Combine static analysis, fuzzing, and symbolic/formal techniques.

## Planned case studies

| Topic | Vulnerable pattern | Defensive focus |
|---|---|---|
| Reentrancy | External call before state update | Checks-effects-interactions, reentrancy guard |
| Oracle manipulation | Spot price trusted as collateral value | TWAP / robust external oracle, bounds |
| Flash-loan composition | Assumptions about transaction-local liquidity | Invariant and economic analysis |
| Access control | Missing or over-broad authorization | Least privilege, role separation |
| Signature replay | Missing domain / nonce / chain binding | EIP-712 domain and nonce handling |
| Precision loss | Unsafe rounding and unit conversion | Full-precision math and invariant tests |

## Repository layout

```text
src/
  vulnerable/
  patched/
test/
  exploits/
  properties/
audits/
  templates/
  findings/
scripts/
  analysis/
```

Each case study should include:
1. A short threat model and affected invariant.
2. The vulnerable contract and a minimal exploit PoC.
3. A patched implementation with regression tests.
4. Static-analysis output and relevant fuzz/formal checks.
5. A written finding with impact, likelihood, evidence, and remediation.

## Tooling

- Foundry for builds, unit tests, fuzz tests, and invariant tests.
- Slither for static analysis.
- Medusa for property-based smart-contract fuzzing.
- Halmos for symbolic/formal checks where suitable.

No single tool proves a contract secure. Tool output must be interpreted alongside manual review and economic reasoning.

## Quick start

```bash
forge build
forge test -vvv
slither .
```

## Reporting standard

**Current evidence:** this repository currently publishes the lab scope, case-study plan, and Foundry configuration. Vulnerable and patched implementations, executable exploit PoCs, completed audit reports, and tool output have not yet been published. Future findings will distinguish confirmed behavior from assumptions, include reproducible evidence, and avoid unsupported severity claims. This portfolio lab is not an audit certification or guarantee of security.

## License

MIT
