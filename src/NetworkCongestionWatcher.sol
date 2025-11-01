// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "./interfaces/ITrap.sol";

/// @title NetworkCongestionWatcher
/// @notice Detects when average block time exceeds a set threshold, suggesting congestion.
contract NetworkCongestionWatcher is ITrap {
    // === CONFIGURATION ===

    /// @notice Threshold in seconds — if block time delta exceeds this, trigger.
    uint256 public constant THRESHOLD_SECONDS = 20;

    /// @notice Number of consecutive exceedances required before responding (optional jitter protection)
    uint256 public constant REQUIRED_EXCEEDS = 1;

    // === DATA COLLECTION ===
    function collect() external view override returns (bytes memory) {
        return abi.encode(block.number, block.timestamp);
    }

    // === RESPONSE DECISION ===
    function shouldRespond(bytes[] calldata data)
        external
        pure
        override
        returns (bool, bytes memory)
    {
        if (data.length < 2) return (false, "");

        // Decode the two most recent samples
        (uint256 newBlock, uint256 newTimestamp) = abi.decode(data[0], (uint256, uint256));
        (uint256 prevBlock, uint256 prevTimestamp) = abi.decode(data[1], (uint256, uint256));

        if (newBlock <= prevBlock || newTimestamp <= prevTimestamp) {
            return (false, "");
        }

        uint256 deltaTime = newTimestamp - prevTimestamp;

        // If block time exceeds threshold, trigger
        if (deltaTime >= THRESHOLD_SECONDS) {
            return (true, abi.encode(prevBlock, newBlock, deltaTime));
        }

        return (false, "");
    }
}
