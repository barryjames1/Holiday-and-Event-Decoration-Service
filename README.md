# Holiday and Event Decoration Services

A comprehensive Clarity smart contract system for managing seasonal decoration installation, removal, inventory, and customer satisfaction tracking.

## System Overview

This system provides a complete solution for holiday and event decoration services, built on the Stacks blockchain using Clarity smart contracts. It manages the entire lifecycle of decoration services from booking to completion, with emphasis on sustainability and customer satisfaction.

## Core Features

### 🎄 Service Management
- Seasonal decoration installation and removal scheduling
- Service type categorization (Holiday, Wedding, Corporate, etc.)
- Automated scheduling and conflict resolution
- Service status tracking throughout lifecycle

### 📦 Inventory Management
- Real-time decoration inventory tracking
- Storage location coordination
- Material condition monitoring
- Sustainable reuse tracking and optimization

### 💰 Transparent Pricing
- Dynamic pricing based on service complexity
- Customizable service packages
- Transparent cost breakdown
- Automated billing and payment tracking

### ⭐ Quality Assurance
- Customer satisfaction rating system
- Service completion verification
- Quality metrics tracking
- Feedback collection and analysis

### 🌱 Sustainability Focus
- Material reuse optimization
- Environmental impact tracking
- Sustainable decoration practices
- Waste reduction metrics

## Smart Contract Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Service Management Contract (`service-manager.clar`)
- Core service booking and scheduling
- Service lifecycle management
- Customer and provider registration
- Service status updates

### 2. Inventory Management Contract (`inventory-manager.clar`)
- Decoration item tracking
- Storage location management
- Availability checking
- Condition monitoring

### 3. Pricing and Booking Contract (`pricing-booking.clar`)
- Dynamic pricing calculations
- Service package management
- Booking confirmations
- Payment processing

### 4. Quality Assurance Contract (`quality-assurance.clar`)
- Customer feedback collection
- Service rating system
- Quality metrics tracking
- Performance analytics

### 5. Sustainability Tracker Contract (`sustainability-tracker.clar`)
- Material reuse tracking
- Environmental impact metrics
- Sustainability scoring
- Waste reduction monitoring

## Data Types

### Service Types
- `holiday`: Christmas, Halloween, Easter, etc.
- `wedding`: Wedding ceremonies and receptions
- `corporate`: Business events and celebrations
- `birthday`: Birthday parties and celebrations
- `seasonal`: General seasonal decorations

### Service Status
- `requested`: Initial service request
- `scheduled`: Service scheduled and confirmed
- `in-progress`: Installation/removal in progress
- `completed`: Service completed successfully
- `cancelled`: Service cancelled

### Item Conditions
- `excellent`: Like new condition
- `good`: Minor wear, fully functional
- `fair`: Noticeable wear, still usable
- `poor`: Significant wear, needs repair
- `damaged`: Not usable, needs replacement

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository
   \`\`\`bash
   git clone <repository-url>
   cd holiday-decoration-services
   \`\`\`

2. Install dependencies
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts (testnet)
   \`\`\`bash
   clarinet deploy --testnet
   \`\`\`

## Usage Examples

### Booking a Service
```clarity
;; Book a holiday decoration service
(contract-call? .service-manager book-service
  "holiday"
  "Christmas tree and lights installation"
  u1000000  ;; 1 STX
  u1640995200  ;; December 31, 2021
)
