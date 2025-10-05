// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract TimeLockFund {
    uint256 public _lockDurationInSeconds = 50;

    struct Lock {
        uint256 amount;
        uint256 unlockTime;
    }

    mapping(address => Lock) public userLocks;

    function lockFunds(uint256 _amount, address _user) external payable {
        require(userLocks[_user].amount == 0, "Already locked");

        userLocks[_user] = Lock({amount: _amount, unlockTime: block.timestamp + _lockDurationInSeconds});
    }

    function withdraw(address _user) external {
        Lock storage lock = userLocks[_user];
        require(lock.amount > 0, "No funds");
        require(block.timestamp >= lock.unlockTime, "Locked");

        uint256 amount = lock.amount;
        lock.amount = 0;
        payable(_user).transfer(amount);
    }

    function timeLeft() external view returns (uint256) {
        uint256 unlockTime = userLocks[msg.sender].unlockTime;
        if (block.timestamp >= unlockTime) return 0;
        return unlockTime - block.timestamp;
    }
}
