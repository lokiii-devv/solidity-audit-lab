// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {ReentrancyVault as VulnerableVault} from "../src/vulnerable/ReentrancyVault.sol";
import {ReentrancyVault as PatchedVault} from "../src/patched/ReentrancyVault.sol";

interface IVault {
    function deposit() external payable;
    function withdraw() external;
}

contract Reenterer {
    IVault public immutable vault;
    uint256 public calls;
    uint256 public immutable maxCalls;
    bool public nestedCallFailed;

    constructor(IVault vault_, uint256 maxCalls_) {
        vault = vault_;
        maxCalls = maxCalls_;
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw();
    }

    receive() external payable {
        if (calls < maxCalls) {
            ++calls;
            (bool ok,) = address(vault).call(abi.encodeCall(IVault.withdraw, ()));
            if (!ok) nestedCallFailed = true;
        }
    }
}

contract RejectingVaultUser {
    IVault public immutable vault;

    constructor(IVault vault_) {
        vault = vault_;
    }

    function deposit() external payable {
        vault.deposit{value: msg.value}();
    }

    function withdraw() external {
        vault.withdraw();
    }

    receive() external payable {
        revert("reject ETH");
    }
}

contract ReentrancyTest is Test {
    address internal donor = address(0xD0);
    VulnerableVault internal vulnerable;
    PatchedVault internal patched;

    function setUp() public {
        vulnerable = new VulnerableVault();
        patched = new PatchedVault();
        vm.deal(donor, 10 ether);
    }

    function test_ReentrancyDrainsMoreThanAttackerDeposit() public {
        vm.prank(donor);
        vulnerable.deposit{value: 5 ether}();

        Reenterer attacker = new Reenterer(IVault(address(vulnerable)), 2);
        vm.deal(address(attacker), 1 ether);
        uint256 beforeBalance = address(attacker).balance;
        attacker.attack{value: 1 ether}();

        assertEq(address(attacker).balance, beforeBalance + 3 ether);
        assertEq(address(vulnerable).balance, 3 ether);
        assertEq(vulnerable.credit(address(attacker)), 0);
    }

    function test_PatchedVaultBlocksNestedWithdrawal() public {
        vm.prank(donor);
        patched.deposit{value: 5 ether}();

        Reenterer attacker = new Reenterer(IVault(address(patched)), 2);
        vm.deal(address(attacker), 1 ether);
        uint256 beforeBalance = address(attacker).balance;
        attacker.attack{value: 1 ether}();

        assertEq(address(attacker).balance, beforeBalance + 1 ether);
        assertEq(address(patched).balance, 5 ether);
        assertTrue(attacker.nestedCallFailed());
        assertEq(patched.credit(address(attacker)), 0);
    }

    function test_PatchedVaultRestoresCreditWhenRecipientRejectsEther() public {
        RejectingVaultUser user = new RejectingVaultUser(IVault(address(patched)));
        vm.deal(address(user), 1 ether);
        user.deposit{value: 1 ether}();

        vm.expectRevert(PatchedVault.PaymentFailed.selector);
        user.withdraw();

        assertEq(patched.credit(address(user)), 1 ether);
        assertEq(address(patched).balance, 1 ether);
    }
}
