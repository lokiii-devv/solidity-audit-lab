// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IAggregatorV3} from "../oracles/OracleAdapter.sol";

/// @notice Mutable mock feed for testnet demonstrations only.
contract TestnetFeed is IAggregatorV3 {
    uint8 public constant override decimals = 8;
    uint80 public roundId = 1;
    int256 public answer;
    uint256 public startedAt;
    uint256 public updatedAt;
    uint80 public answeredInRound = 1;
    address public immutable owner;

    error NotOwner();
    error InvalidAnswer();

    event AnswerUpdated(int256 current, uint80 indexed roundId, uint256 updatedAt);

    constructor(int256 initialAnswer) {
        if (initialAnswer <= 0) revert InvalidAnswer();
        owner = msg.sender;
        answer = initialAnswer;
        startedAt = block.timestamp;
        updatedAt = block.timestamp;
    }

    function setAnswer(int256 answer_) external {
        if (msg.sender != owner) revert NotOwner();
        if (answer_ <= 0) revert InvalidAnswer();
        ++roundId;
        answer = answer_;
        startedAt = block.timestamp;
        updatedAt = block.timestamp;
        answeredInRound = roundId;
        emit AnswerUpdated(answer_, roundId, updatedAt);
    }

    function latestRoundData()
        external
        view
        override
        returns (uint80, int256, uint256, uint256, uint80)
    {
        return (roundId, answer, startedAt, updatedAt, answeredInRound);
    }
}
