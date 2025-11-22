# SocialPass Login Smart Contract

A Clarity smart contract for the Stacks blockchain that enables seamless Web2-to-Web3 onboarding through social media authentication, with built-in gas sponsorship for new users.

## Overview

SocialPass Login bridges the gap between traditional social media authentication and decentralized applications (dApps). Users can sign in with their existing social media accounts (Google, Twitter, GitHub, Discord) and interact with blockchain applications without worrying about initial gas costs during onboarding.

## Features

### 🔐 Social Authentication
- Support for multiple social providers (Google, Twitter, GitHub, Discord)
- Secure mapping of social identities to blockchain principals
- User profile management with activation controls

### ⏱️ Session Management
- 30-day session duration (approximately 4,320 blocks)
- Automatic session tracking and validation
- Session refresh capabilities
- Last interaction timestamps

### ⛽ Gas Sponsorship
- Sponsor gas costs for new user onboarding
- Track sponsored amounts per user
- Configurable gas budget management
- Transaction-level sponsorship records

### 🎮 dApp Integration
- Whitelist approved dApps
- Track user interactions with dApps
- Admin controls for dApp management

## Contract Functions

### Public Functions

#### `register-user`
Register a new user with social media credentials.

```clarity
(register-user (provider (string-ascii 20)) (social-id (string-ascii 100)))
```

**Parameters:**
- `provider`: Social media provider ("google", "twitter", "github", "discord")
- `social-id`: Unique identifier from the social provider

**Returns:** `(ok true)` on success

**Errors:**
- `err-already-registered (u101)`: User already has an account
- `err-invalid-provider (u103)`: Provider not supported

---

#### `sponsor-onboarding`
Sponsor gas costs for a user's onboarding transactions.

```clarity
(sponsor-onboarding (user principal) (amount uint))
```

**Parameters:**
- `user`: Principal address of the user
- `amount`: Amount of gas to sponsor (in micro-STX)

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-registered (u102)`: User not found
- `err-insufficient-gas-budget (u105)`: Not enough gas budget remaining

---

#### `refresh-session`
Extend the current user's session by 30 days.

```clarity
(refresh-session)
```

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-registered (u102)`: User not found or inactive

---

#### `record-interaction`
Record a user's interaction with a dApp.

```clarity
(record-interaction (dapp principal))
```

**Parameters:**
- `dapp`: Principal address of the dApp

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-registered (u102)`: User not found
- `err-session-expired (u104)`: User's session has expired
- `err-invalid-provider (u103)`: dApp not approved

---

### Admin Functions

#### `approve-dapp`
Add a dApp to the approved whitelist.

```clarity
(approve-dapp (dapp principal))
```

**Access:** Contract owner only

---

#### `revoke-dapp`
Remove a dApp from the approved whitelist.

```clarity
(revoke-dapp (dapp principal))
```

**Access:** Contract owner only

---

#### `update-gas-budget`
Update the total gas budget available for sponsorship.

```clarity
(update-gas-budget (new-budget uint))
```

**Access:** Contract owner only

---

#### `deactivate-user`
Deactivate a user account (emergency function).

```clarity
(deactivate-user (user principal))
```

**Access:** Contract owner only

---

### Read-Only Functions

#### `get-user-profile`
Retrieve a user's profile information.

```clarity
(get-user-profile (user principal))
```

**Returns:** User profile or `none`

---

#### `get-user-session`
Get the current session details for a user.

```clarity
(get-user-session (user principal))
```

**Returns:** Session data or `none`

---

#### `is-session-valid`
Check if a user's session is still active.

```clarity
(is-session-valid (user principal))
```

**Returns:** `(ok true)` or `(ok false)`

---

#### `get-gas-sponsorship`
Get gas sponsorship records for a user.

```clarity
(get-gas-sponsorship (user principal))
```

**Returns:** Sponsorship data or `none`

---

#### `is-dapp-approved`
Check if a dApp is approved for interactions.

```clarity
(is-dapp-approved (dapp principal))
```

**Returns:** `(ok true)` or `(ok false)`

---

#### `get-gas-budget-info`
Get current gas budget information.

```clarity
(get-gas-budget-info)
```

**Returns:** 
```clarity
{
  total-budget: uint,
  spent: uint,
  remaining: uint
}
```

---

## Data Structures

### User Profile
```clarity
{
  social-provider: (string-ascii 20),
  social-id: (string-ascii 100),
  registered-at: uint,
  is-active: bool,
  onboarding-sponsored: bool
}
```

### User Session
```clarity
{
  session-start: uint,
  session-end: uint,
  last-interaction: uint
}
```

### Gas Sponsorship
```clarity
{
  sponsored-amount: uint,
  transactions-sponsored: uint
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action requires contract owner |
| u101 | `err-already-registered` | User already registered |
| u102 | `err-not-registered` | User not found |
| u103 | `err-invalid-provider` | Invalid social provider or unapproved dApp |
| u104 | `err-session-expired` | User session has expired |
| u105 | `err-insufficient-gas-budget` | Not enough gas budget available |

## Usage Example

### 1. Register a New User

```clarity
(contract-call? .socialpass-login register-user "google" "user123@gmail.com")
```

### 2. Sponsor User Onboarding

```clarity
(contract-call? .socialpass-login sponsor-onboarding 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u50000)
```

### 3. Approve a dApp

```clarity
(contract-call? .socialpass-login approve-dapp 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### 4. Record User Interaction

```clarity
(contract-call? .socialpass-login record-interaction 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### 5. Check Session Validity

```clarity
(contract-call? .socialpass-login is-session-valid 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet configured

### Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd socialpass-login
   ```

2. **Check contract syntax**
   ```bash
   clarinet check
   ```

3. **Run tests**
   ```bash
   npm install
   npm test
   ```

4. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

5. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## Configuration

### Gas Budget
Default gas budget is set to 1,000,000 micro-STX. Update using:

```clarity
(contract-call? .socialpass-login update-gas-budget u2000000)
```

### Session Duration
Default session duration is 30 days (4,320 blocks). To modify, update the `session-duration` constant in the contract before deployment.

## Security Considerations

1. **Contract Owner**: The deploying address becomes the contract owner with admin privileges
2. **Gas Budget**: Monitor gas budget to ensure sufficient funds for sponsorship
3. **dApp Approval**: Only approve trusted dApps to prevent abuse
4. **Session Management**: Users should refresh sessions before expiration
5. **Social ID Privacy**: Social IDs are stored on-chain; consider hashing sensitive identifiers

## Integration Guide

### For dApp Developers

1. **Get Approved**: Contact contract owner to whitelist your dApp
2. **Check User Registration**: Use `get-user-profile` to verify users
3. **Validate Sessions**: Call `is-session-valid` before interactions
4. **Record Interactions**: Use `record-interaction` to track user activity

### For Frontend Applications

```javascript
// Example using @stacks/transactions
import { makeContractCall } from '@stacks/transactions';

const registerUser = async (provider, socialId) => {
  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'socialpass-login',
    functionName: 'register-user',
    functionArgs: [stringAsciiCV(provider), stringAsciiCV(socialId)],
    network: new StacksTestnet(),
  };
  
  const transaction = await makeContractCall(txOptions);
  return broadcastTransaction(transaction, network);
};
```

## Roadmap

- [ ] Multi-signature support for admin functions
- [ ] Dynamic session duration based on user activity
- [ ] Gas sponsorship tiers
- [ ] Integration with popular Web2 OAuth providers
- [ ] Analytics dashboard for dApp interactions
- [ ] Batch registration for onboarding campaigns

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
