# Timezone Bug PTSD Severity Gauge

A decentralized smart contract system built on Stacks blockchain to track and quantify the emotional toll of timezone-related programming bugs. This project provides an immutable, transparent way to monitor developer trauma from dealing with date/time edge cases, UTC conversions, and daylight saving time mishaps.

## Overview

The **Timezone Bug PTSD Severity Gauge** is a humorous yet functional blockchain application that tracks developer pain points related to date and time handling in software development. Using Clarity smart contracts, this system provides two monitoring contracts that record and analyze common timezone-related frustrations.

## System Architecture

### Core Components

The system consists of two independent smart contracts:

1. **moment-js-to-date-fns-migration-abandonment-rate**: Tracks the lifecycle of date library migration attempts
2. **iso-string-parsing-stackoverflow-visits**: Monitors repeated visits to the same date parsing questions

Each contract operates independently without cross-contract calls, maintaining simplicity and gas efficiency.

## Features

### Migration Abandonment Tracker
- Record new migration attempts with timestamps and reasons
- Track abandonment events with failure descriptions
- Calculate abandonment rates per developer
- Query historical migration data
- View aggregated statistics

### Stack Overflow Visit Monitor
- Log visits to date-parsing related questions
- Track question URLs and timestamps
- Count revisits to the same question
- Analyze developer persistence patterns
- Generate visit statistics

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Contract Architecture**: Independent contracts with no cross-dependencies
- **Data Storage**: On-chain maps and variables
- **Access Control**: Public read functions, authenticated write functions

## Use Cases

### For Developers
- Document your timezone debugging journey
- Track your date library migration attempts
- Monitor how many times you've returned to the same Stack Overflow question
- Build transparency around common development pain points

### For Teams
- Understand collective timezone-related technical debt
- Identify patterns in date handling issues
- Make data-driven decisions about date library choices
- Foster awareness of common pitfalls

### For Researchers
- Analyze developer behavior around complex topics
- Study persistence patterns in problem-solving
- Quantify technical frustration metrics
- Build datasets on common development challenges

## Smart Contract Functions

### Migration Abandonment Contract
- `record-migration-attempt`: Start tracking a new migration
- `record-abandonment`: Log when you give up
- `get-migration-data`: Retrieve specific migration details
- `get-abandonment-rate`: Calculate personal abandonment percentage
- `get-total-attempts`: View global migration attempt count

### Stack Overflow Visit Contract
- `record-visit`: Log a visit to a date-parsing question
- `get-question-visit-count`: Check how many times you've visited a question
- `get-total-visits`: View your overall visit count
- `get-question-data`: Retrieve details about a specific question
- `get-global-stats`: Access system-wide statistics

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/johnson85447-cpu/Timezone-Bug-PTSD-Severity-Gauge.git

# Navigate to project directory
cd Timezone-Bug-PTSD-Severity-Gauge

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Local Development

```bash
# Start local development environment
clarinet integrate

# Deploy contracts locally
clarinet deploy
```

## Project Structure

```
Timezone-Bug-PTSD-Severity-Gauge/
├── contracts/
│   ├── moment-js-to-date-fns-migration-abandonment-rate.clar
│   └── iso-string-parsing-stackoverflow-visits.clar
├── tests/
│   ├── moment-js-to-date-fns-migration-abandonment-rate_test.ts
│   └── iso-string-parsing-stackoverflow-visits_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Configuration

Contract deployment settings are managed in the `settings/` directory:
- **Devnet.toml**: Local development network configuration
- **Testnet.toml**: Stacks testnet deployment settings
- **Mainnet.toml**: Production deployment configuration

## Testing

Run the test suite to verify contract functionality:

```bash
clarinet test
```

Tests cover:
- Contract initialization
- Function access controls
- Data validation
- Edge cases
- Error handling

## Deployment

### Testnet Deployment

```bash
clarinet deploy --testnet
```

### Mainnet Deployment

```bash
clarinet deploy --mainnet
```

## Contributing

While this is primarily a humorous project, contributions are welcome! Areas for enhancement:
- Additional tracking metrics
- Improved statistical analysis
- UI/frontend integration
- Documentation improvements

## Security Considerations

- All write operations require transaction sender authentication
- Read operations are public and gas-free
- No external dependencies or cross-contract calls
- Input validation on all user-provided data
- Safe integer arithmetic with overflow protection

## License

MIT License - See LICENSE file for details

## Acknowledgments

This project is dedicated to all developers who have ever:
- Been confused by ISO 8601
- Lost hours to daylight saving time bugs
- Wondered why their date is off by one day
- Migrated between date libraries multiple times
- Bookmarked the same Stack Overflow answer repeatedly

May your timezones be clear and your offsets accurate.

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Submit a pull request
- Join the discussion in Issues

## Roadmap

- [ ] Add timezone-specific tracking
- [ ] Implement rage-quit detection algorithms
- [ ] Create visualization dashboard
- [ ] Build browser extension for automatic tracking
- [ ] Integrate with GitHub commit messages
- [ ] Support for additional date-related trauma categories

---

**Remember**: It's not a bug, it's a feature... until it involves timezones.
