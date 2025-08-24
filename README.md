# Scholarship Distribution Platform

A decentralized scholarship distribution platform built on Stacks blockchain using Clarity smart contracts. This system ensures fair allocation of scholarships through merit-based scoring, need assessment verification, automated fund distribution, and transparent progress tracking.

## Features

- **Merit-Based Scoring**: Transparent criteria for evaluating scholarship applications
- **Need Assessment**: Financial data verification to ensure funds reach those who need them most
- **Automated Distribution**: Smart contract-based fund allocation to qualified recipients
- **Progress Tracking**: Academic performance monitoring and milestone verification
- **Donor Impact**: Comprehensive reporting on fund utilization and student outcomes

## Architecture

The platform consists of five interconnected smart contracts:

1. **Core Scholarship Contract** (`scholarship-core.clar`): Main contract managing scholarships, applications, and basic operations
2. **Merit Scoring System** (`merit-scoring.clar`): Handles application evaluation and scoring algorithms
3. **Need Assessment Contract** (`need-assessment.clar`): Verifies financial need through data validation
4. **Fund Distribution Logic** (`fund-distribution.clar`): Manages automated payments and fund allocation
5. **Progress Tracking System** (`progress-tracking.clar`): Monitors academic performance and milestone completion

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd scholarship-platform

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Usage

1. **Create Scholarship**: Donors can create new scholarship programs with specific criteria
2. **Apply for Scholarship**: Students submit applications with required documentation
3. **Merit Evaluation**: Applications are scored based on transparent criteria
4. **Need Assessment**: Financial need is verified through the assessment contract
5. **Fund Distribution**: Qualified recipients receive automated payments
6. **Progress Monitoring**: Academic performance is tracked throughout the scholarship period

## Contract Interactions

### For Donors
- `create-scholarship`: Create a new scholarship program
- `fund-scholarship`: Add funds to existing scholarships
- `get-impact-report`: View detailed impact and utilization reports

### For Students
- `submit-application`: Apply for available scholarships
- `update-progress`: Report academic milestones and achievements
- `claim-funds`: Receive scholarship payments upon meeting criteria

### For Administrators
- `evaluate-application`: Score applications based on merit criteria
- `verify-need`: Validate financial need assessments
- `monitor-progress`: Track student academic performance

## Testing

The platform includes comprehensive tests using Vitest:

\`\`\`bash
# Run all tests
npm test

# Run specific test file
npm test scholarship-core.test.js

# Run tests with coverage
npm run test:coverage
\`\`\`

## Security Considerations

- All contracts implement proper access controls
- Financial data is handled with privacy protections
- Fund distribution requires multiple validation steps
- Progress tracking includes fraud prevention measures

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details
