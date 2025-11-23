# LuxeVerify

A Stacks blockchain smart contract system for authenticating and tracking luxury assets through NFT-based certificates of authenticity and provenance.

## Overview

LuxeVerify provides an immutable, on-chain solution for verifying the authenticity and tracking the ownership history of luxury goods. Each luxury asset is represented as a unique non-fungible token (NFT) that contains detailed metadata about the asset, its certification, and complete provenance history.

## Features

- **NFT-Based Authentication**: Mint unique tokens tied to luxury assets as certificates of authenticity
- **Authorized Certifier System**: Only approved certifiers can mint new asset tokens
- **Comprehensive Asset Metadata**: Store detailed information including brand, serial number, and manufacture date
- **Provenance Tracking**: Automatic tracking of ownership transfers and complete asset history
- **Immutable Records**: Leverage blockchain technology for tamper-proof certification
- **Flexible Metadata**: Support for external metadata URIs with owner-controlled updates
- **Burn Functionality**: Asset owners can burn tokens when needed
- **SIP-009 Compliant**: Implements the standard NFT trait interface

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Contract Name**: LuxeVerify
- **NFT Asset**: luxe-asset
- **Clarity Version**: 3
- **Epoch**: Latest

### Data Structures

The contract maintains several key data structures:

1. **Asset Details Map**: Stores comprehensive information for each token
   - Asset type (up to 50 characters)
   - Brand name (up to 50 characters)
   - Serial number (up to 100 characters)
   - Manufacture date (Unix timestamp)
   - Certifier principal
   - Certification date (block height)

2. **Token URIs**: Links each token to external metadata (256 character ASCII)

3. **Provenance History**: Tracks the number of transfers for each token

4. **Authorized Certifiers**: Manages which principals can mint new tokens

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for development dependencies)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd LuxeVerify
```

2. Navigate to the contract directory:
```bash
cd LuxeVerify_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Minting a New Asset

Only authorized certifiers can mint new luxury asset NFTs:

```clarity
(contract-call? .LuxeVerify mint-asset
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
  "Watch"                                      ;; asset-type
  "Rolex"                                      ;; brand
  "12345-ABC-2023"                            ;; serial-number
  u1672531200                                 ;; manufacture-date
  "ipfs://QmX...metadata.json"                ;; metadata-uri
)
```

### Transferring an Asset

Asset owners can transfer their tokens to new owners:

```clarity
(contract-call? .LuxeVerify transfer
  u1                                          ;; token-id
  tx-sender                                   ;; sender (must be caller)
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; recipient
)
```

### Querying Asset Details

Read-only function to retrieve asset information:

```clarity
(contract-call? .LuxeVerify get-asset-details u1)
```

Returns:
```clarity
{
  asset-type: "Watch",
  brand: "Rolex",
  serial-number: "12345-ABC-2023",
  manufacture-date: u1672531200,
  certified-by: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM,
  certification-date: u12345
}
```

### Checking Provenance History

Track the number of times an asset has been transferred:

```clarity
(contract-call? .LuxeVerify get-provenance-history u1)
```

### Managing Certifiers

Contract owner can add or remove authorized certifiers:

```clarity
(contract-call? .LuxeVerify set-authorized-certifier
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; certifier address
  true                                        ;; authorized (true/false)
)
```

## Contract Functions

### Public Functions

#### mint-asset
Mints a new luxury asset NFT with complete authentication details.

**Parameters:**
- `recipient` (principal): Address to receive the NFT
- `asset-type` (string-ascii 50): Category of the luxury asset
- `brand` (string-ascii 50): Brand or manufacturer name
- `serial-number` (string-ascii 100): Unique serial or identification number
- `manufacture-date` (uint): Unix timestamp of manufacture
- `metadata-uri` (string-ascii 256): URI pointing to additional metadata

**Returns:** `(response uint uint)` - Token ID on success

**Access:** Authorized certifiers only

#### transfer
Transfers an NFT to a new owner and updates provenance history.

**Parameters:**
- `token-id` (uint): ID of the token to transfer
- `sender` (principal): Current owner (must be tx-sender)
- `recipient` (principal): New owner address

**Returns:** `(response bool uint)`

**Access:** Token owner only

#### set-token-uri
Updates the metadata URI for a token.

**Parameters:**
- `token-id` (uint): ID of the token
- `new-uri` (string-ascii 256): New metadata URI

**Returns:** `(response bool uint)`

**Access:** Token owner only

#### burn
Permanently destroys an NFT.

**Parameters:**
- `token-id` (uint): ID of the token to burn

**Returns:** `(response bool uint)`

**Access:** Token owner only

#### set-authorized-certifier
Adds or removes an authorized certifier.

**Parameters:**
- `certifier` (principal): Address of the certifier
- `authorized` (bool): Authorization status

**Returns:** `(response bool uint)`

**Access:** Contract owner only

### Read-Only Functions

#### get-last-token-id
Returns the ID of the most recently minted token.

**Returns:** `(response uint uint)`

#### get-token-uri
Retrieves the metadata URI for a token.

**Parameters:**
- `token-id` (uint): ID of the token

**Returns:** `(response (optional (string-ascii 256)) uint)`

#### get-asset-details
Retrieves complete asset details for a token.

**Parameters:**
- `token-id` (uint): ID of the token

**Returns:** `(response (optional {...}) uint)` - Asset details object or none

#### get-provenance-history
Gets the transfer count for a token.

**Parameters:**
- `token-id` (uint): ID of the token

**Returns:** `(response (optional uint) uint)` - Number of transfers

#### is-authorized-certifier
Checks if an address is an authorized certifier.

**Parameters:**
- `address` (principal): Address to check

**Returns:** `(response bool uint)`

#### get-owner
Returns the current owner of a token.

**Parameters:**
- `token-id` (uint): ID of the token

**Returns:** `(response (optional principal) uint)`

## Deployment Guide

### Testing with Clarinet

1. Run the test console:
```bash
clarinet console
```

2. Test contract functions in the REPL:
```clarity
(contract-call? .LuxeVerify get-last-token-id)
```

3. Run unit tests (if configured):
```bash
clarinet test
```

### Deploying to Devnet

1. Start the devnet:
```bash
clarinet integrate
```

2. Deploy contracts as configured in `Clarinet.toml`

### Deploying to Testnet

1. Configure your deployment wallet in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Deploying to Mainnet

1. Review and update `settings/Mainnet.toml` with your configuration

2. Thoroughly test all functionality on testnet first

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract deployment on a Stacks explorer

## Error Codes

The contract uses the following error codes:

- `u100` - `err-owner-only`: Action restricted to contract owner
- `u101` - `err-not-token-owner`: Caller is not the token owner
- `u102` - `err-token-exists`: Token ID already exists
- `u103` - `err-token-not-found`: Token ID does not exist
- `u104` - `err-unauthorized`: Caller is not an authorized certifier
- `u105` - `err-invalid-asset`: Invalid asset data provided

## Security Notes

### Access Control

- **Contract Owner**: The deploying address becomes the contract owner with exclusive rights to manage authorized certifiers
- **Authorized Certifiers**: Only addresses explicitly authorized by the contract owner can mint new asset tokens
- **Token Owners**: Only the current token owner can transfer, update metadata, or burn their tokens

### Best Practices

1. **Certifier Management**: Carefully vet and manage authorized certifiers, as they can mint new tokens
2. **Metadata URIs**: Use decentralized storage (IPFS, Arweave) for metadata to ensure permanence
3. **Serial Numbers**: Ensure serial numbers are unique and verifiable off-chain
4. **Owner Verification**: The contract owner address should be secured with a hardware wallet or multi-sig
5. **Immutable Data**: Asset details cannot be modified after minting; ensure accuracy before minting

### Known Limitations

- Asset details (type, brand, serial number, manufacture date) cannot be updated after minting
- Provenance history only tracks transfer count, not detailed transfer records
- No built-in mechanism to freeze tokens or prevent transfers
- Metadata URIs can be updated by token owners, which may affect authenticity verification

## Development

### Project Structure

```
LuxeVerify/
├── LuxeVerify_contract/
│   ├── contracts/
│   │   └── LuxeVerify.clar       # Main contract
│   ├── settings/
│   │   ├── Devnet.toml           # Devnet configuration
│   │   ├── Testnet.toml          # Testnet configuration
│   │   └── Mainnet.toml          # Mainnet configuration
│   ├── Clarinet.toml             # Project configuration
│   └── package.json              # Node.js dependencies
└── README.md                      # This file
```

### Contributing

When contributing to this project:

1. Test all changes thoroughly using Clarinet
2. Ensure code follows Clarity best practices
3. Update documentation for any function changes
4. Add appropriate error handling
5. Verify gas costs for new functions

## License

Specify your license here.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the development team.

## Version History

- **1.0.0**: Initial release with core NFT minting, transfer, and provenance tracking functionality
