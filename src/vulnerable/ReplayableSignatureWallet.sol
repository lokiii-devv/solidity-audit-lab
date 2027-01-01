// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice INTENTIONALLY VULNERABLE teaching fixture. Never deploy or fund.
/// @dev The signed payload has no nonce, deadline, chain domain, or verifying-contract domain.
contract ReplayableSignatureWallet {
    address public immutable owner;

    error InvalidRecipient();
    error InvalidSignature();
    error InvalidSignatureLength();
    error TransferFailed();

    bytes32 public constant TRANSFER_TYPEHASH =
        keccak256("Transfer(address recipient,uint256 amount)");

    constructor(address owner_) {
        if (owner_ == address(0)) revert InvalidRecipient();
        owner = owner_;
    }

    receive() external payable {}

    function execute(address payable recipient, uint256 amount, bytes calldata signature) external {
        if (recipient == address(0)) revert InvalidRecipient();
        bytes32 structHash = keccak256(abi.encode(TRANSFER_TYPEHASH, recipient, amount));
        bytes32 digest = keccak256(
            abi.encodePacked("\x19Ethereum Signed Message:\n32", structHash)
        );
        if (_recover(digest, signature) != owner) revert InvalidSignature();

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
        signer = ecrecover(digest, v, r, s);
    }
}
