# 🥩 Zentify: Web3 Halal Meat Traceability

Zentify is a decentralized traceability platform that ensures the integrity of Halal meat products. By pinning slaughterhouse data to the Ethereum Sepolia blockchain, Zentify provides an immutable "Source of Truth" for consumers, eliminating the risk of certificate forgery and centralized data manipulation.

## 🌟 Key Features
- Social-to-Wallet Onboarding: Integrated Web3Auth SDK allows vendors to log in via Google. A non-custodial Web3 wallet is automatically generated, removing the need for complex seed phrase management.

- On-Chain Traceability: Slaughterhouses record product details (Batch ID, slaughter date, health status) directly on the Ethereum blockchain via Smart Contracts.

- Geospatial Discovery: Users can search for "Verified" Halal meat stores within a 5km radius using real-time data from StadiaMaps API.

- Immutable Dashboard: Vendors can track their on-chain transaction history, current wallet balance, and recent activities directly within the app.

- Trust Verification: A dedicated "Verified" badge appears only when a store's status is cryptographically confirmed by the Smart Contract.

## 🛠 Tech Stack
- Frontend: Flutter (Dart)
- Smart Contracts: Solidity 
- Contract Testing: Foundry
- Auth & Wallet: Web3Auth SDK
- Blockchain: Ethereum (Sepolia Testnet)
- RPC Gateway: RockX
- Database: Firebase (Vendor Metadata & SlaughterHouse Links)
- Maps: StadiaMaps API
- Explorer: Etherscan API (Transaction History)

## 📂 Project Structure
To maintain a clear separation between the Web3 logic, Blockchain assets, and the Mobile UI, the repository is organized into a modular structure:
```
zentify/
├── blockchain/                # Foundry Framework Assets
│   ├── src/                   # Solidity Smart Contracts (HalalTraceability.sol)
│   ├── script/                # Deployment scripts for Sepolia Testnet
│   └── test/                  # Foundry unit tests for contract logic
├── lib/                       # Flutter Application Code (Dart)
│   ├── core/                  # App constants, theme, and API configs
│   ├── services/              # Logic for Web3Auth, RockX RPC, & Firebase
│   │   ├── auth_service.dart  # Social-to-Wallet management
│   │   ├── web3_service.dart  # Smart contract interaction logic
│   │   └── map_service.dart   # StadiaMaps API integration
│   ├── models/                # Data structures for Stores & Meat Products
│   ├── screens/               # UI screens (Home, Vendor Dashboard, Map)
│   └── widgets/               # Reusable UI components (Verification Badge)
├── assets/                    # Static images, icons, and contract ABIs
└── firebase/                  # Firestore security rules and index configs
```

## 🚀 Getting Started
### Prerequisites
- Flutter SDK (v3.x or higher)

- A Web3Auth Client ID (Get one here)

- StadiaMaps API Key

- Sepolia ETH (for testing transactions)

### Installation
1. Clone the repository:
``` Bash
git clone https://github.com/yourusername/zentify.git
cd zentify
```
2. Install dependencies:
```Bash
flutter pub get
```

3. Setup Environment Variables:
Create a .env file in the root directory and add your keys:
```
WEB3AUTH_CLIENT_ID=your_id_here
STADIA_MAPS_API_KEY=your_key_here
ROCKX_RPC_URL=your_rpc_url
```
4. Run the application:
```Bash
flutter run
```

### 📄 Smart Contract Architecture
The core logic resides in HalalTraceability.sol. It handles:

- registerSlaughterhouse(): Only verified addresses can record data.

- recordMeatProduct(): Pushes product hashes to the blockchain.

- verifyStore(): Returns the immutable status of a vendor.

## 🤝 Contributing
Contributions are what make the open-source community such an amazing place to learn, inspire, and create.

### Fork the Project

1. Create your Feature Branch (git checkout -b feature/AmazingFeature)

2. Commit your Changes (git commit -m 'Add some AmazingFeature')

3. Push to the Branch (git push origin feature/AmazingFeature)

4. Open a Pull Request


