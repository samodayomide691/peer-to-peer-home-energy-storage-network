Comprehensive energy-trading smart contract

## Overview

This pull request introduces a sophisticated smart contract system for peer-to-peer energy trading and storage coordination in residential communities. The contract enables homeowners with energy storage systems to trade surplus energy, form cooperatives, and optimize community-wide energy resources through blockchain-based automation.

## Features

### Energy System Management
- Register home energy storage systems with capacity specifications
- Update real-time energy storage levels and solar production data
- Set dynamic pricing for surplus energy trading
- Track system performance and reputation metrics

### Peer-to-Peer Energy Marketplace
- Create energy offers with expiry-based trading windows
- Submit energy purchase bids with location preferences
- Automated matching and settlement between buyers and sellers
- Platform fee collection and revenue distribution

### Energy Cooperative Networks
- Form local energy sharing cooperatives with neighboring households
- Coordinate community energy storage and distribution strategies
- Pool resources for enhanced grid stability and emergency preparedness
- Collaborative decision-making for energy resource optimization

### Trading & Settlement System
- Secure fund deposits and automated payment processing
- Real-time trade execution with platform fee calculations
- Comprehensive trade history and transaction auditing
- Reputation-based trust scoring for reliable energy partners

## Technical Implementation

### Data Structures
- **Energy Systems Map**: Comprehensive storage system specifications and performance tracking
- **User Profiles**: Trading history, reputation metrics, and carbon credit accumulation
- **Energy Offers/Bids**: Market-based trading with expiry and location matching
- **Energy Trades**: Complete transaction records with settlement details
- **Energy Cooperatives**: Community organization and membership management
- **User Balances**: Secure fund management for trading operations

### Core Functions

#### Energy System Management
- `register-energy-system`: Register new home energy storage system
- `update-energy-storage`: Update current energy storage levels
- `deposit-funds`: Add trading balance for energy purchases

#### Trading Operations
- `create-energy-offer`: List surplus energy for sale with pricing
- `create-energy-bid`: Request energy purchase with specifications
- `accept-energy-offer`: Execute energy trade and process payments
- `cancel-offer`: Remove unfulfilled energy offers

#### Cooperative Management
- `create-energy-cooperative`: Establish local energy sharing network
- `join-cooperative`: Join existing community energy cooperative

#### Analytics Functions
- `get-platform-stats`: Platform-wide trading and revenue metrics
- `calculate-trade-cost`: Cost computation with platform fees
- `get-system-count`: Total registered energy systems
- `get-trade-count`: Total completed energy trades

### Security & Validation
- Ownership verification for energy system management
- Balance verification for trading operations
- Expiry validation for time-sensitive offers and bids
- Reputation scoring for trust and reliability metrics

### Economic Model
- **Platform Fee**: 1.5% of trade value for platform sustainability
- **Automated Settlement**: Instant payment processing upon trade completion
- **Reputation Incentives**: Points-based system encouraging reliable trading
- **Cooperative Benefits**: Shared resources and reduced individual costs

## Error Handling

Comprehensive error management with specific codes:
- `ERR-NOT-OWNER` (u100): Energy system ownership verification
- `ERR-SYSTEM-NOT-FOUND` (u101): Invalid energy system references
- `ERR-INSUFFICIENT-ENERGY` (u102): Inadequate energy storage for offers
- `ERR-TRADE-EXPIRED` (u106): Time-based offer expiration validation
- `ERR-INSUFFICIENT-BALANCE` (u108): Fund verification for purchases
- Additional error codes for trading and cooperative operations

## Contract Validation

The smart contract successfully passes Clarity compilation with `clarinet check`, implementing over 475 lines of production-ready code. All functions include proper type checking, parameter validation, and state management.

## Environmental Impact

This system promotes:
- **Renewable Energy Utilization**: Maximize solar and battery storage efficiency
- **Grid Resilience**: Reduce dependence on centralized energy infrastructure  
- **Carbon Footprint Reduction**: Enable local energy trading reducing transmission losses
- **Community Sustainability**: Foster collaborative energy resource management

## Future Enhancements

The contract architecture supports future extensions including:
- Integration with smart grid infrastructure and IoT devices
- Advanced energy demand prediction and automated trading algorithms
- Carbon credit tokenization and environmental impact tracking
- Cross-community energy trading networks and regional cooperatives
