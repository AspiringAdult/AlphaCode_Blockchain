# SimpleStorage Smart Contract

> **CodeAlpha Blockchain Internship — Task 1**

A beginner-friendly Ethereum smart contract written in Solidity that stores
an integer on the blockchain and exposes functions to increment, decrement,
reset, and read that value.

## Features

- Store an unsigned integer (`uint256`) on the blockchain
- **Increment** the value by 1
- **Decrement** the value by 1 (protected against going below zero)
- **Reset** the value back to zero
- **Read** the value via a public variable or explicit getter
- Emits **events** on every state change for transparency and traceability

## Tech Stack

- **Language:** Solidity `^0.8.20`
- **IDE:** Remix IDE (remix.ethereum.org)
- **Network:** Ethereum (tested on Remix VM)

## Contract Overview
```solidity
uint256 public storedValue;   // The stored number

function increment() public   // +1
function decrement() public   // -1 (reverts if already 0)
function reset()     public   // back to 0
function getValue()  public view returns (uint256)  // read value
```

## Events

| Event | Emitted When |
|---|---|
| `ValueIncremented(uint256 newValue)` | `increment()` is called |
| `ValueDecremented(uint256 newValue)` | `decrement()` is called |
| `ValueReset()` | `reset()` is called |

## How to Run

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create a new file `SimpleStorage.sol` and paste the contract code
3. Compile with Solidity compiler `0.8.20`
4. Deploy using **Remix VM (Cancun)** environment
5. Interact with the deployed contract using the function buttons

## License

MIT