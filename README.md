# Veterinary Referral Network

A decentralized animal healthcare platform built on the Stacks blockchain using Clarity smart contracts. This system coordinates specialist referrals, medical records transfer, multi-practice care, and treatment plan tracking for veterinary patients.

## Overview

The Veterinary Referral Network enables seamless coordination between primary veterinary practices and specialists. Pet owners, veterinarians, and specialist clinics can securely manage referrals, transfer medical records, schedule appointments, track treatment plans, and coordinate multi-practice care—all through transparent smart contracts.

## Features

### Referral Management
- **Referral Creation**: Primary care vets can create specialist referrals with medical context
- **Specialist Assignment**: Route referrals to appropriate specialists based on expertise
- **Status Tracking**: Monitor referral status from initiation through completion
- **Urgency Levels**: Prioritize urgent cases requiring immediate specialist attention
- **Referral History**: Maintain complete audit trail of all referrals

### Medical Records Transfer
- **Secure Record Sharing**: Transfer medical records between practices with patient consent
- **Record Versioning**: Track updates and amendments to medical records over time
- **Access Control**: Ensure only authorized practitioners can access sensitive medical data
- **Transfer Verification**: Cryptographic verification of record authenticity
- **Comprehensive History**: Complete medical history accessible across network

### Appointment Scheduling
- **Specialist Appointments**: Schedule consultations with referred specialists
- **Availability Management**: Track specialist availability and booking windows
- **Appointment Confirmation**: Automated confirmation and notification system
- **Rescheduling**: Flexible rescheduling with conflict detection
- **Multi-Party Coordination**: Coordinate between owner, primary vet, and specialist

### Treatment Plan Tracking
- **Plan Creation**: Specialists can create detailed treatment plans
- **Progress Monitoring**: Track treatment milestones and outcomes
- **Collaborative Care**: Enable both primary and specialist vets to update plans
- **Compliance Tracking**: Monitor adherence to prescribed treatment protocols
- **Outcome Recording**: Document treatment effectiveness and results

### Multi-Practice Care Coordination
- **Practice Registry**: Maintain network of participating veterinary practices
- **Specialist Directory**: Searchable directory of specialists by expertise
- **Communication Hub**: Facilitate secure communication between practices
- **Care Continuity**: Ensure smooth handoffs between primary and specialist care
- **Network Analytics**: Track referral patterns and outcomes across network

## Smart Contract Architecture

### Core Components

**veterinary-coordinator.clar**
The main coordination contract handling:
- Referral lifecycle management
- Medical record transfer authorization
- Appointment scheduling and tracking
- Treatment plan creation and monitoring
- Multi-practice coordination
- Practitioner and practice registry

### Data Structures

**Referrals**
```clarity
{
  referral-id: uint,
  patient-id: uint,
  referring-vet: principal,
  specialist: principal,
  specialty-type: (string-ascii 30),
  urgency: (string-ascii 20),
  status: (string-ascii 20),
  created-date: uint
}
```

**Medical Records**
```clarity
{
  record-id: uint,
  patient-id: uint,
  practice: principal,
  record-hash: (buff 32),
  transfer-authorized: bool,
  last-updated: uint
}
```

**Appointments**
```clarity
{
  appointment-id: uint,
  referral-id: uint,
  specialist: principal,
  scheduled-time: uint,
  duration-minutes: uint,
  status: (string-ascii 20),
  confirmed: bool
}
```

**Treatment Plans**
```clarity
{
  plan-id: uint,
  patient-id: uint,
  specialist: principal,
  diagnosis: (string-ascii 100),
  treatment-description: (string-ascii 200),
  start-date: uint,
  status: (string-ascii 20)
}
```

**Practices**
```clarity
{
  practice: principal,
  practice-name: (string-ascii 50),
  specialty: (string-ascii 30),
  is-specialist: bool,
  active: bool
}
```

**Patients**
```clarity
{
  patient-id: uint,
  owner: principal,
  primary-vet: principal,
  species: (string-ascii 20),
  active: bool
}
```

## Usage Examples

### Register a Practice
```clarity
(contract-call? .veterinary-coordinator register-practice "City Animal Hospital" "general" false)
```

### Register a Patient
```clarity
(contract-call? .veterinary-coordinator register-patient 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM "dog")
```

### Create a Referral
```clarity
(contract-call? .veterinary-coordinator create-referral u1 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG "cardiology" "urgent")
```

### Transfer Medical Records
```clarity
(contract-call? .veterinary-coordinator authorize-record-transfer u1 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Schedule Appointment
```clarity
(contract-call? .veterinary-coordinator schedule-appointment u1 u1620000000 u60)
```

### Create Treatment Plan
```clarity
(contract-call? .veterinary-coordinator create-treatment-plan u1 "Cardiac arrhythmia" "Beta-blocker medication and follow-up ECG")
```

## Security Considerations

- **Access Control**: Only authorized vets can create referrals for their patients
- **Record Privacy**: Medical records require explicit authorization for transfer
- **Practice Verification**: Only registered practices can participate in network
- **Patient Consent**: Patient owner authorization for sensitive operations
- **Data Integrity**: Cryptographic hashes verify medical record authenticity
- **Audit Trail**: Immutable record of all referrals and transfers

## Deployment

1. Install Clarinet: `curl -sL https://clarinet.dev/install.sh | sh`
2. Clone the repository: `git clone <repo-url>`
3. Navigate to project: `cd Veterinary-referral-network`
4. Check contracts: `clarinet check`
5. Run tests: `clarinet test`
6. Deploy: `clarinet deploy`

## Testing

The project includes comprehensive tests covering:
- Practice and patient registration
- Referral creation and routing
- Medical record transfer authorization
- Appointment scheduling and confirmation
- Treatment plan creation and updates
- Multi-practice care coordination workflows

Run tests with: `clarinet test`

## Future Enhancements

- **Telemedicine Integration**: Remote consultation capabilities
- **Prescription Management**: Digital prescription tracking and refill coordination
- **Insurance Claims**: Automated insurance claim submission and tracking
- **Emergency Network**: 24/7 emergency specialist network
- **Mobile App**: Companion app for pet owners to track care
- **AI Diagnostics**: Integration with AI-powered diagnostic assistance
- **Imaging Exchange**: DICOM image transfer between practices

## Benefits

**For Primary Care Vets:**
- Streamlined specialist referral process
- Automated record transfer
- Real-time referral status updates
- Better care coordination

**For Specialists:**
- Organized referral queue
- Complete patient history upon arrival
- Efficient appointment scheduling
- Treatment plan documentation

**For Pet Owners:**
- Transparent care coordination
- Reduced paperwork
- Faster specialist access
- Comprehensive care history

**For the Network:**
- Improved referral efficiency
- Better patient outcomes
- Data-driven insights
- Quality metrics tracking

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

MIT License - see LICENSE file for details

## Support

For questions or issues:
- Open an issue on GitHub
- Contact the development team
- Review documentation at [docs link]

## Acknowledgments

Built with Clarity smart contracts on the Stacks blockchain, enabling transparent and efficient coordination of veterinary specialty care across practice networks.
