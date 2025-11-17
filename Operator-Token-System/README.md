# Platform Reward Token

Version 1.0.0

A Clarity smart contract implementing a fungible token system with operator-delegated transfers and controlled minting capabilities. This implementation provides a flexible reward distribution system with comprehensive access controls and third-party authorization mechanisms.

## Overview

The Platform Reward Token (PRT) is designed for platforms requiring a reward distribution system with granular control over token operations. The contract supports standard fungible token operations while adding operator delegation features that allow authorized third parties to execute transfers on behalf of token holders.

## Token Specifications

- **Token Name**: Platform Reward Token
- **Symbol**: PRT
- **Decimals**: 6
- **Supply Model**: Controlled minting by contract owner

## Features

### Core Functionality

- **Fungible Token Standard**: Native Clarity fungible token implementation
- **Controlled Minting**: Only the contract owner can create new tokens
- **Direct Transfers**: Token holders can transfer their own tokens
- **Operator Delegation**: Token holders can authorize operators to transfer tokens on their behalf
- **Balance Tracking**: Comprehensive balance management for all accounts

### Access Control

- **Owner-Only Minting**: Token creation restricted to contract deployer
- **Operator Authorization**: Granular control over third-party transfer permissions
- **Validation Controls**: Built-in checks for recipient validity and operator legitimacy

## Contract Architecture

### Constants

```clarity
contract-owner         : Principal of the contract deployer
token-name            : "Platform Reward Token"
token-symbol          : "PRT"
token-decimals        : u6
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-UNAUTHORIZED-ACCESS | Caller lacks required permissions |
| u101 | ERR-INSUFFICIENT-BALANCE | Account balance too low for operation |
| u102 | ERR-INVALID-RECIPIENT | Recipient address is invalid |
| u103 | ERR-INVALID-AMOUNT | Token amount is invalid (zero or negative) |
| u104 | ERR-INVALID-OPERATOR | Operator address is invalid |

### Data Structures

**Fungible Token**
```clarity
reward-token : Native fungible token
```

**State Variables**
```clarity
total-minted-supply : uint - Tracks total tokens created
```

**Maps**
```clarity
user-balances : principal -> uint
approved-operators : {owner: principal, operator: principal} -> bool
```

## Public Functions

### mint

Creates new tokens and allocates them to a recipient address.

```clarity
(mint (token-amount uint) (recipient-address principal))
```

**Access**: Contract owner only

**Parameters**:
- `token-amount`: Quantity of tokens to create (must be greater than zero)
- `recipient-address`: Principal to receive the newly minted tokens

**Returns**: `(response bool uint)`

**Validations**:
- Caller must be contract owner
- Token amount must be greater than zero
- Recipient cannot be the contract address

### transfer

Transfers tokens from the caller's balance to a recipient.

```clarity
(transfer (token-amount uint) (recipient-address principal))
```

**Access**: Any token holder

**Parameters**:
- `token-amount`: Quantity of tokens to transfer
- `recipient-address`: Principal to receive the tokens

**Returns**: `(response bool uint)`

**Validations**:
- Token amount must be greater than zero
- Sender must have sufficient balance
- Recipient cannot be the contract address

### approve-operator

Grants an operator permission to transfer tokens on behalf of the caller.

```clarity
(approve-operator (operator-address principal))
```

**Access**: Any account

**Parameters**:
- `operator-address`: Principal to authorize as an operator

**Returns**: `(response bool uint)`

**Validations**:
- Operator cannot be the caller
- Operator cannot be the contract address

### revoke-operator

Removes an operator's permission to transfer tokens on behalf of the caller.

```clarity
(revoke-operator (operator-address principal))
```

**Access**: Any account

**Parameters**:
- `operator-address`: Principal to deauthorize

**Returns**: `(response bool uint)`

**Validations**:
- Operator cannot be the caller
- Operator cannot be the contract address

### transfer-from

Executes a token transfer from an owner to a recipient via an approved operator.

```clarity
(transfer-from (token-amount uint) (owner-address principal) (recipient-address principal))
```

**Access**: Approved operators only

**Parameters**:
- `token-amount`: Quantity of tokens to transfer
- `owner-address`: Principal whose tokens are being transferred
- `recipient-address`: Principal receiving the tokens

**Returns**: `(response bool uint)`

**Validations**:
- Caller must be an approved operator for the owner
- Token amount must be greater than zero
- Owner must have sufficient balance
- Recipient cannot be the contract address

## Read-Only Functions

### get-balance

Retrieves the token balance for a specified account.

```clarity
(get-balance (account principal))
```

**Returns**: `uint` - Token balance (returns u0 if account has no balance)

### get-total-supply

Returns the total circulating supply of tokens.

```clarity
(get-total-supply)
```

**Returns**: `uint` - Total minted token supply

### is-approved-operator

Checks if an operator has approval to act on behalf of an owner.

```clarity
(is-approved-operator (operator principal) (owner principal))
```

**Returns**: `bool` - True if operator is approved, false otherwise

### get-name

Returns the token name.

```clarity
(get-name)
```

**Returns**: `string-ascii` - "Platform Reward Token"

### get-symbol

Returns the token symbol.

```clarity
(get-symbol)
```

**Returns**: `string-ascii` - "PRT"

### get-decimals

Returns the number of decimal places for token amounts.

```clarity
(get-decimals)
```

**Returns**: `uint` - u6