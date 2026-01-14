#  Public Health & Disease Surveillance System

A decentralized blockchain-based system for transparent and immutable health data reporting using Stacks blockchain and Clarity smart contracts.

## 🎯 Overview

This smart contract enables:
- 📊 Anonymous but verifiable disease case reporting
- 💉 Immutable vaccination record keeping
- 🚨 Automated early warning systems
- 🔍 Oracle-triggered alerts for outbreak detection
- 🌍 Official outbreak declarations for coordinated response

## ✨ Key Features

### 🦠 Disease Case Reporting
- Submit anonymous disease reports with hash-based verification
- Track cases by location and disease type
- Automatic severity classification (1-5 scale)
- Verified reporter system for enhanced credibility

### 💊 Vaccination Records
- Permanent vaccination history storage
- Batch number tracking for quality control
- Dose counting and scheduling
- Healthcare provider verification

### ⚠️ Early Warning System
- Automatic alerts when case thresholds are exceeded
- Oracle-based external data integration
- Location-based outbreak detection
- Configurable alert levels (1-3)

### 🌍 Outbreak Declaration System
- Official outbreak declarations by authorized entities
- Structured tracking of significant public health events
- Historical outbreak registry for analysis
- Enhanced coordination capabilities
### 🔗 Contact Tracing System
- Link disease cases to potential contacts for outbreak investigation
- Store up to 10 contact hashes per case for privacy-preserving tracing
- Authorized access for verified reporters and contract owner
- Supports efficient contact network analysis

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Installation
1. Clone the repository
2. Navigate to project directory
3. Run `clarinet check` to validate contracts
4. Use `clarinet console` for testing

## 📝 Usage Examples

### Report a Disease Case
```clarity
(contract-call? .Public-Health---Disease-Surveillance report-disease-case 
  0x1234... 
  "COVID-19" 
  "New York" 
  u3)
```

### Record Vaccination
```clarity
(contract-call? .Public-Health---Disease-Surveillance record-vaccination
  0x5678...
  "COVID-19 mRNA"
  "BATCH001"
  "Dr. Smith"
  u1)
```

### Add Case Contacts
```clarity
(contract-call? .Public-Health---Disease-Surveillance add-case-contacts
  u1
  (list 0x1234... 0x5678...))
```
### Check Case Count by Location
```clarity
### Get Case Contacts
```clarity
(contract-call? .Public-Health---Disease-Surveillance get-case-contacts u1)
```
(contract-call? .Public-Health---Disease-Surveillance get-location-case-count "New York")
```

### Declare an Outbreak
```clarity
(contract-call? .Public-Health---Disease-Surveillance declare-outbreak
  "COVID-19"
  "New York")
```

## 🔧 Contract Functions

### Public Functions
- `add-case-contacts` - Associate contact hashes with a disease case (authorized entities only)
- `report-disease-case` - Submit new disease case
- `record-vaccination` - Record vaccination event
- `verify-case` - Verify reported case (verified reporters only)
- `oracle-trigger-warning` - External oracle alert trigger
- `deactivate-warning` - Deactivate active warning
- `declare-outbreak` - Declare official disease outbreak (authorized entities only)

### Admin Functions (Contract Owner Only)
- `add-verified-reporter` - Add trusted reporter
- `grant-oracle-permission` - Grant oracle access
- `update-oracle-threshold` - Modify alert threshold

- `get-case-contacts` - Retrieve contact hashes associated with a case
### Read-Only Functions
- `get-case` - Retrieve case details
- `get-vaccination-record` - Get vaccination info
- `get-early-warning` - Fetch alert details
- `get-location-case-count` - Location statistics
- `get-disease-total` - Disease statistics
- `get-outbreak` - Retrieve outbreak declaration details
- `get-next-outbreak-id` - Get next available outbreak ID
- 🔗 Privacy-preserving contact tracing capabilities

## 🛡️ Security Features

- 🔐 Hash-based anonymous reporting
- ✅ Verified reporter system
- 🚪 Oracle permission controls
- 📈 Threshold-based alerting
- 🔒 Immutable data storage
- 🏛️ Authorized outbreak declarations

## 🧪 Testing

Run contract tests:
```bash
clarinet test
```

Check contract syntax:
```bash
clarinet check
```

## 📊 Data Privacy

- Patient data is hashed for anonymity
- No personal identifiers stored on-chain
- Verification through cryptographic proofs
- Compliance with health data regulations
- Contact tracing networks for outbreak investigation

## 🌐 Integration

The contract supports integration with:
- Health information systems via oracles
- Government surveillance networks
- Research institutions
- Public health organizations
- Outbreak management and response systems

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Add tests for new functionality
4. Submit pull request

## 📜 License

MIT License - see LICENSE file for details

## 🆘 Emergency Contacts

For critical health emergencies, contact local health authorities immediately. This system is for surveillance and reporting purposes only.

## 🛑 Vaccine Batch Recall System

Empowering health authorities with rapid vaccine safety controls. This system enables authorized entities to flag compromised vaccine batches, preventing further administration and supporting immediate recall operations. By integrating recall checks into vaccination workflows, it ensures public health protocols remain agile and responsive to emerging safety concerns.

### Key Capabilities
- 🔒 Secure batch recall by contract owner
- 🚫 Prevent use of recalled vaccines
- 📊 Real-time recall status verification
- ⚡ Swift response to quality issues

### Usage Examples

#### Recall a Vaccine Batch
```clarity
(contract-call? .Public-Health---Disease-Surveillance recall-vaccine-batch "BATCH001")
```

#### Check Batch Recall Status
```clarity
(contract-call? .Public-Health---Disease-Surveillance is-batch-recalled "BATCH001")
```

### Contract Functions
- `recall-vaccine-batch` - Flag a vaccine batch as recalled (contract owner only)
- `is-batch-recalled` - Verify recall status of a vaccine batch

---

Built with ❤️ for global health transparency
