// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {TxOriginWallet} from "../src/vulnerable/TxOriginWallet.sol";
import {OwnerWallet} from "../src/patched/OwnerWallet.sol";

contract TxOriginForwarder {
    function drain(TxOriginWallet wallet, address payable recipient) external {
        wallet.withdraw(recipient, address(wallet).balance);
    }

    function attackPatched(OwnerWallet wallet, address payable recipient) external {
        wallet.withdraw(recipient, address(wallet).balance);
    }
}

contract TxOriginTest is Test {
    address internal owner = address(0xA11CE);
    address payable internal attacker = payable(address(0xB0B));
    TxOriginWallet internal vulnerable;
    OwnerWallet internal patched;
    TxOriginForwarder internal forwarder;

    function setUp() public {
        vulnerable = new TxOriginWallet(owner);
        patched = new OwnerWallet(owner);
        forwarder = new TxOriginForwarder();
        vm.deal(address(vulnerable), 5 ether);
        vm.deal(address(patched), 5 ether);
    }

    function test_TxOriginAuthorizationCanBePhishedThroughForwarder() public {
        vm.prank(owner, owner);
        forwarder.drain(vulnerable, attacker);

        assertEq(attacker.balance, 5 ether);
        assertEq(address(vulnerable).balance, 0);
    }

    function test_PatchedWalletRejectsForwardedWithdrawal() public {
        vm.prank(owner, owner);
        vm.expectRevert(OwnerWallet.Unauthorized.selector);
        forwarder.attackPatched(patched, attacker);

        assertEq(attacker.balance, 0);
        assertEq(address(patched).balance, 5 ether);
    }

    function test_PatchedWalletAllowsDirectOwnerWithdrawal() public {
        vm.prank(owner);
        patched.withdraw(attacker, 2 ether);

        assertEq(attacker.balance, 2 ether);
        assertEq(address(patched).balance, 3 ether);
    }
}
