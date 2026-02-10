
## Overview

The Crop Rotation Tracker enables farmers and agricultural managers to:

- Register land parcels with detailed metadata (size, soil type, location)
- Record crop planting events with specific varieties and planting dates
- Track complete rotation cycles across multiple growing seasons
- Document soil health assessments including pH, nitrogen, phosphorus, and potassium levels
- Log fertilization applications with type, quantity, and timing
- Monitor rotation compliance and generate historical analytics
- Maintain verifiable records for organic certification and sustainable farming practices

## Core Features

### Land Parcel Management
Register and manage agricultural land parcels with comprehensive tracking of ownership, size, soil characteristics, and current status.

### Crop Rotation Recording
Document each planting event with crop type, variety, planting date, and expected harvest timing to maintain complete rotation history.

### Soil Health Monitoring
Track essential soil metrics over time to identify trends, degradation, or improvements resulting from rotation practices.

### Fertilization Logging
Record all fertilizer applications including organic and synthetic inputs, quantities, and application methods.

### Rotation Cycle Analysis
Calculate rotation patterns, sequence compliance, and time-based metrics to optimize future planting decisions.

## Data Structures

### Land Parcels
- Unique parcel identifiers
- Owner principal addresses
- Geographic coordinates and size (hectares)
- Soil type classification
- Registration and last activity timestamps
- Active status tracking

### Planting Records
- Sequential planting identifiers
- Associated parcel references
- Crop type and variety specifications
- Planting and expected harvest dates
- Growth season categorization
- Previous crop references for rotation tracking

### Soil Assessments
- Timestamped measurement records
- pH levels (scaled for precision)
- NPK (Nitrogen, Phosphorus, Potassium) percentages
- Organic matter content
- Related parcel associations

### Fertilization Events
- Application tracking numbers
- Fertilizer type and composition
- Quantity applied (kg per hectare)
- Application dates and methods
- Parcel and crop associations

## Use Cases

1. **Sustainable Farm Management**: Maintain detailed rotation records to prevent soil depletion and optimize crop yields
2. **Organic Certification**: Provide verifiable, immutable records for certification bodies
3. **Research and Analytics**: Analyze long-term relationships between rotation patterns and soil health
4. **Compliance Reporting**: Generate transparent reports for regulatory requirements
5. **Knowledge Sharing**: Enable agricultural extension services to identify best practices

## Technical Specifications

- **Language**: Clarity Smart Contract
- **Blockchain**: Stacks
- **Data Storage**: On-chain maps and sequential counters
- **Access Control**: Owner-based permissions with administrative functions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm/yarn

### Installation

```bash
# Clone and navigate to project
cd crop-rotation-tracker

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Functions

### Administrative
- `register-parcel`: Add new land parcels to the system
- `update-parcel-status`: Modify parcel active/inactive status

### Operational
- `record-planting`: Log new crop plantings with rotation data
- `record-soil-assessment`: Document soil health measurements
- `record-fertilization`: Track fertilizer applications

### Read-Only Queries
- `get-parcel`: Retrieve complete parcel information
- `get-planting`: Access specific planting records
- `get-soil-assessment`: Query soil health data
- `get-parcel-planting-history`: List all plantings for a parcel
- `calculate-rotation-days`: Compute time intervals between crops

## Security Model

- Parcel registration restricted to contract owner (initial version)
- All records are immutable once created
- Public read access for transparency
- Future extensions may include multi-signature controls

## Future Enhancements

- Weather data integration
- Yield tracking and correlation analysis
- Pest and disease reporting
- Water usage monitoring
- Carbon sequestration calculations
- Multi-owner cooperative management

## License

MIT License - Open source for agricultural innovation
