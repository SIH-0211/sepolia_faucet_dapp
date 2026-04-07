// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Faucet {
    // Fixed amount to dispense
    uint256 public constant requestAmount = 0.01 ether;

    // Track the last time an address claimed to prevent abuse
    mapping(address => uint256) public lastClaimTime;

    // Receive function to allow the contract to accept incoming ETH
    receive() external payable {}

    // Fallback function 
    fallback() external payable {}

    // Function to claim exactly 0.01 ETH
    function claim() external {
        // 1. Checks
        require(address(this).balance >= requestAmount, "Insufficient faucet balance");
        require(block.timestamp >= lastClaimTime[msg.sender] + 1 days, "Can only claim once per day");

        // 2. Effects
        // We update the state BEFORE making the external call to avoid Reentrancy attacks
        lastClaimTime[msg.sender] = block.timestamp;

        // 3. Interactions
        // Secure ETH transfer using call
        (bool success, ) = msg.sender.call{value: requestAmount}("");
        require(success, "Transfer failed");
    }
}
