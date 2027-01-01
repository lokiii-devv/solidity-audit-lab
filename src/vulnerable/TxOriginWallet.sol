// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice INTENTIONALLY VULNERABLE teaching fixture. Never deploy with real assets.
contract TxOriginWallet {
    address public immutable owner;

    error Unauthorized();
    error TransferFailed();
    error InvalidAddress();

    constructor(address owner_) {
        if (owner_ == address(0)) revert InvalidAddress();
        owner = owner_;
    }

    receive() external payable {}

    /// @dev Vulnerability: tx.origin authorizes the top-level EOA, not the immediate caller.
    function withdraw(address payable recipient, uint256 amount) external {
        if (recipient == address(0)) revert InvalidAddress();
        if (tx.origin != owner) revert Unauthorized();
        (bool ok,) = recipient.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
