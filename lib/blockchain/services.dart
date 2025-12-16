// lib/blockchain/blockchain_service.dart

import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:web3dart/web3dart.dart';
import 'package:zentify/blockchain/config.dart'; // Adjust import path

class BlockchainService {
  late Web3Client _client;
  late DeployedContract _deployedContract;
  late EthPrivateKey _credentials;

  Future<void> init() async {
    _client = Web3Client(kSepoliaRpcUrl, Client());

    // 1. Load the ABI
    final String abiJson = await rootBundle.loadString(kAbiPath);
    
    // 2. Initialize Credentials
    _credentials = EthPrivateKey.fromHex(kSenderPrivateKey);

    // 3. Initialize Deployed Contract Object
    // final EthereumAddress contractAddr = EthereumAddress.fromHex(kContractAddress);
    
    // _deployedContract = DeployedContract(
    //   ContractAbi.fromJson(abiJson, kContractName)
    //   // contractAddr,
    // );
  }

  // Function to call the "addBatch" write function on the contract
  Future<String> addBatchRecord({
    required String productName,
    required String batchNumber,
    required String productWeight, // Received as string from form
    required String unit,
    required String slaughterHouse,
    required String certificationBody,
    required String dateOfSlaughter,
  }) async {
    // Convert form data to Solidity types
    final BigInt weightBigInt = BigInt.tryParse(productWeight) ?? BigInt.zero;
    
    if (weightBigInt == BigInt.zero) {
      throw Exception("Product Weight is invalid or zero.");
    }

    final contractFunction = _deployedContract.function('addBatch');

    final transactionHash = await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _deployedContract,
        function: contractFunction,
        parameters: [
          productName,
          batchNumber,
          weightBigInt, // uint256
          unit,
          slaughterHouse,
          certificationBody,
          dateOfSlaughter,
        ],
        // Set chain ID for safety and better network compatibility
      ),
      chainId: kSepoliaChainId,
    );

    return transactionHash; 
  }
}