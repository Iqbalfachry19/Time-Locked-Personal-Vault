// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PersonalVault {
    address public owner;
    uint256 public unlockTime;

    event Deposit(address indexed sender, uint256 amount);
    event Withdrawal(uint256 amount, uint256 timestamp);
    event LockExtended(uint256 newUnlockTime);

    error FundsLocked();
    error NotOwner();
    error InvalidUnlockTime();
    error NoBalance();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor(uint256 _unlockTime) payable {
        if (_unlockTime <= block.timestamp) revert InvalidUnlockTime();
        owner = msg.sender;
        unlockTime = _unlockTime;
    }

    receive() external payable {
        if (msg.sender != owner) revert NotOwner();
        emit Deposit(msg.sender, msg.value);
    }

    function deposit() external payable onlyOwner {
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw() external {
        if (block.timestamp < unlockTime) revert FundsLocked();
        if (msg.sender != owner) revert NotOwner();
        uint256 balance = address(this).balance;
        if (balance == 0) revert NoBalance();
        (bool success, ) = owner.call{value: balance}("");
        require(success, "ETH transfer failed");
        emit Withdrawal(balance, block.timestamp);
    }

    function extendLock(uint256 newTime) external onlyOwner {
        if (newTime <= unlockTime) revert InvalidUnlockTime();
        unlockTime = newTime;
        emit LockExtended(newTime);
    }
}
