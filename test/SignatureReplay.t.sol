// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {ReplayableSignatureWallet} from "../src/vulnerable/ReplayableSignatureWallet.sol";
import {NonceBoundSignatureWallet} from "../src/patched/NonceBoundSignatureWallet.sol";

contract RejectingSignatureRecipient {
    receive() external payable {
        revert("reject ETH");
    }
}

contract ReenteringSignatureRecipient {
    NonceBoundSignatureWallet public immutable wallet;
    address payable public immutable finalRecipient;
    uint256 public immutable amount;
    uint256 public immutable deadline;
    bytes public nextSignature;
    bool public reentryAttempted;
    bool public reentryBlocked;

    constructor(
        NonceBoundSignatureWallet wallet_,
        address payable finalRecipient_,
        uint256 amount_,
        uint256 deadline_,
        bytes memory signature_
    ) {
        wallet = wallet_;
        finalRecipient = finalRecipient_;
        amount = amount_;
        deadline = deadline_;
        nextSignature = signature_;
    }

    receive() external payable {
        reentryAttempted = true;
        try wallet.execute(finalRecipient, amount, deadline, nextSignature) {
            reentryBlocked = false;
        } catch {
            reentryBlocked = true;
        }
    }
}

contract SignatureReplayTest is Test {
    uint256 internal constant OWNER_KEY = 0xA11CE;
    uint256 internal constant SECP256K1_GROUP_ORDER =
        0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364141;

    address internal owner;
    address payable internal recipient = payable(address(0xB0B));
    address internal attacker = address(0xCAFE);
    ReplayableSignatureWallet internal vulnerable;
    NonceBoundSignatureWallet internal patched;

    function setUp() public {
        owner = vm.addr(OWNER_KEY);
        vulnerable = new ReplayableSignatureWallet(owner);
        patched = new NonceBoundSignatureWallet(owner);
        vm.deal(address(vulnerable), 10 ether);
        vm.deal(address(patched), 10 ether);
    }

    function _vulnerableSignature(address payable to, uint256 amount)
        internal
        returns (bytes memory signature)
    {
        bytes32 structHash = keccak256(
            abi.encode(vulnerable.TRANSFER_TYPEHASH(), to, amount)
        );
        bytes32 digest = keccak256(
            abi.encodePacked("\x19Ethereum Signed Message:\n32", structHash)
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, digest);
        return abi.encodePacked(r, s, v);
    }

    function _typedSignature(
        NonceBoundSignatureWallet wallet,
        address payable to,
        uint256 amount,
        uint256 nonce_,
        uint256 deadline
    ) internal returns (bytes memory signature) {
        bytes32 structHash = keccak256(
            abi.encode(wallet.TRANSFER_TYPEHASH(), to, amount, nonce_, deadline)
        );
        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", wallet.domainSeparator(), structHash)
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, digest);
        return abi.encodePacked(r, s, v);
    }

    function test_ReplayableSignatureCanBeExecutedRepeatedly() public {
        bytes memory signature = _vulnerableSignature(recipient, 2 ether);

        vm.prank(attacker);
        vulnerable.execute(recipient, 2 ether, signature);
        vm.prank(attacker);
        vulnerable.execute(recipient, 2 ether, signature);

        assertEq(recipient.balance, 4 ether);
        assertEq(address(vulnerable).balance, 6 ether);
    }

    function test_PatchedWalletRejectsSameSignatureAfterNonceConsumed() public {
        uint256 deadline = block.timestamp + 1 days;
        bytes memory signature = _typedSignature(patched, recipient, 2 ether, 0, deadline);

        vm.prank(attacker);
        patched.execute(recipient, 2 ether, deadline, signature);
        assertEq(patched.nonce(), 1);

        vm.prank(attacker);
        vm.expectRevert(NonceBoundSignatureWallet.InvalidSignature.selector);
        patched.execute(recipient, 2 ether, deadline, signature);

        assertEq(recipient.balance, 2 ether);
        assertEq(address(patched).balance, 8 ether);
        assertEq(patched.nonce(), 1);
    }

    function test_PatchedWalletRejectsSignatureFromDifferentContractDomain() public {
        NonceBoundSignatureWallet secondWallet = new NonceBoundSignatureWallet(owner);
        vm.deal(address(secondWallet), 5 ether);
        uint256 deadline = block.timestamp + 1 days;
        bytes memory signature = _typedSignature(patched, recipient, 1 ether, 0, deadline);

        vm.prank(attacker);
        vm.expectRevert(NonceBoundSignatureWallet.InvalidSignature.selector);
        secondWallet.execute(recipient, 1 ether, deadline, signature);

        assertEq(recipient.balance, 0);
        assertEq(secondWallet.nonce(), 0);
    }

    function test_PatchedWalletRejectsExpiredSignature() public {
        uint256 deadline = block.timestamp - 1;
        bytes memory signature = _typedSignature(patched, recipient, 1 ether, 0, deadline);

        vm.prank(attacker);
        vm.expectRevert(NonceBoundSignatureWallet.ExpiredSignature.selector);
        patched.execute(recipient, 1 ether, deadline, signature);

        assertEq(patched.nonce(), 0);
    }

    function test_PatchedWalletRollsBackNonceWhenRecipientRejectsPayment() public {
        RejectingSignatureRecipient rejecting = new RejectingSignatureRecipient();
        uint256 deadline = block.timestamp + 1 days;
        bytes memory signature =
            _typedSignature(patched, payable(address(rejecting)), 1 ether, 0, deadline);

        vm.prank(attacker);
        vm.expectRevert(NonceBoundSignatureWallet.TransferFailed.selector);
        patched.execute(payable(address(rejecting)), 1 ether, deadline, signature);

        assertEq(patched.nonce(), 0);
        assertEq(address(patched).balance, 10 ether);
    }

    function test_PatchedWalletRejectsHighSNonCanonicalSignature() public {
        uint256 deadline = block.timestamp + 1 days;
        bytes memory signature = _typedSignature(patched, recipient, 1 ether, 0, deadline);
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
        bytes32 highS = bytes32(SECP256K1_GROUP_ORDER - uint256(s));
        uint8 highV = v == 27 ? 28 : 27;
        bytes memory malleable = abi.encodePacked(r, highS, highV);

        vm.prank(attacker);
        vm.expectRevert(NonceBoundSignatureWallet.InvalidSignature.selector);
        patched.execute(recipient, 1 ether, deadline, malleable);

        assertEq(patched.nonce(), 0);
    }

    function test_PatchedWalletBlocksSignatureReentrancyDuringPayout() public {
        uint256 deadline = block.timestamp + 1 days;
        address payable finalRecipient = payable(address(0x5150));
        bytes memory secondSignature =
            _typedSignature(patched, finalRecipient, 1 ether, 1, deadline);
        ReenteringSignatureRecipient reenterer = new ReenteringSignatureRecipient(
            patched, finalRecipient, 1 ether, deadline, secondSignature
        );
        bytes memory firstSignature =
            _typedSignature(patched, payable(address(reenterer)), 1 ether, 0, deadline);

        vm.prank(attacker);
        patched.execute(payable(address(reenterer)), 1 ether, deadline, firstSignature);

        assertTrue(reenterer.reentryAttempted());
        assertTrue(reenterer.reentryBlocked());
        assertEq(patched.nonce(), 1);
        assertEq(finalRecipient.balance, 0);
        assertEq(address(reenterer).balance, 1 ether);
    }
    function test_PatchedWalletRejectsSignatureAfterChainIdChanges() public {
        uint256 deadline = block.timestamp + 1 days;
        bytes memory signature = _typedSignature(patched, recipient, 1 ether, 0, deadline);

        vm.chainId(block.chainid + 1);
        vm.prank(attacker);
        vm.expectRevert(NonceBoundSignatureWallet.InvalidSignature.selector);
        patched.execute(recipient, 1 ether, deadline, signature);

        assertEq(patched.nonce(), 0);
        assertEq(recipient.balance, 0);
    }

    function test_PatchedWalletAcceptsSignatureAtExactDeadline() public {
        uint256 deadline = block.timestamp;
        bytes memory signature = _typedSignature(patched, recipient, 1 ether, 0, deadline);

        vm.prank(attacker);
        patched.execute(recipient, 1 ether, deadline, signature);

        assertEq(recipient.balance, 1 ether);
        assertEq(patched.nonce(), 1);
    }

}
