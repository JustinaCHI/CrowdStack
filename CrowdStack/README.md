# CrowdStack 🚀

**Democratizing Public Goods Funding on Bitcoin**

CrowdStack is an innovative quadratic funding platform built on the Stacks blockchain, enabling communities to allocate resources democratically for public goods. By leveraging Bitcoin's security through Stacks and implementing quadratic funding mathematics, CrowdStack ensures that community voice matters more than individual wealth.

## 🌟 What is Quadratic Funding?

Quadratic funding is a capital allocation mechanism that mathematically optimizes funding distribution based on community preference rather than capital size:

- **Broad support > Large donors**: Many small contributions receive more matching funds
- **Democratic allocation**: The number of supporters matters more than donation size
- **Optimal outcomes**: Mathematically proven to reflect true community preferences
- **Sybil resistant**: One contribution per address prevents gaming

## ✨ Key Features

- **Create Grant Rounds**: Launch time-bound funding rounds with configurable parameters
- **Matching Pool Deposits**: Anyone can contribute to amplify community funding
- **Register Initiatives**: Projects can apply to receive community support
- **Fund with STX**: Support initiatives you believe in using Stacks tokens
- **Quadratic Matching**: Automatic calculation rewards broad grassroots backing
- **Bitcoin-Secured**: Inherit Bitcoin's security through Stacks Proof-of-Transfer
- **Transparent & Verifiable**: All transactions are publicly auditable on-chain

## 🏗️ System Architecture

### Smart Contract Design

**Grant Rounds**
- Time-boxed funding periods defined by block heights
- Matching pools funded by sponsors, foundations, or protocols
- Multiple initiatives can participate per round
- Organizer-controlled finalization

**Initiatives**
- Community-submitted projects seeking funding
- Track total funds received and unique supporter count
- Managed by initiative beneficiaries
- Receive direct funding + quadratic matching

**Funding Records**
- One funding transaction per address per initiative
- Complete transparency of all supporters
- Funds held in contract until round finalization
- Block height tracking for audit trails

**Matching Algorithm**
- Formula: `√(supporter_count) × base_amount`
- Fair distribution from matching pool
- Prevents plutocratic funding outcomes

## 📖 Usage Examples

### Creating a Grant Round

```clarity
(contract-call? .crowdstack create-grant-round 
  "Q1 2025 Builder Grants" 
  "Supporting developers building on Stacks"
  u8640)  ;; ~60 days in blocks
```

### Depositing to Matching Pool

```clarity
(contract-call? .crowdstack deposit-matching-funds 
  u1          ;; round-id
  u75000000)  ;; 75 STX in microSTX
```

### Registering an Initiative

```clarity
(contract-call? .crowdstack register-initiative
  u1  ;; round-id
  "Decentralized Storage Protocol"
  "Building censorship-resistant storage on Stacks")
```

### Funding an Initiative

```clarity
(contract-call? .crowdstack fund-initiative
  u1        ;; round-id
  u1        ;; initiative-id
  u8000000) ;; 8 STX
```

### Withdrawing Funds (Beneficiaries)

```clarity
(contract-call? .crowdstack withdraw-funds
  u1  ;; round-id
  u1) ;; initiative-id
```

## 🔒 Security Model

- **One funding per address**: Prevents Sybil attacks through multiple small contributions
- **Time-bound rounds**: Strict start and end block enforcement
- **Beneficiary-only withdrawals**: Only initiative creators can claim funds
- **Finalization required**: Rounds must be finalized before distributions
- **Contract custody**: All STX held securely until legitimate withdrawal

## 🛣️ Roadmap

### ✅ Phase 1: Foundation (Current)
- Core quadratic funding mechanism
- Single funding per supporter per initiative
- Basic grant round management

### 🔄 Phase 2: Enhanced Algorithm
- Full quadratic calculation with sum of √(individual contributions)
- Proportional matching distribution across all initiatives
- Advanced analytics and metrics

### 🔜 Phase 3: Identity & Sybil Resistance
- BrightID integration for proof of personhood
- Gitcoin Passport compatibility
- Worldcoin verification support
- Progressive decentralization

### 📅 Phase 4: Extended Capabilities
- Multi-token support (SIP-010 fungible tokens)
- Milestone-based fund releases
- NFT badges for supporters
- Recurring grant rounds

### 🌐 Phase 5: Ecosystem & Tooling
- DAO governance integration
- Web application interface
- Mobile apps (iOS & Android)
- Analytics dashboard
- API for third-party integrations
