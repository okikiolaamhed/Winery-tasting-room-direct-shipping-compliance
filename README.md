# Winery Tasting Room Direct Shipping Compliance

Alcohol beverage platform managing state-by-state shipping regulations, license verification, and tax collection requirements.

## Overview

This blockchain-based platform provides comprehensive compliance management for wineries engaged in direct-to-consumer shipping across multiple states. Built on the Stacks blockchain using Clarity smart contracts, it ensures adherence to complex state-specific regulations, license requirements, and tax obligations.

## Key Features

- **State Shipping Law Verification**: Real-time validation of shipping permissions for all 50 states
- **License Management**: Track and maintain shipping licenses across jurisdictions
- **Tax Collection Automation**: Calculate and record state-specific excise and sales taxes
- **Compliance Reporting**: Generate audit-ready reports for regulatory authorities
- **Regulatory Adherence**: Built-in validation for volume limits, recipient age verification, and carrier requirements
- **Audit Trail**: Immutable blockchain records for all shipments and compliance activities

## Problem Statement

Wineries face significant challenges in direct shipping compliance:
- 50 different state regulatory frameworks
- Complex and frequently changing license requirements
- Variable tax rates and collection obligations
- Strict record-keeping mandates
- Severe penalties for non-compliance
- Volume restrictions vary by state

## Solution

Our platform leverages blockchain technology to:
1. Centralize compliance rules across all states
2. Automate license verification before shipment
3. Calculate accurate tax obligations
4. Maintain immutable compliance records
5. Generate regulatory reports
6. Alert wineries to licensing expirations

## Smart Contracts

### wine-shipping-compliance-manager

The core contract manages:
- State shipping law database
- License verification and tracking
- Tax calculation and collection
- Shipment compliance validation
- Reporting and audit trails
- License expiration tracking

## Technical Architecture

### Built With
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

### Data Models
- State-specific shipping regulations
- Winery license registry
- Shipment compliance records
- Tax calculation metadata
- Compliance reports

## Use Cases

1. **Winery Operations**
   - Verify shipping permissions before accepting orders
   - Track license status across all states
   - Calculate taxes automatically
   - Maintain compliance documentation

2. **Compliance Officers**
   - Monitor license expiration dates
   - Generate audit reports
   - Track regulatory changes
   - Ensure adherence to volume limits

3. **State Regulators**
   - Access verified shipment records
   - Review tax collection data
   - Audit license compliance
   - Monitor industry activity

4. **Tasting Room Staff**
   - Quick verification of shipping eligibility
   - Accurate tax calculations at point of sale
   - Customer communication about restrictions

## Getting Started

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm
- Basic understanding of Clarity and blockchain concepts

### Installation

```bash
# Clone the repository
git clone https://github.com/okikiolaamhed/Winery-tasting-room-direct-shipping-compliance.git

# Navigate to project directory
cd Winery-tasting-room-direct-shipping-compliance

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/wine-shipping-compliance-manager_test.ts
```

## Contract Functions

### Public Functions
- `register-winery`: Register winery for direct shipping
- `add-state-license`: Record shipping license for specific state
- `verify-shipment-eligibility`: Check if shipment is permitted
- `calculate-taxes`: Compute state-specific taxes
- `record-shipment`: Document compliant shipment
- `update-license-status`: Manage license renewals/expirations
- `generate-compliance-report`: Create regulatory reports

### Read-Only Functions
- `get-winery-info`: Retrieve winery details
- `get-license-status`: Check license validity
- `get-state-regulations`: View state-specific rules
- `get-shipment-record`: Access shipment details
- `check-volume-limits`: Verify volume compliance
- `calculate-tax-liability`: Preview tax obligations

## Compliance Features

- 50-state regulatory database
- License expiration alerts
- Age verification requirements
- Carrier compliance tracking
- Volume limit enforcement
- Tax rate accuracy

## Benefits

- **Risk Mitigation**: Prevent non-compliant shipments
- **Efficiency**: Automated compliance checks
- **Accuracy**: Precise tax calculations
- **Transparency**: Immutable audit trail
- **Cost Savings**: Avoid penalties and fines
- **Scalability**: Easy expansion to new states

## Regulatory Coverage

### State Tiers
- **Tier 1**: Fully permitted with direct winery licenses
- **Tier 2**: Permitted with retailer/wholesaler licenses
- **Tier 3**: Restricted (specific conditions)
- **Tier 4**: Prohibited

The platform tracks all state-specific:
- License types required
- Volume limits (gallons/bottles per year)
- Tax rates (excise + sales)
- Reporting frequencies
- Label registration requirements
- Carrier restrictions

## Roadmap

- [ ] Real-time state regulation updates
- [ ] Integration with shipping carriers
- [ ] Automated license renewal reminders
- [ ] Customer age verification portal
- [ ] Multi-winery consortium support
- [ ] Advanced analytics dashboard
- [ ] Mobile compliance app

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions and support:
- GitHub Issues: [Report issues](https://github.com/okikiolaamhed/Winery-tasting-room-direct-shipping-compliance/issues)
- Documentation: [View docs](https://github.com/okikiolaamhed/Winery-tasting-room-direct-shipping-compliance/wiki)

## Acknowledgments

Built with support from the Stacks community and wine industry professionals dedicated to responsible direct-to-consumer commerce.

## Disclaimer

This platform is a compliance tool and does not constitute legal advice. Wineries should consult with legal counsel regarding their specific regulatory obligations.
