# CryptoLock — Personal Portfolio Time-Lock Smart Contract

> **CodeAlpha Blockchain Internship — Task 4**

A Solidity smart contract that allows users to lock their Ether for a
chosen duration. Withdrawals are blocked by the blockchain's own clock
until the lock period expires. Each user's funds are stored independently
and are fully self-custodied — only the depositor can withdraw their own funds.

## Features

- Deposit any amount of Ether with a custom lock duration (in seconds)
- Blockchain-enforced time-lock using `block.timestamp`
- Withdrawal blocked until lock expires — no exceptions, no overrides
- Each wallet address has its own independent balance and unlock time
- Safe re-deposit logic: adds to balance, never shortens existing lock
- Full view functions: check your own lock, check any address's lock
- Events emitted on every deposit and withdrawal for on-chain traceability
- Implements Checks-Effects-Interactions pattern to prevent re-entrancy

## Tech Stack

- **Language:** Solidity `^0.8.20`
- **IDE:** Remix IDE (remix.ethereum.org)
- **Network:** Ethereum (tested on Remix VM)

## Contract Overview
```solidity
// Deposit Ether with a lock duration
function deposit(uint256 lockDurationSeconds) external payable

// Withdraw after lock expires
function withdraw() external

// Read your own lock info
function getMyDeposit() external view
    returns (uint256 amount, uint256 unlockTime, bool isLocked, uint256 timeLeft)

// Read any address's lock info
function getDepositOf(address user) external view
    returns (uint256 amount, uint256 unlockTime, bool isLocked, uint256 timeLeft)

// Total Ether held in the contract
function getContractBalance() external view returns (uint256)
```

## Safety Checks

| Check | Guard |
|---|---|
| Deposit must be > 0 | `require(msg.value > 0)` |
| Lock duration minimum | `require(lockDurationSeconds >= 60)` |
| Must have a balance | `require(userDeposit.amount > 0)` |
| Lock must have expired | `require(block.timestamp >= unlockTime)` |
| Transfer must succeed | `require(success)` |

## Re-deposit Behaviour

If a user deposits again while funds are locked:
- Their balance increases by the new deposit amount
- Their unlock time becomes whichever is **later**: existing deadline or new one
- A lock is **never silently shortened** by a re-deposit

## Security

- **Checks-Effects-Interactions** pattern prevents re-entrancy attacks
- Balance is zeroed **before** Ether is sent
- Uses `.call{value}("")` — the modern safe transfer method
- `private` mapping prevents direct external access to user balances

## How to Run

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create `CryptoLock.sol` and paste the contract code
3. Compile with Solidity `0.8.20`
4. Deploy on **Remix VM (Cancun)**
5. Set a Value (e.g. 1 ETH), enter a duration, call `deposit`
6. Call `getMyDeposit` to see your lock status
7. After lock expires, call `withdraw` to retrieve your Ether

## License

MIT