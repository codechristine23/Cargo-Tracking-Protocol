# Cargo Tracking Protocol

A decentralized cargo shipment tracking system for aviation logistics built on Stacks blockchain.

## Overview

This protocol enables transparent and immutable tracking of cargo shipments through the aviation supply chain, providing real-time visibility to all stakeholders.

## Features

- **Shipment Creation**: Create new cargo shipments with detailed metadata
- **Real-time Tracking**: Update shipment status and location throughout journey
- **Carrier Authorization**: Manage authorized carrier network
- **Multi-party Visibility**: Transparent tracking for senders, recipients, and carriers
- **Delivery Confirmation**: Secure delivery confirmation system

## Contract Functions

### Public Functions

- `authorize-carrier`: Add authorized carriers to the network
- `create-shipment`: Create new cargo shipments
- `update-shipment-status`: Update shipment status and location
- `confirm-delivery`: Confirm successful delivery

### Read-Only Functions

- `get-shipment`: Retrieve complete shipment information
- `get-tracking-update`: Get specific tracking update details
- `get-carrier-auth`: Check carrier authorization status
- `get-shipment-status`: Get current shipment status
- `is-shipment-delivered`: Check if shipment is delivered

## Shipment Status Codes

- `1`: Created
- `2`: Picked Up
- `3`: In Transit
- `4`: Delivered
- `5`: Cancelled

## Usage

1. Create shipment using `create-shipment`
2. Authorized carriers update status via `update-shipment-status`
3. Track shipment progress through status updates
4. Recipients confirm delivery with `confirm-delivery`

## Benefits

- Complete shipment transparency
- Immutable tracking history
- Reduced disputes through verifiable records
- Enhanced supply chain efficiency

## License

MIT License