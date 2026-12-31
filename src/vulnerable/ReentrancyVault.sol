// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

/// @notice INTENTIONALLY VULNERABLE teaching example. Never fund on a public network.
contract ReentrancyVault {
    mapping(address => uint256) public credit;

    function deposit() external payable {
        require(msg.value != 0, "zero deposit");
        credit[msg.sender] += msg.value;
    }

    /// @dev Vulnerability: the external call happens before the balance is cleared.
    function withdraw() external {
        uint256 amount = credit[msg.sender];
        require(amount != 0, "nothing to withdraw");

        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "payment failed");

        credit[msg.sender] = 0;
    }
}
