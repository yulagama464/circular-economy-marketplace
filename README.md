A blockchain-based platform for trading secondhand goods and recyclable materials with full transparency and traceability.

## Overview

The Circular Economy Marketplace contract enables users to list, trade, and track secondhand items and recyclable materials on the blockchain. This system promotes sustainable consumption by creating a transparent marketplace where every transaction is recorded immutably.

## Core Features

### Item Listing & Management
- List secondhand goods and recyclable materials with detailed metadata
- Categorize items (electronics, furniture, textiles, metals, plastics, organic, etc.)
- Set prices and condition ratings
- Track item lifecycle from listing to final destination

### Trading System
- Purchase items directly from sellers
- Escrow functionality for secure transactions
- Automatic reputation scoring for buyers and sellers
- Transaction history tracking

### Reputation & Trust
- Seller reputation based on successful transactions
- Buyer credibility scores
- Community feedback mechanism
- Verified recycler status for material processors

### Material Tracking
- Weight-based tracking for recyclable materials
- Carbon footprint estimation
- Material certification verification
- Environmental impact metrics

## Data Structures

### Item Listings
- Unique item identifier
- Owner/seller principal
- Item category and subcategory
- Condition rating (1-10)
- Price in STX
- Weight (for materials)
- Description hash
- Listing timestamp
- Status (active, sold, removed)

### User Profiles
- Total items listed
- Total items purchased
- Reputation score
- Carbon credits earned
- Verified status

### Transactions
- Transaction ID
- Buyer and seller principals
- Item ID
- Final price
- Timestamp
- Rating/feedback

## Usage

### For Sellers
1. List items with accurate descriptions and pricing
2. Manage active listings (update, remove)
3. Complete sales and transfer ownership
4. Build reputation through successful transactions

### For Buyers
1. Browse available items by category
2. Purchase items with STX
3. Confirm receipt and provide feedback
4. Track environmental impact contributions

### For Recyclers
1. List bulk recyclable materials
2. Verify material certifications
3. Track material processing
4. Earn verified recycler status

## Environmental Impact

The platform calculates and tracks:
- Total weight of materials diverted from landfills
- Estimated carbon emissions prevented
- Number of items given second life
- Community sustainability metrics

## Smart Contract Functions

### Public Functions
- `list-item`: Create new item listing
- `update-listing`: Modify existing listing details
- `purchase-item`: Buy listed item
- `complete-transaction`: Finalize sale and transfer
- `cancel-listing`: Remove item from marketplace
- `rate-transaction`: Provide feedback after purchase
- `verify-recycler`: Apply for verified status

### Read-Only Functions
- `get-item-details`: Retrieve item information
- `get-user-profile`: View user statistics
- `get-active-listings`: Browse available items
- `get-transaction-history`: View past transactions
- `calculate-reputation`: Check user reputation score
- `get-environmental-impact`: View sustainability metrics

## Setup & Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet integrate
```

## Configuration

See `Clarinet.toml` for contract deployment settings and network configurations.

## License

MIT
