// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {OracleAdapter, IAggregatorV3} from "../src/oracles/OracleAdapter.sol";

contract MockFeed is IAggregatorV3 {
    uint8 public override decimals = 8;
    uint80 public roundId = 1;
    int256 public answer = 2_000e8;
    uint256 public startedAt;
    uint256 public updatedAt;
    uint80 public answeredInRound = 1;

    constructor() {
        startedAt = block.timestamp;
        updatedAt = block.timestamp;
    }

    function setRound(int256 answer_, uint256 updatedAt_, uint80 round_, uint80 answered_) external {
        answer = answer_;
        updatedAt = updatedAt_;
        startedAt = updatedAt_;
        roundId = round_;
        answeredInRound = answered_;
    }

    function setStartedAt(uint256 startedAt_) external {
        startedAt = startedAt_;
    }

    function setUpdatedAt(uint256 updatedAt_) external {
        updatedAt = updatedAt_;
    }

    function setDecimals(uint8 decimals_) external {
        decimals = decimals_;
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

contract OracleAdapterTest is Test {
    MockFeed internal feed;
    OracleAdapter internal adapter;

    function setUp() public {
        feed = new MockFeed();
        adapter = new OracleAdapter(feed, 1 hours);
    }

    function test_NormalizesEightDecimalFeedToEighteen() public view {
        assertEq(adapter.getPrice(), 2_000e18);
    }

    function testFuzz_NormalizesPositiveAnswer(uint64 raw) public {
        vm.assume(raw > 0);
        feed.setRound(int256(uint256(raw)), block.timestamp, 2, 2);
        assertEq(adapter.getPrice(), uint256(raw) * 1e10);
    }

    function test_RevertsOnStalePrice() public {
        vm.warp(2 days);
        feed.setRound(2_000e8, block.timestamp - 1 hours - 1, 2, 2);
        vm.expectRevert(OracleAdapter.StalePrice.selector);
        adapter.getPrice();
    }

    function test_RevertsOnNegativeAnswer() public {
        feed.setRound(-1, block.timestamp, 2, 2);
        vm.expectRevert(OracleAdapter.NonPositiveAnswer.selector);
        adapter.getPrice();
    }

    function test_RevertsOnIncompleteRound() public {
        feed.setRound(2_000e8, block.timestamp, 4, 3);
        vm.expectRevert(OracleAdapter.InvalidRound.selector);
        adapter.getPrice();
    }

    function test_RevertsOnZeroRoundId() public {
        feed.setRound(2_000e8, block.timestamp, 0, 0);
        vm.expectRevert(OracleAdapter.InvalidRound.selector);
        adapter.getPrice();
    }

    function test_RevertsOnZeroStartedAt() public {
        feed.setRound(2_000e8, block.timestamp, 2, 2);
        feed.setStartedAt(0);
        vm.expectRevert(OracleAdapter.InvalidRound.selector);
        adapter.getPrice();
    }

    function test_RevertsOnZeroUpdatedAt() public {
        feed.setUpdatedAt(0);
        vm.expectRevert(OracleAdapter.InvalidRound.selector);
        adapter.getPrice();
    }

    function test_RevertsOnFutureTimestamp() public {
        feed.setRound(2_000e8, block.timestamp + 1, 2, 2);
        // Keep startedAt valid so this specifically exercises updatedAt validation.
        feed.setStartedAt(block.timestamp);
        vm.expectRevert(OracleAdapter.FutureTimestamp.selector);
        adapter.getPrice();
    }

    function test_RevertsOnFutureStartedAt() public {
        feed.setStartedAt(block.timestamp + 1);
        vm.expectRevert(OracleAdapter.InvalidRound.selector);
        adapter.getPrice();
    }

    function test_RevertsWhenFeedDecimalsExceedEighteen() public {
        feed.setDecimals(19);
        vm.expectRevert(OracleAdapter.UnsupportedDecimals.selector);
        new OracleAdapter(feed, 1 hours);
    }

    function test_RevertsWhenNormalizedPriceWouldOverflow() public {
        feed.setDecimals(0);
        OracleAdapter lowDecimalAdapter = new OracleAdapter(feed, 1 hours);
        feed.setRound(type(int256).max, block.timestamp, 2, 2);

        vm.expectRevert(OracleAdapter.PriceOverflow.selector);
        lowDecimalAdapter.getPrice();
    }
}
