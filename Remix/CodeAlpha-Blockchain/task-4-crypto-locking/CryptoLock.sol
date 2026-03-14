// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CryptoLock {

    struct Deposit {
        uint256 amount;      // Total Ether locked (in wei)
        uint256 unlockTime;  // Unix timestamp after which withdrawal is allowed
    }

    mapping(address => Deposit) private deposits;

    uint256 public constant MIN_LOCK_DURATION = 60;

    event Deposited(
        address indexed user,
        uint256 amount,
        uint256 unlockTime
    );

    event Withdrawn(
        address indexed user,
        uint256 amount
    );

    function deposit(uint256 lockDurationSeconds) external payable {

        require(msg.value > 0, "Deposit amount must be greater than zero");

        require(
            lockDurationSeconds >= MIN_LOCK_DURATION,
            "Lock duration must be at least 60 seconds"
        );

        uint256 newUnlockTime = block.timestamp + lockDurationSeconds;

        Deposit storage userDeposit = deposits[msg.sender];

        userDeposit.amount += msg.value;

        if (newUnlockTime > userDeposit.unlockTime) {
            userDeposit.unlockTime = newUnlockTime;
        }

        emit Deposited(msg.sender, msg.value, userDeposit.unlockTime);
    }

    function withdraw() external {

        Deposit storage userDeposit = deposits[msg.sender];

        require(userDeposit.amount > 0, "No balance to withdraw");

        require(
            block.timestamp >= userDeposit.unlockTime,
            "Funds are still locked"
        );

        uint256 amountToSend = userDeposit.amount;

        userDeposit.amount     = 0;
        userDeposit.unlockTime = 0;

        (bool success, ) = msg.sender.call{value: amountToSend}("");
        require(success, "Withdrawal transfer failed");

        emit Withdrawn(msg.sender, amountToSend);
    }

    function getMyDeposit()
        external
        view
        returns (
            uint256 amount,
            uint256 unlockTime,
            bool    isLocked,
            uint256 timeLeft
        )
    {
        Deposit storage userDeposit = deposits[msg.sender];

        bool locked = block.timestamp < userDeposit.unlockTime;
        uint256 remaining = 0;

        if (locked) {
            remaining = userDeposit.unlockTime - block.timestamp;
        }

        return (
            userDeposit.amount,
            userDeposit.unlockTime,
            locked,
            remaining
        );
    }

    function getDepositOf(address user)
        external
        view
        returns (
            uint256 amount,
            uint256 unlockTime,
            bool    isLocked,
            uint256 timeLeft
        )
    {
        Deposit storage userDeposit = deposits[user];

        bool locked = block.timestamp < userDeposit.unlockTime;
        uint256 remaining = 0;

        if (locked) {
            remaining = userDeposit.unlockTime - block.timestamp;
        }

        return (
            userDeposit.amount,
            userDeposit.unlockTime,
            locked,
            remaining
        );
    }

    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}