# EV Charging Network - Decentralized Payment System

A smart contract built with Clarity for the Stacks blockchain that enables decentralized payment processing for electric vehicle charging stations.

## Overview

This contract provides a trustless infrastructure for EV charging networks, eliminating intermediaries and enabling direct peer-to-peer payments between EV drivers and charging station operators.

## Features

- **Decentralized Station Registry**: Register and manage charging stations on-chain
- **Dynamic Pricing**: Set and update rates per kWh for each station
- **Session Management**: Track charging sessions with timestamps and energy consumption
- **Automatic Payments**: Direct STX token transfers from users to station owners
- **Revenue Tracking**: Monitor total earnings per charging station
- **Access Control**: Owner-only functions for station management
- **Station Status Control**: Toggle stations active/inactive as needed

## Smart Contract Functions

### Public Functions

#### `register-station`
```clarity
(register-station (location (string-ascii 100)) (rate-per-kwh uint))
```
Registers a new charging station with a location and pricing rate.

**Parameters:**
- `location`: Physical location description (max 100 characters)
- `rate-per-kwh`: Price per kilowatt-hour in micro-STX

**Returns:** Station ID (uint)

#### `start-session`
```clarity
(start-session (station-id uint))
```
Initiates a charging session at a specific station.

**Parameters:**
- `station-id`: ID of the charging station

**Returns:** Session ID (uint)

#### `end-session`
```clarity
(end-session (session-id uint) (energy-kwh uint))
```
Completes a charging session and processes payment.

**Parameters:**
- `session-id`: ID of the active session
- `energy-kwh`: Total energy consumed in kWh

**Returns:** Total payment amount (uint)

#### `update-station-rate`
```clarity
(update-station-rate (station-id uint) (new-rate uint))
```
Updates the pricing rate for a station (owner only).

**Parameters:**
- `station-id`: ID of the station to update
- `new-rate`: New rate per kWh

**Returns:** Boolean success

#### `toggle-station-status`
```clarity
(toggle-station-status (station-id uint))
```
Toggles a station between active and inactive status (owner only).

**Parameters:**
- `station-id`: ID of the station

**Returns:** Boolean success

### Read-Only Functions

#### `get-station`
```clarity
(get-station (station-id uint))
```
Retrieves complete station information.

#### `get-session`
```clarity
(get-session (session-id uint))
```
Retrieves charging session details.

#### `get-station-count`
```clarity
(get-station-count)
```
Returns the total number of registered stations.

#### `get-operator-stations`
```clarity
(get-operator-stations (operator principal))
```
Returns all station IDs owned by an operator.

## Usage Example

### For Charging Station Operators

1. **Register Your Station**
```clarity
(contract-call? .ev-charging register-station "Downtown Station - 123 Main St" u100)
;; Returns: (ok u1) - Your station ID is 1
```

2. **Update Pricing**
```clarity
(contract-call? .ev-charging update-station-rate u1 u150)
;; Updates rate to 150 micro-STX per kWh
```

3. **Manage Availability**
```clarity
(contract-call? .ev-charging toggle-station-status u1)
;; Toggles station online/offline
```

### For EV Drivers

1. **Start Charging**
```clarity
(contract-call? .ev-charging start-session u1)
;; Returns: (ok u1) - Your session ID
```

2. **Complete Charging**
```clarity
(contract-call? .ev-charging end-session u1 u50)
;; Charged 50 kWh, automatically pays station owner
;; Returns: (ok u5000) - Paid 5000 micro-STX
```

## Error Codes

- `u100` - Owner only operation
- `u101` - Station or session not found
- `u102` - Unauthorized access
- `u103` - Resource already exists
- `u104` - Invalid amount (zero or negative)
- `u105` - Session already active
- `u106` - Insufficient payment

## Installation & Testing

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing

### Setup
```bash
# Clone the repository
git clone <repository-url>
cd ev-charging-network

# Install dependencies
npm install

# Run tests
clarinet test
```

### Testing
```bash
# Run Vitest tests
npm test

# Run with coverage
npm run test:coverage
```

## Payment Calculation

Payment is calculated automatically:
```
Total Payment = Energy Consumed (kWh) × Rate per kWh
```

Example: 50 kWh × 100 micro-STX = 5,000 micro-STX (0.005 STX)

## Security Considerations

- All payments are processed atomically on-chain
- Station owners cannot withdraw funds from active sessions
- Users must complete sessions to trigger payment
- Only station owners can modify their station settings
- All transactions are publicly auditable on the blockchain

## Future Enhancements

- [ ] Reservation system for charging slots
- [ ] Loyalty rewards program
- [ ] Multi-token payment support
- [ ] Station reviews and ratings
- [ ] Dynamic pricing based on demand
- [ ] Integration with IoT charging hardware

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions or support, please open an issue on GitHub or contact the development team.

---

Built with ❤️ for a decentralized future of electric mobility