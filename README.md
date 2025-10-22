# Public Housing Applications System

A blockchain-based public housing application system built on the Stacks blockchain using Clarity smart contracts. This system enables housing authorities to manage applicant screening, waitlist management, and unit assignment in a transparent and immutable manner.

## Overview

The Public Housing Applications System provides a decentralized solution for managing public housing applications and waitlists. By leveraging blockchain technology, this system ensures transparency, fairness, and real-time tracking for both housing authorities and applicants.

## Real-World Application

Housing authorities manage public housing applications and waitlists - this automates screening and unit assignment processes. Applicants can track their application status in real-time, while housing authorities maintain an immutable record of all activities.

## Features

- **Application Submission**: Submit public housing applications with household information
- **Eligibility Screening**: Automated eligibility verification and screening
- **Waitlist Management**: Fair and transparent waitlist tracking
- **Unit Assignment**: Assign available units to qualified applicants
- **Status Tracking**: Real-time application and waitlist status updates
- **Immutable Records**: Blockchain-based audit trail
- **Authorization Controls**: Role-based access for housing officials

## Smart Contracts

### housing-application-processor

The main contract managing public housing operations:

- Application submission and processing
- Eligibility screening automation
- Waitlist management and prioritization
- Unit assignment tracking
- Query functions for application information

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ for running tests

### Installation

```bash
git clone https://github.com/oyenikeprecious79/public-housing-applications.git
cd public-housing-applications
npm install
```

### Development

```bash
clarinet check
npm test
```

## Usage

### Submitting an Application

```clarity
(contract-call? .housing-application-processor submit-application
    u"APP12345"
    u"John Doe"
    u4
    u50000
)
```

### Approving an Application

```clarity
(contract-call? .housing-application-processor approve-application
    u"APP12345"
)
```

### Assigning a Unit

```clarity
(contract-call? .housing-application-processor assign-unit
    u"APP12345"
    u"UNIT-101"
)
```

## Contract Functions

### Public Functions

- `submit-application`: Submit housing application
- `approve-application`: Approve qualified applications
- `deny-application`: Deny unqualified applications
- `add-to-waitlist`: Add applicant to waitlist
- `assign-unit`: Assign housing unit
- `authorize-official`: Grant official permissions
- `revoke-official`: Remove official permissions

### Read-Only Functions

- `get-application-info`: Retrieve application details
- `get-waitlist-position`: Get waitlist position
- `is-official-authorized`: Check authorization
- `get-total-applications`: Get application count

## License

MIT License

## Support

For questions: oyenikeprecious79@gmail.com

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
