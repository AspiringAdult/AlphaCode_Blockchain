# CodeAlpha Blockchain Internship — Smart Contract Projects

> A collection of four Solidity smart contracts built during the **CodeAlpha Blockchain Development Internship**.
> Each contract demonstrates a core concept in Ethereum smart contract development,
> written in modern Solidity with professional safety practices and beginner-friendly structure.

---

## 📁 Repository Structure
```
├── Task1_SimpleStorage/
│   └── SimpleStorage.sol
├── Task2_MultiSend/
│   └── MultiSend.sol
├── Task3_PollingSystem/
│   └── PollingSystem.sol
├── Task4_CryptoLock/
│   └── CryptoLock.sol
└── README.md
```

---

## 🛠️ Tech Stack

| Tool | Details |
|---|---|
| **Language** | Solidity `^0.8.20` |
| **IDE** | Remix IDE (remix.ethereum.org) |
| **Network** | Ethereum (tested on Remix VM) |
| **Compiler** | Solidity 0.8.20 with built-in overflow protection |

---

## 📄 Task 1 — Simple Storage Smart Contract

### Overview
A foundational smart contract that stores an integer on the blockchain
and exposes functions to increment, decrement, reset, and read that value.
Designed to introduce state variables, functions, events, and input validation.

### Key Concepts Covered
- State variables and visibility (`public`, `private`)
- Writing and calling functions
- Emitting and reading events
- Using `require` for input guards
- Unsigned integer underflow protection

### Contract Functions

| Function | Description |
|---|---|
| `increment()` | Increases stored value by 1 |
| `decrement()` | Decreases stored value by 1 (blocked at zero) |
| `reset()` | Resets value to 0 |
| `getValue()` | Returns the current stored value |
| `storedValue` | Public variable — auto-generated getter |

### Events

| Event | Emitted When |
|---|---|
| `ValueIncremented(uint256 newValue)` | `increment()` is called |
| `ValueDecremented(uint256 newValue)` | `decrement()` is called |
| `ValueReset()` | `reset()` is called |

### Safety Highlights
- `require(storedValue > 0)` prevents unsigned integer underflow on decrement
- Uses Solidity `^0.8.20` which has built-in arithmetic overflow protection

---

## 📄 Task 2 — Multi-Send Smart Contract

### Overview
A smart contract that accepts Ether in a single transaction and distributes
it equally across an array of recipient Ethereum addresses. Any remainder
after equal division is automatically refunded to the sender.

### Key Concepts Covered
- `payable` functions and receiving Ether
- Looping over address arrays
- Integer division and remainder handling
- Safe Ether transfer using `.call{value}("")`
- Input validation with multiple `require` guards

### Contract Functions

| Function | Description |
|---|---|
| `multiSend(address[] recipients)` | Splits and sends Ether equally to all recipients |

### Events

| Event | Emitted When |
|---|---|
| `TransferSent(recipient, amount)` | Once per recipient inside the loop |
| `EtherDistributed(sender, count, amountEach, remainder)` | Once per full call |

### Safety Highlights
- Rejects empty recipient arrays, zero Ether, and insufficient Ether
- Rejects the zero address (`0x000...000`) in recipient list
- Uses `.call{value}("")` — modern safe transfer method
- `receive()` fallback reverts accidental direct deposits
- All-or-nothing: if any transfer fails, the entire transaction reverts

### Remainder Handling
Solidity uses integer division. Sending 10 wei to 3 recipients gives each
3 wei (9 total). The leftover 1 wei is refunded to the sender automatically.

---

## 📄 Task 3 — Polling System Smart Contract

### Overview
A decentralised polling contract where anyone can create polls with custom
options and deadlines, vote once per poll, and retrieve a transparent
tamper-proof winner after voting ends. Supports multiple concurrent polls
via auto-incrementing poll IDs.

### Key Concepts Covered
- Structs for grouping related data
- Nested mappings for per-poll per-voter tracking
- `block.timestamp` for time-based restrictions
- Loops for winner calculation
- Multi-return view functions

### Contract Functions

| Function | Description |
|---|---|
| `createPoll(title, options[], durationSeconds)` | Creates a new poll, returns its poll ID |
| `vote(pollId, optionIndex)` | Casts a vote on an open poll |
| `getWinner(pollId)` | Returns winner info after poll closes |
| `getPollInfo(pollId)` | Returns title, creator, deadline, options |
| `getVoteCounts(pollId)` | Returns live vote counts for all options |
| `checkHasVoted(pollId, voter)` | Returns whether an address has voted |

### Events

| Event | Emitted When |
|---|---|
| `PollCreated(pollId, creator, title, deadline)` | New poll created |
| `VoteCast(pollId, voter, optionIndex)` | Vote successfully cast |

### Safety Highlights
- Minimum 2 options required per poll
- Voting blocked after deadline using `block.timestamp`
- Double voting prevented via nested mapping `hasVoted[pollId][voter]`
- Winner function blocked until after deadline
- Zero-vote polls handled with a clear error message

### Tie Handling
If multiple options share the highest vote count, `getWinner` returns
`isTie: true` and the tied option with the **lowest index** as the
positional winner. Fully deterministic — no randomness.

---

## 📄 Task 4 — CryptoLock (Personal Portfolio Time-Lock)

### Overview
A personal portfolio time-lock contract where users deposit Ether with a
chosen lock duration. Withdrawals are blocked by the blockchain's own clock
until the lock period expires. Each user's funds are stored and managed
independently — only the depositor can withdraw their own funds.

### Key Concepts Covered
- Structs and mappings for per-user state
- `block.timestamp` for time-lock enforcement
- `payable` deposit functions
- Checks-Effects-Interactions security pattern
- Re-entrancy attack prevention

### Contract Functions

| Function | Description |
|---|---|
| `deposit(lockDurationSeconds)` | Lock Ether for a chosen duration |
| `withdraw()` | Withdraw Ether after lock expires |
| `getMyDeposit()` | View your own balance, unlock time, and time left |
| `getDepositOf(address)` | View any address's lock info |
| `getContractBalance()` | Total Ether held in the contract |

### Events

| Event | Emitted When |
|---|---|
| `Deposited(user, amount, unlockTime)` | Ether successfully locked |
| `Withdrawn(user, amount)` | Ether successfully withdrawn |

### Safety Highlights
- `MIN_LOCK_DURATION = 60` seconds prevents zero-second locks
- Balance zeroed **before** Ether is sent (CEI pattern, re-entrancy safe)
- Re-deposit never shortens an existing lock — always takes the later deadline
- Uses `.call{value}("")` — modern safe transfer method
- Direct ETH transfers to the contract revert (no `receive()` function)

### Re-deposit Behaviour
If a user deposits again while already locked:
- Their balance increases by the new amount
- Their unlock time becomes whichever deadline is **later**
- A lock is **never silently shortened** by a re-deposit

---

## 🔐 Security Practices Used Across All Contracts

| Practice | Where Applied |
|---|---|
| `require` input validation | All four contracts |
| Events for traceability | All four contracts |
| Solidity `^0.8.20` (overflow-safe) | All four contracts |
| `.call{value}("")` for Ether transfer | Task 2, Task 4 |
| Checks-Effects-Interactions pattern | Task 4 |
| Nested mappings for access control | Task 3, Task 4 |
| `constant` for immutable config | Task 4 |
| Zero address guard | Task 2 |
| Underflow guard on unsigned integers | Task 1, Task 2 |

---

## 🚀 How to Run Any Contract

1. Open **[Remix IDE](https://remix.ethereum.org)**
2. Create a new `.sol` file and paste the contract code
3. Go to the **Solidity Compiler** tab → set version to `0.8.20` → compile
4. Go to the **Deploy & Run Transactions** tab
5. Set Environment to **Remix VM (Cancun)**
6. Click **Deploy**
7. Interact with the contract using the function buttons

---

## 👤 Author

**CodeAlpha Blockchain Internship**
Built with Solidity `^0.8.20` and tested on Remix IDE.

---

## 📜 License

MIT — free to use, modify, and distribute.
