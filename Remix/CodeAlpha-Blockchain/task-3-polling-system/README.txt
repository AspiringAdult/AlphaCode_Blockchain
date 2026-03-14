# PollingSystem Smart Contract

> **CodeAlpha Blockchain Internship — Task 3**

A Solidity smart contract for creating and managing decentralised polls on
the Ethereum blockchain. Users can create polls with custom options and deadlines,
vote once per poll, and retrieve a transparent, tamper-proof winner after voting ends.

## Features

- Create unlimited polls, each identified by a unique auto-incrementing poll ID
- Each poll has a title, multiple options, and a time-based voting deadline
- Each Ethereum address can vote only once per poll (enforced by nested mapping)
- Automatic equal-share vote counting with no central authority
- Deterministic winner calculation with explicit tie detection and handling
- Full event log for poll creation and every vote cast
- View functions for poll info, live vote counts, and voter status

## Tech Stack

- **Language:** Solidity `^0.8.20`
- **IDE:** Remix IDE (remix.ethereum.org)
- **Network:** Ethereum (tested on Remix VM)

## Contract Overview
```solidity
// Create a poll
function createPoll(string title, string[] options, uint256 durationSeconds)
    external returns (uint256 pollId)

// Cast a vote
function vote(uint256 pollId, uint256 optionIndex) external

// Get the winner (after deadline)
function getWinner(uint256 pollId)
    external view returns (uint256 index, string option, uint256 votes, bool isTie)

// Read helpers
function getPollInfo(uint256 pollId) external view returns (...)
function getVoteCounts(uint256 pollId) external view returns (uint256[])
function checkHasVoted(uint256 pollId, address voter) external view returns (bool)
```

## Safety Checks

| Check | Guard |
|---|---|
| At least 2 options required | `require(options.length >= 2)` |
| Non-empty title | `require(bytes(title).length > 0)` |
| Positive duration | `require(durationSeconds > 0)` |
| Poll must exist | `require(polls[pollId].exists)` |
| Voting window must be open | `require(block.timestamp <= poll.deadline)` |
| No double voting | `require(!hasVoted[pollId][msg.sender])` |
| Valid option index | `require(optionIndex < poll.options.length)` |
| Winner only after deadline | `require(block.timestamp > poll.deadline)` |
| At least one vote cast | `require(totalVotes > 0)` |

## Events

| Event | When |
|---|---|
| `PollCreated(pollId, creator, title, deadline)` | New poll created |
| `VoteCast(pollId, voter, optionIndex)` | Vote successfully cast |

## Tie Handling

If two or more options share the highest vote count, `getWinner` returns
`isTie: true` and the option with the **lowest index** among the tied
options as the positional winner. This is fully deterministic and documented.

## How to Run

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create `PollingSystem.sol` and paste the contract code
3. Compile with Solidity `0.8.20`
4. Deploy on **Remix VM (Cancun)**
5. Call `createPoll`, then `vote` from multiple accounts, then `getWinner`

## License

MIT