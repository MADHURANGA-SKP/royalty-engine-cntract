## Payment Splitter & Royalty Engine 

important - This does not support (ERC-2981) royalty signal standard
only process - If this NFT is sold, who should get royalties, and how much?

A Payment Splitter and Royalty Engine handles non-binary money flows.  
Funds are fractional, cumulative, and adversarial by default.

This contract is designed for environments where multiple parties must
receive deterministic, provable shares of incoming ETH.

---

## The problem this contract solves

Simple payments are easy. Split payments are not.

Once money is shared across multiple recipients, the system must prevent:
- Rounding errors that leak value
- Double withdrawals
- Retroactive changes to payout rules
- Push-based transfers that break composability

This contract solves those problems at the protocol level.

---

## What the system does

### 1. Accepts ETH payments
The contract can receive ETH directly.  
Incoming value is treated as shared revenue.

### 2. Splits value deterministically
Each recipient is assigned a share using **basis points**  
(parts per 10,000), never floating-point math.

Total shares must equal 10,000.

### 3. Tracks cumulative entitlements
The contract tracks how much each recipient is owed over time,  
not just per payment.

No rounding theft. No silent loss.

### 4. Uses pull-based withdrawals
Recipients withdraw their funds themselves.  
The contract never pushes ETH automatically.

This avoids:
- Reentrancy risks
- Failed transfers
- Gas griefing

### 5. Locks distribution rules
Recipient addresses and share allocations are immutable after deployment.

No retroactive manipulation. No governance games.

---

## Guarantees

This contract guarantees:
- Each unit of ETH is accounted for exactly once
- No recipient can withdraw more than their entitlement
- No recipient can withdraw twice
- Distribution math remains stable across all payments

---

## Common use cases

This pattern is the backbone of:
- NFT royalty distribution
- DAO revenue sharing
- Protocol fee allocation
- Creator monetization systems

If value flows to more than one party, this contract is the foundation.

---

## Contract Interface

### Functions
- `receive()` — Accept ETH payments
- `pending(address)` — View owed balance for a recipient
- `withdraw()` — Pull-based withdrawal of owed funds

### Events
- `PaymentReceived`
- `Withdrawal`

## Diagram / Preview

![Royalty Engine Diagram](royalty-engine-cntract.png)
