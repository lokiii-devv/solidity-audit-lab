# Security Policy

## Project status

Solidity Audit Lab is an educational security repository. It contains intentionally vulnerable fixtures alongside patched teaching examples. **It is not an audited product and its patched examples are not certified production components.**

## Supported review scope

Reports are welcome for the educational fixtures, patched companions, exploit proofs, oracle adapters, signature-validation examples, deployment scripts, and CI safety controls.

Files under `src/vulnerable/` are deliberately exploitable. Their behavior is intentional for teaching and is not a vulnerability in the repository's intended design. However, accidental inclusion of these fixtures in deployment scripts or unsafe changes to the deployment guard are in scope.

## Reporting a vulnerability

Please do not publish an exploitable vulnerability in a public issue before maintainers have had a reasonable opportunity to investigate. Use GitHub's private vulnerability reporting / Security Advisories for this repository if that feature is available. Otherwise, contact the repository owner privately through GitHub.

Include:
- Affected commit or file and the relevant function.
- Preconditions and a clear impact statement.
- A minimal Foundry proof of concept or reproducible steps.
- Any proposed mitigation, if known.

Do not include real private keys, seed phrases, or personal information in a report.

## Response and disclosure

This is a volunteer educational repository; no response-time SLA, bug bounty, or paid reward is offered. A report is not considered fixed until a remediation is merged and regression coverage is added. Coordinate public disclosure with maintainers where practical.

## Safe-use boundary

Never deploy or fund contracts under `src/vulnerable/`. Do not treat any patched teaching example as production-ready or rely on internal review notes, Foundry tests, or Slither output as an independent audit.
