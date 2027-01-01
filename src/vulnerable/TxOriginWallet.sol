// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice INTENTIONALLY VULNERABLE teaching fixture. Never deploy with real assets.
contract TxOriginWallet {
    address public immutable owner;

    error Unauthorized();
    error TransferFailed();

    constructor(address owner_) {
        owner = owner_;
    }

    receive() external payable {}

    /// @dev Vulnerability: tx.origin authorizes the top-level EOA, not the immediate caller.
    function withdraw(address payable recipient, uint256 amount) external {
        if (tx.origin != owner) revert Unauthorized();
        (bool ok,) = recipient.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
