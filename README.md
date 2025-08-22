# Nail Salon & Beauty Services Management System

A comprehensive blockchain-based management system for nail salons and beauty services built with Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a complete solution for managing nail salon operations including appointment booking, service management, health compliance tracking, loyalty programs, and sanitation protocols.

## Features

### 🎯 Core Services
- **Service Management**: Define services with pricing, duration, and requirements
- **Appointment Booking**: Schedule appointments with conflict prevention
- **Pricing Transparency**: Clear pricing structure with package deals
- **Service Categories**: Organize services by type (manicure, pedicure, nail art, etc.)

### 🏥 Health & Safety Compliance
- **Compliance Documentation**: Track health certificates and safety protocols
- **Expiration Monitoring**: Automatic alerts for expiring certifications
- **Audit Trail**: Complete history of compliance activities
- **Regulatory Reporting**: Generate compliance reports

### 💎 Customer Loyalty & Packages
- **Points System**: Earn points for services and referrals
- **Package Deals**: Multi-service packages with discounts
- **Membership Tiers**: Bronze, Silver, Gold, Platinum levels
- **Reward Redemption**: Use points for services and products

### 🧼 Sanitation & Equipment Management
- **Equipment Tracking**: Monitor sterilization cycles and maintenance
- **Protocol Compliance**: Ensure proper sanitation procedures
- **Supply Management**: Track sanitization supplies and inventory
- **Safety Standards**: Maintain industry safety standards

### 📅 Advanced Booking Features
- **Conflict Prevention**: Automatic scheduling conflict detection
- **Service Dependencies**: Handle multi-step service requirements
- **Staff Assignment**: Assign specific technicians to appointments
- **Cancellation Management**: Handle cancellations and rescheduling

## Smart Contracts

### 1. salon-services.clar
Manages service definitions, pricing, and categories.

**Key Functions:**
- `add-service`: Add new services with pricing and duration
- `update-service-price`: Modify service pricing
- `get-service-details`: Retrieve service information
- `calculate-total-cost`: Calculate costs including packages

### 2. appointment-booking.clar
Handles appointment scheduling and management.

**Key Functions:**
- `book-appointment`: Schedule new appointments
- `cancel-appointment`: Cancel existing appointments
- `reschedule-appointment`: Move appointments to new times
- `check-availability`: Verify time slot availability

### 3. compliance-tracking.clar
Tracks health and safety compliance documentation.

**Key Functions:**
- `add-compliance-record`: Record new compliance documentation
- `update-compliance-status`: Update compliance status
- `check-compliance-expiry`: Monitor expiring certifications
- `generate-compliance-report`: Create compliance reports

### 4. loyalty-program.clar
Manages customer loyalty points and membership tiers.

**Key Functions:**
- `add-loyalty-points`: Award points for services
- `redeem-points`: Use points for discounts
- `upgrade-membership`: Advance customer tier
- `create-package-deal`: Define service packages

### 5. sanitation-protocols.clar
Manages equipment sanitation and safety protocols.

**Key Functions:**
- `log-sterilization`: Record equipment sterilization
- `check-equipment-status`: Verify equipment readiness
- `update-protocol-compliance`: Track protocol adherence
- `schedule-maintenance`: Plan equipment maintenance

## Data Types

### Service
- `service-id`: Unique identifier
- `name`: Service name
- `category`: Service category
- `price`: Service cost in microSTX
- `duration`: Service duration in minutes
- `requirements`: Special requirements or notes

### Appointment
- `appointment-id`: Unique identifier
- `customer`: Customer principal
- `service-id`: Requested service
- `scheduled-time`: Appointment timestamp
- `status`: Current status (scheduled, completed, cancelled)
- `technician`: Assigned staff member

### Compliance Record
- `record-id`: Unique identifier
- `compliance-type`: Type of compliance (health cert, safety training)
- `issue-date`: When compliance was achieved
- `expiry-date`: When compliance expires
- `status`: Current compliance status

### Loyalty Account
- `customer`: Customer principal
- `points-balance`: Available loyalty points
- `membership-tier`: Current membership level
- `total-spent`: Lifetime spending amount
- `join-date`: Account creation date

## Installation & Setup

1. **Install Clarinet**
   \`\`\`bash
   npm install -g @hirosystems/clarinet-cli
   \`\`\`

2. **Initialize Project**
   \`\`\`bash
   clarinet new nail-salon-system
   cd nail-salon-system
   \`\`\`

3. **Deploy Contracts**
   \`\`\`bash
   clarinet deploy --testnet
   \`\`\`

4. **Run Tests**
   \`\`\`bash
   npm test
   \`\`\`

## Usage Examples

### Booking an Appointment
```clarity
(contract-call? .appointment-booking book-appointment 
  u1 ;; service-id for basic manicure
  u1640995200 ;; timestamp for appointment
  "Special request: French tips")
