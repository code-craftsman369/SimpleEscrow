# SimpleEscrow

A secure escrow smart contract with reentrancy protection, deployed on Ethereum Sepolia testnet.

## 🎯 Overview

SimpleEscrow is a decentralized escrow service that enables secure transactions between buyers and sellers with arbiter oversight. The contract holds funds until the buyer confirms delivery or an arbiter resolves disputes.

## ✨ Features

- **Secure Escrow System**: Funds are locked until transaction completion
- **Three-Party System**: Buyer, Seller, and Arbiter roles
- **Reentrancy Protection**: Uses OpenZeppelin's ReentrancyGuard
- **State Management**: Prevents invalid state transitions
- **Access Control**: Role-based function restrictions

## 🔒 Security Features

- **ReentrancyGuard**: Prevents reentrancy attacks
- **Access Modifiers**: Only authorized parties can execute specific functions
- **State Validation**: Ensures correct transaction flow
- **Safe Transfer**: Uses `call` method with error handling

## 📝 Contract Functions

### Core Functions

- `createTransaction()`: Buyer creates transaction and deposits funds
- `completeTransaction()`: Buyer approves and releases funds to seller
- `refundTransaction()`: Arbiter can refund buyer if needed
- `getTransaction()`: View transaction details

## 🚀 Deployment

**Network**: Ethereum Sepolia Testnet  
**Contract Address**: `0x3B115C44B79ce867DcA38C784DF93C12Cb6B1302`  
**Etherscan**: [View on Etherscan](https://sepolia.etherscan.io/address/0x3B115C44B79ce867DcA38C784DF93C12Cb6B1302)

## 🛠️ Technology Stack

- Solidity ^0.8.0
- Hardhat
- OpenZeppelin Contracts
- Ethers.js

## 📊 Test Results
```
SimpleEscrow
  ✔ Should create a transaction
  ✔ Should complete transaction
  ✔ Should refund transaction

3 passing (64ms)
```

## 🎓 Learning Outcomes

- Implemented secure payment escrow logic
- Applied reentrancy attack prevention
- Designed three-party transaction system
- Deployed and verified on testnet

## 👤 Author

**Tatsu**  
GitHub: [@code-craftsman369](https://github.com/code-craftsman369)  
Twitter: [@web3_builder369](https://twitter.com/web3_builder369)

## 📄 License

MIT License