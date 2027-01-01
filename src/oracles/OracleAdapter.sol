// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

interface IAggregatorV3 {
    function decimals() external view returns (uint8);
    function latestRoundData()
        external
        view
        returns (uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound);
}

/// @notice Minimal Chainlink-compatible adapter. Feed selection and economic suitability
/// remain deployment/configuration responsibilities.
contract OracleAdapter {
    error InvalidConfiguration();
    error InvalidRound();
    error NonPositiveAnswer();
    error StalePrice();
    error FutureTimestamp();
    error UnsupportedDecimals();
    error PriceOverflow();

    IAggregatorV3 public immutable feed;
    uint32 public immutable maxAge;
    uint8 public immutable feedDecimals;

    constructor(IAggregatorV3 feed_, uint32 maxAge_) {
        if (address(feed_) == address(0) || maxAge_ == 0) revert InvalidConfiguration();
        uint8 decimals_ = feed_.decimals();
        if (decimals_ > 18) revert UnsupportedDecimals();
        feed = feed_;
        maxAge = maxAge_;
        feedDecimals = decimals_;
    }

    /// @return price18 Feed answer normalized to 18 decimal places.
    function getPrice() external view returns (uint256 price18) {
        (uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound) =
            feed.latestRoundData();

        if (
            roundId == 0 || answeredInRound < roundId || startedAt == 0 || updatedAt == 0
                || startedAt > block.timestamp
        ) revert InvalidRound();
        if (answer <= 0) revert NonPositiveAnswer();
        if (updatedAt > block.timestamp) revert FutureTimestamp();
        if (block.timestamp - updatedAt > maxAge) revert StalePrice();

        uint256 multiplier = 10 ** (18 - feedDecimals);
        uint256 unsignedAnswer = uint256(answer);
        if (unsignedAnswer > type(uint256).max / multiplier) revert PriceOverflow();
        return unsignedAnswer * multiplier;
    }
}
