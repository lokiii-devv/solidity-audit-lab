// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice Minimal owner-controlled example using msg.sender authorization.
contract OwnerWallet {
    address public immutable owner;

    error Unauthorized();
    error TransferFailed();

    constructor(address owner_) {
        owner = owner_;
    }

    receive() external payable {}

    function withdraw(address payable recipient, uint256 amount) external {
        if (msg.sender != owner) revert Unauthorized();
        (bool ok,) = recipient.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
