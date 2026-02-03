# Refactoring-Before-Features-Syndrome-Detector

A Clarity smart contract system that tracks and monitors development anti-patterns, specifically focusing on premature optimization and over-engineering tendencies in software projects.

## Overview

This project implements a blockchain-based tracking system that helps developers and teams identify when they're falling into common productivity traps. Instead of shipping features, are you constantly refactoring? This system helps you quantify and visualize these patterns.

## Problem Statement

Many developers suffer from "Refactoring-Before-Features Syndrome" - the tendency to endlessly optimize, abstract, and perfect code before delivering actual value to users. This project provides transparent, immutable tracking of development patterns to help teams recognize and address these anti-patterns.

## Smart Contracts

### 1. Premature Optimization Rabbit Hole Timer
Measures and tracks hours spent micro-optimizing code that has minimal real-world impact. This contract helps identify when optimization efforts exceed reasonable thresholds for the actual usage patterns.

**Key Features:**
- Track optimization sessions with timestamps
- Record code performance before and after optimization
- Calculate ROI (time spent vs. performance gain)
- Alert when optimization time exceeds usage frequency

### 2. Architecture Astronaut Altitude Gauge
Monitors the number of abstraction layers added to projects and evaluates whether the complexity is justified by the project's actual requirements.

**Key Features:**
- Track abstraction layers and complexity metrics
- Record project requirements vs. implementation complexity
- Identify over-engineering patterns
- Provide recommendations for simplification

## Architecture

The system consists of two independent Clarity smart contracts deployed on the Stacks blockchain:

- **premature-optimization-rabbit-hole-timer.clar** - Tracks optimization sessions and metrics
- **architecture-astronaut-altitude-gauge.clar** - Monitors abstraction complexity

Both contracts are self-contained with no cross-contract dependencies, making them simple to deploy and maintain.

## Use Cases

1. **Individual Developers**: Track your own optimization habits and get feedback on time allocation
2. **Development Teams**: Monitor team-wide patterns and identify training opportunities
3. **Project Managers**: Get visibility into technical debt vs. feature development balance
4. **Code Review**: Use metrics as conversation starters during reviews

## Technical Stack

- **Blockchain**: Stacks (Bitcoin-secured)
- **Language**: Clarity (Smart Contract Language)
- **Development Framework**: Clarinet
- **Testing**: Vitest with Clarity integration

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Refactoring-Before-Features-Syndrome-Detector

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Add a new contract
clarinet contract new <contract-name>

# Run the console
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

## Data Privacy

All data stored on-chain is public and immutable. This system is designed for transparency and accountability, not for hiding development patterns.

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for development metrics tracking.

---

**Note**: This is a tracking and awareness tool. The real value comes from the conversations and improvements it enables within development teams.
