// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleStorage {

    uint256 public storedValue;

    event ValueIncremented(uint256 newValue);
    event ValueDecremented(uint256 newValue);
    event ValueReset();

    function increment() public {
        storedValue += 1;
        emit ValueIncremented(storedValue);
    }

    function decrement() public {
        require(storedValue > 0, "Cannot go below zero");
        storedValue -= 1;
        emit ValueDecremented(storedValue);
    }

    function reset() public {
        storedValue = 0;
        emit ValueReset();
    }

    function getValue() public view returns (uint256) {
        return storedValue;
    }
}