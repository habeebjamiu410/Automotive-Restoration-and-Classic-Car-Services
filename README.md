# Automotive Restoration and Classic Car Services

A comprehensive blockchain-based system for managing automotive restoration projects, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a complete solution for classic car restoration management, including vehicle registration, project tracking, parts sourcing, specialist coordination, and value certification. All data is stored on-chain, ensuring transparency, immutability, and trust between all parties involved in the restoration process.

## System Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Vehicle Registry Contract (`vehicle-registry.clar`)
- **Purpose**: Central registry for all vehicles in the system
- **Key Features**:
    - Vehicle registration with VIN, make, model, year, and specifications
    - Complete vehicle history tracking with timestamped entries
    - Modification documentation with parts and specialist information
    - Ownership transfer management
    - Authentication and authorization controls

### 2. Restoration Project Manager (`restoration-manager.clar`)
- **Purpose**: Manages restoration projects from inception to completion
- **Key Features**:
    - Project creation with budget and timeline management
    - Milestone-based progress tracking
    - Real-time completion percentage calculation
    - Project status management (Planning, In-Progress, On-Hold, Completed, Cancelled)
    - Cost tracking with actual vs. estimated comparisons
    - Project manager assignment and coordination

### 3. Parts Sourcing System (`parts-sourcing.clar`)
- **Purpose**: Comprehensive parts catalog and procurement management
- **Key Features**:
    - Extensive parts catalog with OEM and aftermarket parts
    - Supplier registration and management
    - Inventory tracking with multiple condition levels
    - Parts request workflow with status tracking
    - Supplier rating and review system
    - Price comparison and lead time management

### 4. Specialist Coordination Contract (`specialist-coordination.clar`)
- **Purpose**: Manages specialist registration, assignments, and work coordination
- **Key Features**:
    - Specialist registration with skills and certifications
    - Work assignment management with availability checking
    - Progress tracking with photo documentation
    - Performance rating system
    - Availability and scheduling management
    - Payment and billing coordination

### 5. Value Certification Contract (`value-certification.clar`)
- **Purpose**: Handles vehicle appraisals and value certifications
- **Key Features**:
    - Certified appraiser registration and verification
    - Multiple certification types (Appraisal, Authenticity, Restoration Quality, Insurance, Concours)
    - Market comparable tracking
    - Certification expiry management
    - Documentation and photo hash storage

## Key Benefits

### For Vehicle Owners
- **Transparent Project Management**: Real-time visibility into restoration progress, costs, and timelines
- **Verified Specialist Network**: Access to certified and rated restoration specialists
- **Complete Vehicle History**: Immutable record of all work performed and parts used
- **Value Documentation**: Professional appraisals and certifications for insurance and resale

### For Restoration Specialists
- **Professional Profile Management**: Showcase skills, certifications, and customer ratings
- **Streamlined Work Assignment**: Efficient project matching based on skills and availability
- **Progress Documentation**: Easy tracking and reporting of work completed
- **Payment Transparency**: Clear billing and payment coordination

### For Parts Suppliers
- **Inventory Management**: Comprehensive catalog and stock tracking
- **Customer Reach**: Access to restoration projects requiring specific parts
- **Performance Tracking**: Build reputation through delivery and quality ratings
- **Market Intelligence**: Insights into parts demand and pricing

### For Appraisers
- **Certification Management**: Professional credential verification and tracking
- **Work Documentation**: Comprehensive appraisal records with supporting evidence
- **Market Data**: Access to comparable sales and restoration costs
- **Professional Network**: Connection to restoration projects requiring certification

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity 2.4
- **Runtime**: Epoch 2.4

### Contract Features
- **Native Clarity Syntax**: Pure Clarity implementation without HTML encoding
- **No Cross-Contract Calls**: Self-contained contract architecture
- **Comprehensive Error Handling**: Detailed error codes for all failure scenarios
- **Authorization Controls**: Multi-level permission system
- **Data Validation**: Extensive input validation and constraint checking

### Testing Framework
- **Test Runner**: Vitest
- **Coverage**: Comprehensive test suite covering all contract functions
- **Test Types**: Unit tests, integration tests, and error condition testing

## Installation and Setup

### Prerequisites
- Node.js (v18 or higher)
- Clarinet CLI
- Git

### Installation Steps

1. **Clone the Repository**
   \`\`\`bash
   git clone <repository-url>
   cd automotive-restoration-contracts
   \`\`\`

2. **Install Dependencies**
   \`\`\`bash
   npm install
   \`\`\`

3. **Run Tests**
   \`\`\`bash
   npm test
   \`\`\`

4. **Deploy Contracts**
   \`\`\`bash
   clarinet deploy --testnet
   \`\`\`

### Configuration

The system uses the following configuration files:

- `Clarinet.toml`: Contract deployment configuration
- `package.json`: Node.js dependencies and scripts
- `vitest.config.js`: Test configuration

## Usage Examples

### Vehicle Registration

```clarity
;; Register a new vehicle
(contract-call? .vehicle-registry register-vehicle
  "JH4KA8260MC000001"  ;; VIN
  "Honda"              ;; Make
  "NSX"                ;; Model
  u1991                ;; Year
  "Red"                ;; Color
  "V6"                 ;; Engine Type
  "Manual"             ;; Transmission
  true                 ;; Is Classic
  u150000              ;; Estimated Value
)
