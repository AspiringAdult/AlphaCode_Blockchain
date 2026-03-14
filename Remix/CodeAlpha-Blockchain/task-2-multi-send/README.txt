# MultiSend Smart Contract

> **CodeAlpha Blockchain Internship — Task 2**

A Solidity smart contract that accepts Ether and distributes it equally
across an array of recipient Ethereum addresses. Any remainder after
equal division is automatically refunded to the sender.

## Features

- Accept any amount of Ether in a single transaction
- Split Ether equally across multiple recipient addresses
- Automatically refund leftover remainder to the sender
- Validate all inputs before any Ether moves
- Emit events for full on-chain traceability
- Blocks accidental direct Ether deposits via `receive()` fallback

## Tech Stack

- **Language:** Solidity `^0.8.20`
- **IDE:** Remix IDE (remix.ethereum.org)
- **Network:** Ethereum (tested on Remix VM)

## Contract Overview
```solidity
function multiSend(address[] calldata recipients) external payable
```

Send Ether with this call. It is split equally among all addresses.
Any remainder is refunded to `msg.sender`.

## Safety Checks

| Check | Guard |
|---|---|
| Empty recipient list | `require(recipients.length > 0)` |
| No Ether sent | `require(msg.value > 0)` |
| Insufficient Ether | `require(msg.value >= recipients.length)` |
| Zero address recipient | `require(recipients[i] != address(0))` |
| Failed transfer | `require(success)` |
| Failed refund | `require(refundSuccess)` |
| Accidental direct deposit | `receive()` reverts |

## Events

| Event | When emitted |
|---|---|
| `TransferSent(recipient, amount)` | Once per recipient in the loop |
| `EtherDistributed(sender, count, amount, remainder)` | Once per full call |

## How to Run

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create `MultiSend.sol` and paste the contract code
3. Compile with Solidity `0.8.20`
4. Deploy on **Remix VM (Cancun)**
5. Set a Value (e.g. 1 ETH), paste a recipient array, and call `multiSend`

## Example

Sending 10 wei to 3 recipients:
- Each receives: **3 wei**
- Refunded to sender: **1 wei**

## License

MIT