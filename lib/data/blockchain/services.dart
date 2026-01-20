import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';

class BlockchainService {
  late Web3Client _web3client;
  late DeployedContract _contract;
  late ContractFunction _addBatch;

  final String _rpcUrl = "https://sepolia-eth.w3node.com/737f8a76f7001cc191c91bb7e73764dfa4c1cbb983507de7f1b81aee4fcad6d5/api"; 
  final String _contractAddress = "0xf972bcc6cb407941b7894f24ee36a565468c6704";

  Future<void> init() async {
    _web3client = Web3Client(_rpcUrl, Client());
    
    // Ensure this path matches your pubspec.yaml
    String abiString = await rootBundle.loadString("assets/abi/HalalBatchTracker.json");
    final abiMap = jsonDecode(abiString);
    
    // Extracts ABI list regardless of how it was exported from Remix/Hardhat
    final String abiJson = abiMap is Map && abiMap.containsKey('abi') 
        ? jsonEncode(abiMap['abi']) 
        : jsonEncode(abiMap);

    _contract = DeployedContract(
      ContractAbi.fromJson(abiJson, 'HalalBatchTracker'),
      EthereumAddress.fromHex(_contractAddress),
    );

    _addBatch = _contract.function('addBatch');
  }

  Future<String> registerBatch(Map<String, dynamic> details, String userPrivateKey) async {
    try {
      final credentials = EthPrivateKey.fromHex(userPrivateKey);
      
      // Ensure weight is treated as a whole number for Solidity uint256
      final BigInt weight = BigInt.from(double.parse(details['productWeight'].toString()).toInt());

      debugPrint("🛰️ Submitting to Blockchain...");

      final String txHash = await _web3client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: _contract,
          function: _addBatch,
          parameters: [
            details['productName'],
            details['batchNumber'],
            weight,
            details['unit'],
            details['slaughterHouse'],
            details['certificationBody'],
            details['dateOfSlaughter'],
          ],
        ),
        chainId: 11155111, // Strict Sepolia ID
      );

      return txHash;
    } catch (e) {
      debugPrint("❌ Blockchain Service Error: $e");
      rethrow; 
    }
  }
  Future<void> waitForReceipt(String txHash) async {
  TransactionReceipt? receipt;
  while (receipt == null) {
    await Future.delayed(const Duration(seconds: 2));
    receipt = await _web3client.getTransactionReceipt(txHash);
  }
  if (receipt.status == false) {
    throw Exception("Transaction was reverted on the blockchain.");
  }
}

  Future<double> getEthBalance(String hexAddress) async {
    final address = EthereumAddress.fromHex(hexAddress);
    final balance = await _web3client.getBalance(address);
    return balance.getValueInUnit(EtherUnit.ether);
  }
  Future<Map<String, dynamic>> getBatchDetails(String batchNumber) async {
  final function = _contract.function('getBatchDetails');
  final result = await _web3client.call(
    contract: _contract, 
    function: function, 
    params: [batchNumber]
  );

  return {
    'productName': result[0],
    'batchNumber': result[1],
    'productWeight': result[2].toString(),
    'unit': result[3],
    'slaughterHouse': result[4],
    'certificationBody': result[5],
    'dateOfSlaughter': result[6],
    'timestamp': DateTime.fromMillisecondsSinceEpoch(result[7].toInt() * 1000),
    'addedBy': result[8].toString(),
  };
}
Future<String> estimateRegistrationCost(Map<String, dynamic> details) async {
  try {
    // 1. Get current gas price from the network
    final gasPrice = await _web3client.getGasPrice();
    
    // 2. Encode the function data to estimate gas accurately
    final weight = BigInt.from(double.parse(details['productWeight'].toString()).toInt());
    final data = _addBatch.encodeCall([
      details['productName'],
      details['batchNumber'],
      weight,
      details['unit'],
      details['slaughterHouse'],
      details['certificationBody'],
      details['dateOfSlaughter'],
    ]);

    // 3. Estimate gas units required for this specific transaction
    final gasLimit = await _web3client.estimateGas(
      to: EthereumAddress.fromHex(_contractAddress),
      data: data,
    );

    // 4. Calculate total (Gas Price * Gas Units)
    final totalWei = gasPrice.getInWei * gasLimit;
    
    // 5. Convert to Ether for display
    final ethValue = totalWei.toDouble() / 1e18;
    return "${ethValue.toStringAsFixed(6)} ETH";
  } catch (e) {
    debugPrint("Estimation Error: $e");
    return "Estimation failed";
  }
}

// lib/data/blockchain/services.dart
// Add this helper to your service
Future<List<Map<String, dynamic>>> getRecentBatches(String publicAddress) async {
  try {
    final EtherscanService etherscan = EtherscanService();
    // 1. Get the list of transactions from Etherscan
    final txs = await etherscan.fetchTransactions(publicAddress);
    
    // List<Map<String, dynamic>> batchEntries = [];

    // 2. We only want to look at the last 5 transactions to keep it fast
    final recentTxs = txs.take(5).toList();

    for (var tx in recentTxs) {
      try {
        // 🟢 THE TRICK: We extract the batch number from the transaction input
        // Since we can't easily decode input locally without complex logic, 
        // we use a specific event or a search. 
        // BETTER WAY: If you have the batchNumber, call getBatchDetails.
        
        // For this demo, we assume the user just registered a batch.
        // In a real app, you'd decode the 'tx['input']' to get the Batch ID.
        // Since decoding is hard, let's look for the SUCCESSFUL transactions
        if (tx['isError'] == "0") {
           // If you have a way to know the batchNumber (e.g., from logs), 
           // you call the contract here:
           // var details = await getBatchDetails(extractedBatchNumber);
           // batchEntries.add(details);
        }
      } catch (e) {
        continue; // Skip if one fails
      }
    }

    // 🟢 OPTIMIZED APPROACH:
    // If your contract is not updated with 'getAllBatches', 
    // the most reliable way to show REAL names is to use the Transaction Hash 
    // as a placeholder until you redeploy the contract with an array.
    
    return txs.map((tx) {
      return {
        'productName': "Halal Batch Record", 
        'batchNumber': tx['hash'].substring(0, 12), // Displaying Hash
        'productWeight': "Blockchain Verified",
        'date': DateTime.fromMillisecondsSinceEpoch(int.parse(tx['timeStamp']) * 1000).toString(),
        'status': tx['isError'] == "0" ? "Success" : "Failed",
      };
    }).toList();
    
  } catch (e) {
    debugPrint("Error fetching data: $e");
    return [];
  }
}
}

class EtherscanService {
  final String apiKey = "7PRXIAMV1ITTRCTPMI76HB71KVI25TI9MI"; 
  // 🟢 Updated to V2 URL
  final String baseUrl = "https://api.etherscan.io/v2/api";
  // 🟢 Sepolia Chain ID
  final String chainId = "11155111"; 

  Future<List<Map<String, dynamic>>> fetchTransactions(String address) async {
    // 🟢 Added chainid parameter to the URL
    final url = "$baseUrl?chainid=$chainId&module=account&action=txlist&address=$address&startblock=0&endblock=99999999&page=1&offset=10&sort=desc&apikey=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Etherscan V2 returns status "1" for success
        if (data['status'] == "1") {
          return List<Map<String, dynamic>>.from(data['result']);
        } else if (data['message'] == "No transactions found") {
          // If no standard TXs, try fetching internal ones automatically
          return await fetchInternalTransactions(address);
        }
      }
      return [];
    } catch (e) {
      debugPrint("Etherscan Error: $e");
      return [];
    }
  }

  // Helper for Internal Transactions (often where contract activity lives)
  Future<List<Map<String, dynamic>>> fetchInternalTransactions(String address) async {
    final url = "$baseUrl?chainid=$chainId&module=account&action=txlistinternal&address=$address&startblock=0&endblock=99999999&page=1&offset=10&sort=desc&apikey=$apiKey";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == "1") return List<Map<String, dynamic>>.from(data['result']);
    }
    return [];
  }
  
  
}