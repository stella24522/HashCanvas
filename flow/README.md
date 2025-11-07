# HashCanvas 

**Dynamic NFTs that evolve with Bitcoin's blockchain**

HashCanvas is a revolutionary NFT platform built on Stacks that creates living, breathing digital art. Each NFT is anchored to Bitcoin blockchain data and evolves over time based on block height, block hashes, and other on-chain metrics.

##  Features

- **Dynamic Evolution**: NFTs change appearance based on Bitcoin blockchain data
- **Bitcoin-Native**: Leverages Stacks' connection to Bitcoin for true decentralization
- **Multiple Evolution Types**: Support for various evolution algorithms (time-based, hash-based, height-based)
- **Built-in Marketplace**: List, buy, and sell HashCanvas NFTs directly
- **Transparent Metadata**: All evolution logic and creation data stored on-chain
- **Low Fees**: 2.5% platform fee on secondary sales

##  How It Works

1. **Mint**: Create a HashCanvas NFT with your chosen evolution type
2. **Evolve**: Your NFT automatically changes based on Bitcoin blockchain data
3. **Track**: Query the current state of your NFT at any block height
4. **Trade**: List your evolving NFT on the built-in marketplace

Each HashCanvas NFT stores:
- Creation block height
- Creation block hash
- Evolution type (determines how it changes)
- Base metadata URI
- Creator information

##  Technical Stack

- **Smart Contract Language**: Clarity
- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Development Framework**: Clarinet
- **Token Standard**: SIP-009 (NFT Standard)

##  Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ (for frontend development)
- Stacks wallet (Hiro Wallet recommended)

### Setup

```bash
# Clone the repository
git clone https://github.com/stella24522/HashCanvas.git
cd hashcanvas

# Check Clarinet installation
clarinet --version

# Run tests
clarinet test

# Start local Clarinet console
clarinet console
```

##  Usage

### Minting a HashCanvas NFT

```clarity
(contract-call? .hashcanvas mint-hashcanvas 
    "My Evolving Art" 
    "hash-pattern" 
    "ipfs://QmYourBaseURI")
```

### Checking Dynamic State

```clarity
(contract-call? .hashcanvas get-dynamic-state u1)
```

Returns:
```clarity
{
    token-id: u1,
    blocks-elapsed: u1440,
    current-block: u2000,
    current-hash: 0x123...,
    evolution-stage: u10
}
```

### Listing for Sale

```clarity
(contract-call? .hashcanvas list-for-sale u1 u1000000) ;; 1 STX
```

### Buying a Token

```clarity
(contract-call? .hashcanvas buy-token u1)
```

##  Evolution Types

HashCanvas supports multiple evolution algorithms:

- **hash-pattern**: Evolves based on patterns in block hashes
- **time-decay**: Changes appearance over time (every ~144 blocks)
- **height-milestone**: Transforms at specific block heights
- **hash-intensity**: Responds to hash complexity/difficulty

##  Project Structure

```
hashcanvas/
├── contracts/
│   └── hashcanvas.clar          # Main NFT contract
├── tests/
│   └── hashcanvas_test.ts       # Contract tests
├── settings/
│   └── Devnet.toml              # Network configuration
├── Clarinet.toml                # Project configuration
└── README.md
```

##  Security Considerations

- Contract ownership is immutable after deployment
- All transfers require sender authorization
- Platform fees are capped and transparent
- No external contract calls to prevent reentrancy
- Metadata is immutable once minted

##  Roadmap

- [ ] **Phase 1**: Smart contract deployment (Q4 2024)
- [ ] **Phase 2**: Web interface for minting and viewing
- [ ] **Phase 3**: Advanced evolution algorithms
- [ ] **Phase 4**: Collaborative HashCanvas (multi-creator NFTs)
- [ ] **Phase 5**: Integration with Bitcoin Ordinals