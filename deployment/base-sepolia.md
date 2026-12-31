# Solidity Audit Lab — Base Sepolia demonstration

The manual deployment script publishes a small **test-only** showcase:

- Patched reentrancy vault (checks-effects-interactions).
- Mutable mock 8-decimal price feed.
- Oracle adapter with 1-hour max age.

**The intentionally vulnerable vault is never deployed by this workflow.** The mock feed is mutable by the deployer and is not an external production oracle. This deployment demonstrates bytecode and wiring only; it is not a production application.

## Configure

Create a fresh test-only wallet, fund it with Base Sepolia ETH, and add these repository Actions secrets:

- `BASE_SEPOLIA_RPC_URL`
- `TESTNET_DEPLOYER_PRIVATE_KEY`

Never use a mainnet private key or commit a populated `.env`.

## Deploy locally

```bash
forge install foundry-rs/forge-std --no-commit
forge fmt
forge build
forge test -vvv
source .env
forge script script/DeployAuditLabBaseSepolia.s.sol:DeployAuditLabBaseSepolia \
  --rpc-url "$BASE_SEPOLIA_RPC_URL" --broadcast -vvvv
```

The script prints deployed addresses and Foundry writes the broadcast transaction record under `broadcast/84532/`.

## Verification record

After deployment, verify bytecode and constructor state on BaseScan, then add addresses, transaction hashes, block number, and explorer links here. No deployment is claimed until those references are available.
