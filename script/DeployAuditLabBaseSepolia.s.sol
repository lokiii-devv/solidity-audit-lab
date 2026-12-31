// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Script, console2} from "forge-std/Script.sol";
import {ReentrancyVault} from "../src/patched/ReentrancyVault.sol";
import {OracleAdapter, IAggregatorV3} from "../src/oracles/OracleAdapter.sol";
import {TestnetFeed} from "../src/testnet/TestnetFeed.sol";

/// @notice Deploys safe demonstration contracts only. Never deploy the vulnerable fixture.
contract DeployAuditLabBaseSepolia is Script {
    function run()
        external
        returns (ReentrancyVault patchedVault, TestnetFeed mockFeed, OracleAdapter adapter)
    {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);

        vm.startBroadcast(deployerKey);
        patchedVault = new ReentrancyVault();
        mockFeed = new TestnetFeed(2_000e8);
        adapter = new OracleAdapter(IAggregatorV3(address(mockFeed)), 1 hours);
        vm.stopBroadcast();

        console2.log("PatchedReentrancyVault", address(patchedVault));
        console2.log("MutableTestnetFeed", address(mockFeed));
        console2.log("OracleAdapter", address(adapter));
        console2.log("Owner", deployer);
    }
}
