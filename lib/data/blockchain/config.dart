// lib/blockchain/blockchain_config.dart

// 1. YOUR DEPLOYED CONTRACT ADDRESS
const String kContractAddress = 'YOUR_DEPLOYED_CONTRACT_ADDRESS_HERE'; // e.g., '0x123...'

// 2. Sepolia RPC Endpoint
// Use your provided HTTPS node URL
const String kSepoliaRpcUrl = 'https://sepolia-eth.w3node.com/737f8a76f7001cc191c91bb7e73764dfa4c1cbb983507de7f1b81aee4fcad6d5/api';

// 3. Private Key of the Account Submitting Transactions
// In a real application, this must be securely handled via a user's wallet (e.g., WalletConnect). 
// For this simple demo, we use the deployer's key (MUST BE SECURELY HANDLED).
const String kSenderPrivateKey = '0xe84eaaed2f1a8870073c07b1d1c6dbb77bccb685b288cfec5409e4610819d31d'; 

// 4. Contract Name (must match the contract name in the .sol file)
const String kContractName = 'HalalBatchTracker';

// 5. ABI Path
const String kAbiPath = 'assets/abi/HalalBatchTracker.json';

// 6. Chain ID for Sepolia
const int kSepoliaChainId = 11155111;