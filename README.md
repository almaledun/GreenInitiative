# GreenInitiative

A transparent voting platform for sustainability programs and eco-friendly policy adoption built on the Stacks blockchain using Clarity smart contracts.

## Overview

GreenInitiative enables decentralized governance for environmental initiatives through a transparent voting mechanism. Users can propose sustainability programs, register as voters, and participate in democratic decision-making for eco-friendly policies.

## Features

- **Proposal Creation**: Create detailed sustainability proposals with titles, descriptions, and voting periods
- **Voter Registration**: Decentralized voter registration system
- **Transparent Voting**: On-chain voting with full transparency and immutable records
- **Multiple Proposal Types**: Support for different categories of green initiatives
- **Time-bound Voting**: Configurable voting periods with automatic closure
- **Results Tracking**: Real-time vote counting and result determination
- **Gas Optimized**: Efficient smart contract design to minimize transaction costs

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

### Architecture

The contract uses three main data structures:
- `proposals`: Stores proposal details and vote counts
- `user-votes`: Records individual voting choices
- `voter-registry`: Manages registered voters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ and npm
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GreenInitiative
```

2. Navigate to the contract directory:
```bash
cd GreenInitiative_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm test:report

# Watch for changes and auto-run tests
npm test:watch
```

### Contract Deployment

```bash
# Check contract syntax
clarinet check

# Deploy to devnet
clarinet integrate

# Deploy to testnet (configure settings/Testnet.toml first)
clarinet deploy --testnet
```

## Contract Functions

### Public Functions

#### `register-voter()`
Registers the transaction sender as an eligible voter.
- **Parameters**: None
- **Returns**: `(ok true)` on success
- **Requirements**: None

#### `create-proposal(title, description, voting-duration, proposal-type)`
Creates a new sustainability proposal.
- **Parameters**:
  - `title`: string-ascii 100 - Proposal title
  - `description`: string-ascii 500 - Detailed description
  - `voting-duration`: uint - Voting period in blocks
  - `proposal-type`: string-ascii 50 - Category of proposal
- **Returns**: `(ok proposal-id)` on success
- **Requirements**: Valid voting duration > 0

#### `vote-on-proposal(proposal-id, vote-for)`
Cast a vote on an active proposal.
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal
  - `vote-for`: bool - true for support, false for opposition
- **Returns**: `(ok true)` on success
- **Requirements**:
  - Registered voter
  - Active proposal within voting period
  - No previous vote on this proposal

#### `close-proposal(proposal-id)`
Closes voting on a proposal after the voting period ends.
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal to close
- **Returns**: `(ok true)` on success
- **Requirements**: Voting period must have ended

### Read-Only Functions

#### `get-proposal(proposal-id)`
Retrieves full proposal details.
- **Returns**: Proposal data or none

#### `get-user-vote(proposal-id, voter)`
Gets a specific user's vote on a proposal.
- **Returns**: Vote data or none

#### `is-registered-voter(voter)`
Checks if a principal is registered to vote.
- **Returns**: boolean

#### `get-proposal-count()`
Returns the total number of proposals created.
- **Returns**: uint

#### `get-proposal-results(proposal-id)`
Gets vote counts and status for a proposal.
- **Returns**: Results object with vote counts and status

#### `has-proposal-passed(proposal-id)`
Determines if a closed proposal passed (simple majority).
- **Returns**: boolean

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | User not authorized (not registered) |
| 101 | ERR-PROPOSAL-NOT-FOUND | Proposal ID does not exist |
| 102 | ERR-ALREADY-VOTED | User has already voted on this proposal |
| 103 | ERR-VOTING-ENDED | Voting period has ended or proposal is inactive |
| 104 | ERR-INVALID-VOTING-PERIOD | Invalid voting duration specified |
| 105 | ERR-PROPOSAL-ALREADY-EXISTS | Proposal with this ID already exists |

## Deployment Guide

### Development Environment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with contracts:
```clarity
(contract-call? .GreenInitiative register-voter)
(contract-call? .GreenInitiative create-proposal "Solar Panel Initiative" "Install solar panels on all public buildings" u1000 "renewable-energy")
```

### Testnet Deployment

1. Configure `settings/Testnet.toml` with your deployment settings
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure `settings/Mainnet.toml` with production settings
2. Thoroughly test on testnet first
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Control
- Voter registration is open to all principals
- Proposal creation is permissionless
- Only registered voters can participate in voting
- Each voter can only vote once per proposal

### Validation
- Proposals require valid voting durations
- Voting is restricted to active proposals within time bounds
- Double-voting prevention through user-votes mapping
- Block height validation for time-based operations

### Best Practices
- Always verify proposal details before voting
- Monitor voting periods to ensure participation
- Validate voter registration before proposal creation
- Consider gas costs when setting voting durations

### Known Limitations
- Simple majority voting mechanism
- No delegation or proxy voting
- Fixed proposal structure
- No proposal modification after creation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions and support, please open an issue in the repository or contact the development team.