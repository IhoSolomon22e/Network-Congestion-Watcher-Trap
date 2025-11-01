// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title NetworkCongestionResponse
/// @notice Logs detected congestion events.
contract NetworkCongestionResponse {
    event CongestionDetected(
        uint256 prevBlock,
        uint256 newBlock,
        uint256 delaySeconds
    );

    function respondToCongestion(
        uint256 prevBlock,
        uint256 newBlock,
        uint256 delaySeconds
    ) external {
        emit CongestionDetected(prevBlock, newBlock, delaySeconds);
    }
}
