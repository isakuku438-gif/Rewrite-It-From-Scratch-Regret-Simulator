# Rewrite-It-From-Scratch-Regret-Simulator

A Clarity smart contract system that simulates the classic software engineering anti-pattern: rewriting working code from scratch. This project tracks the inevitable regrets, hidden complexities, and timeline expansions that occur when teams decide to rebuild rather than refactor.

## Overview

The Rewrite-It-From-Scratch-Regret-Simulator models the real-world costs and discoveries that emerge during complete system rewrites. It provides measurable metrics for:

- **Legacy Code Appreciation Delay**: How long until developers miss the "messy" old code that actually worked
- **Hidden Complexity Rediscovery**: Tracking "oh THAT'S why it was coded that way" realizations
- **Timeline Multiplier Coefficient**: Calculating how "6 months" becomes "2 years" (average: 4.2x)

## Concept

Current systems have bugs. New systems will have **different bugs** PLUS missed deadlines! This simulator helps teams understand the true cost of greenfield rewrites versus iterative improvements.

## Smart Contracts

### 1. Legacy Code Appreciation Delayed Onset
Tracks temporal patterns in developer sentiment as they realize the old codebase handled edge cases they didn't anticipate.

**Key Features:**
- Records appreciation onset timing
- Tracks sentiment reversal points
- Measures regret intensity over time
- Calculates edge case discovery rate

### 2. Hidden Complexity Rediscovery Rate
Monitors the rate of "aha moments" when developers rediscover why previous architectural decisions were made.

**Key Features:**
- Logs complexity discoveries
- Tracks rediscovery frequency
- Measures learning curve steepness
- Calculates technical debt awareness growth

### 3. Migration Timeline Coefficient
Calculates actual vs. estimated timeline multipliers, providing statistical proof that rewrites always take longer than planned.

**Key Features:**
- Records initial estimates
- Tracks actual progress
- Calculates multiplier coefficients
- Provides historical timeline data
- Generates realistic future projections

## Technical Stack

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet integrated testing

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing dependencies)

### Setup

```bash
# Clone the repository
git clone https://github.com/isakuku438-gif/Rewrite-It-From-Scratch-Regret-Simulator.git

# Navigate to project directory
cd Rewrite-It-From-Scratch-Regret-Simulator

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Project Structure

```
Rewrite-It-From-Scratch-Regret-Simulator/
├── contracts/
│   ├── legacy-code-appreciation-delayed-onset.clar
│   ├── hidden-complexity-rediscovery-rate.clar
│   └── migration-6-months-becomes-2-years-coefficient.clar
├── tests/
│   └── [test files]
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage

### Checking Contracts

```bash
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Console Interaction

```bash
clarinet console
```

## Contract Interfaces

### Legacy Code Appreciation Delayed Onset

```clarity
;; Record new appreciation event
(record-appreciation-onset (developer principal) (days-elapsed uint))

;; Get appreciation metrics
(get-appreciation-metrics (developer principal))
```

### Hidden Complexity Rediscovery Rate

```clarity
;; Log complexity discovery
(log-complexity-discovery (feature-id uint) (complexity-score uint))

;; Calculate rediscovery rate
(get-rediscovery-rate (time-period uint))
```

### Migration Timeline Coefficient

```clarity
;; Set initial estimate
(set-initial-estimate (project-id uint) (estimated-weeks uint))

;; Update actual timeline
(update-actual-timeline (project-id uint) (actual-weeks uint))

;; Get multiplier coefficient
(get-timeline-coefficient (project-id uint))
```

## Development

### Adding New Contracts

```bash
clarinet contract new <contract-name>
```

### Contract Guidelines

- Keep functions pure where possible
- Use descriptive error codes
- Include comprehensive comments
- Follow Clarity best practices
- No cross-contract calls
- No trait implementations

## Testing

Tests are written using Clarinet's testing framework. Each contract includes comprehensive test coverage for:

- Normal operation scenarios
- Edge cases
- Error conditions
- Authorization checks
- Data integrity

## Deployment

Deployment configurations are available for:

- **Devnet**: Local development network
- **Testnet**: Stacks testnet for pre-production testing
- **Mainnet**: Production deployment

Configuration files are located in the `settings/` directory.

## Use Cases

1. **Project Management**: Quantify rewrite risks before committing
2. **Technical Debt Evaluation**: Compare refactor vs. rewrite costs
3. **Team Education**: Demonstrate patterns to junior developers
4. **Retrospectives**: Analyze past rewrite decisions
5. **Stakeholder Communication**: Provide data-driven timeline projections

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

MIT License - See LICENSE file for details

## Disclaimer

This smart contract system is provided for educational and simulation purposes. While the metrics are based on real-world patterns, individual results may vary. Always conduct thorough analysis before making architectural decisions.

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Submit a pull request
- Contact: isakuku438-gif@users.noreply.github.com

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem. Inspired by countless rewrite projects that took longer than expected.

---

**Remember**: The best time to rewrite from scratch was never. The second best time is also never.
