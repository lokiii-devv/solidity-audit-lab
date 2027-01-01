// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice Safer EIP-712 example with domain separation, sequential nonces and deadlines.
contract NonceBoundSignatureWallet {
    address public immutable owner;
    uint256 public nonce;
    bool private entered;

    error InvalidOwner();
    error InvalidRecipient();
    error InvalidSignature();
    error InvalidSignatureLength();
    error ExpiredSignature();
    error TransferFailed();
    error ReentrantCall();

    bytes32 public constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );
    bytes32 public constant TRANSFER_TYPEHASH = keccak256(
        "Transfer(address recipient,uint256 amount,uint256 nonce,uint256 deadline)"
    );
    bytes32 public constant NAME_HASH = keccak256("AuditLabSignatureWallet");
    bytes32 public constant VERSION_HASH = keccak256("1");
    uint256 private constant SECP256K1_HALF_ORDER =
        0x7fffffffffffffffffffffffffffffff5d576e7357a4501ddfe92f46681b20a0;

    constructor(address owner_) {
        if (owner_ == address(0)) revert InvalidOwner();
        owner = owner_;
    }

    receive() external payable {}

    modifier nonReentrant() {
        if (entered) revert ReentrantCall();
        entered = true;
        _;
        entered = false;
    }

    function domainSeparator() public view returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                NAME_HASH,
                VERSION_HASH,
                block.chainid,
                address(this)
            )
        );
    }

    function execute(
        address payable recipient,
        uint256 amount,
        uint256 deadline,
        bytes calldata signature
    ) external nonReentrant {
        if (recipient == address(0)) revert InvalidRecipient();
        if (block.timestamp > deadline) revert ExpiredSignature();

        bytes32 structHash = keccak256(
            abi.encode(TRANSFER_TYPEHASH, recipient, amount, nonce, deadline)
        );
        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", domainSeparator(), structHash)
        );
        if (_recover(digest, signature) != owner) revert InvalidSignature();

        // Consume the signature before making the external call. A failed payment
        // reverts atomically and restores the nonce.
        ++nonce;
        (bool ok,) = recipient.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }

    function _recover(bytes32 digest, bytes calldata signature) private pure returns (address signer) {
        if (signature.length != 65) revert InvalidSignatureLength();
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := calldataload(signature.offset)
            s := calldataload(add(signature.offset, 32))
            v := byte(0, calldataload(add(signature.offset, 64)))
        }
        if (uint256(s) > SECP256K1_HALF_ORDER || (v != 27 && v != 28)) {
            revert InvalidSignature();
        }
        signer = ecrecover(digest, v, r, s);
    }
}
