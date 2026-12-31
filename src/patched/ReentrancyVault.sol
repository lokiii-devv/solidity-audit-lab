// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice Minimal checks-effects-interactions example.
contract ReentrancyVault {
    mapping(address => uint256) public credit;

    error ZeroDeposit();
    error NothingToWithdraw();
    error PaymentFailed();

    function deposit() external payable {
        if (msg.value == 0) revert ZeroDeposit();
        credit[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = credit[msg.sender];
        if (amount == 0) revert NothingToWithdraw();

        // Effects before interaction: a callback observes zero credit.
        credit[msg.sender] = 0;

        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert PaymentFailed();
    }
}
