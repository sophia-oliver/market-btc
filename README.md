# 🛒 MarketBTC — Bitcoin-Native Decentralized Marketplace

**MarketBTC** is a fully decentralized commerce protocol built on **Stacks**, enabling Bitcoin-secured peer-to-peer trade with features including direct product sales, auctions, brand verification, customer reviews, and automated escrow logic.

By settling all transactions on the Bitcoin layer via the Stacks protocol, MarketBTC ensures transparency, immutability, and censorship resistance, enabling a truly trustless online marketplace.

---

## 📌 Key Features

* **Brand Verification**: Sellers can register and optionally verify their brand for enhanced trust.
* **Product Listings**: List physical or digital goods for direct sale or auction.
* **Bitcoin Settlement**: All payments and escrow actions are secured by Bitcoin via Stacks.
* **Auction Support**: Time-bound auctions with automatic bid management and settlement.
* **Review System**: Buyers can leave ratings and comments, enabling on-chain reputation.
* **Platform Fees**: Transparent and configurable platform revenue (default: 2.5%).

---

## ⚙️ System Overview

MarketBTC smart contract orchestrates the full commerce lifecycle:

1. **Brand Onboarding**: Merchants register a brand and optionally get verified by the platform owner.
2. **Product Listing**: Products are listed either for fixed price or auction.
3. **Purchasing & Bidding**:

   * Direct purchase transfers STX to the seller (minus platform fee).
   * Auctions hold funds in escrow and auto-handle outbidding + refunds.
4. **Settlement**: Post-auction, funds are released to sellers after deducting fees.
5. **Reputation**: Buyers can leave immutable on-chain reviews.

---

## 🏗 Contract Architecture

### 📁 Data Storage

| Data Structure    | Purpose                                                |
| ----------------- | ------------------------------------------------------ |
| `Brands`          | Registered merchant data with verification status.     |
| `Products`        | Product listing details including type (sale/auction). |
| `Auctions`        | Active auction metadata, bidding history, expiration.  |
| `Reviews`         | Product reviews indexed by product and reviewer.       |
| `product-counter` | Global counter to generate unique product IDs.         |
| `platform-fee`    | Fee (in basis points) collected on each transaction.   |

---

### 🔐 Access Control

* `contract-owner`: Designated at contract deploy (`tx-sender`); only party authorized to verify brands.
* `tx-sender`: All state changes are scoped to the calling principal.

---

### 🔄 Core Functions

#### Brand Management

| Function         | Description                         |
| ---------------- | ----------------------------------- |
| `register-brand` | Register a new brand.               |
| `verify-brand`   | Owner-only verification of a brand. |

#### Product & Auction Listings

| Function           | Description                                           |
| ------------------ | ----------------------------------------------------- |
| `list-product`     | List product for fixed-price sale.                    |
| `create-auction`   | List product for auction with start price & duration. |
| `purchase-product` | Buy a listed product directly.                        |
| `place-bid`        | Submit a bid for an active auction.                   |
| `end-auction`      | Finalize an auction, transfer funds, mark sold.       |

#### Reviews

| Function     | Description                          |
| ------------ | ------------------------------------ |
| `add-review` | Buyers can rate and review products. |

#### Read-Only Views

| Function      | Output                             |
| ------------- | ---------------------------------- |
| `get-product` | Product details by ID.             |
| `get-brand`   | Brand details by principal.        |
| `get-auction` | Auction state by product ID.       |
| `get-review`  | Review data by product & reviewer. |

---

## 🔁 Transaction Flow

### 🛒 Direct Sale Flow

1. **Seller**: Calls `list-product`.
2. **Buyer**: Calls `purchase-product` → STX transferred to seller (minus fee).
3. **Contract**: Marks product as unavailable.

### 🕒 Auction Flow

1. **Seller**: Calls `create-auction`.
2. **Buyers**: Call `place-bid` → STX sent to contract; previous bid refunded.
3. **Post-Auction**: Seller or anyone calls `end-auction`:

   * Platform fee deducted.
   * Remaining STX sent to seller.
   * Product marked unavailable.

### ⭐ Review Flow

1. **Buyer**: Calls `add-review`.
2. **Contract**: Validates input and stores review immutably.

---

## ⚠️ Error Codes

| Code   | Meaning                          |
| ------ | -------------------------------- |
| `u100` | Owner-only function violation    |
| `u101` | Not a registered brand owner     |
| `u102` | Invalid price                    |
| `u103` | Product listing not found        |
| `u104` | Insufficient STX balance         |
| `u105` | Auction already ended            |
| `u106` | Bid is too low                   |
| `u107` | No active auction                |
| `u108` | Invalid auction duration         |
| `u109` | Invalid rating (must be 1–5)     |
| `u110` | Invalid input (empty/whitespace) |

---

## 🔒 Security Considerations

* **Escrow Management**: Bids are held in contract and refunded when outbid.
* **Reentrancy**: Not applicable in Clarity’s call model.
* **Platform Fee Transparency**: Always shown and deducted on-chain.
* **Data Immutability**: Listings and reviews are stored permanently once written.

---

## 🧪 Testing & Deployment

* Ensure test coverage includes:

  * Brand registration/verification.
  * Purchase flow with valid/invalid balances.
  * Bid lifecycle with bid-overwriting logic.
  * End-to-end auction closure.
  * Review validation boundaries.

---

## 🪙 Future Extensions (Suggested)

* **Dispute Resolution Layer**
* **Royalty Support for Digital Goods**
* **NFT Product Linking via SIP-009**
* **Cross-chain Payments (via sBTC/Lightning)**
* **Advanced Reputation Metrics**

---

## 📜 License

MIT © 2025 — MarketBTC contributors.
