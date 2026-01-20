import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web3auth_flutter/output.dart';
import 'package:web3dart/web3dart.dart';
import '../data/auth/web3auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final Web3AuthService _authService = Web3AuthService();
  Web3AuthResponse? _user;
  bool _isLoading = false;

  Web3AuthResponse? get user => _user;
  bool get isLoading => _isLoading;
  String selectedSlaughterHouse = "Not Selected"; 
  String selectedCertificationBody="Not Selected";

  // Use this logic to get the address to show in your UI
String getPublicAddress(String? privateKeyHex) {
  if (privateKeyHex == null || privateKeyHex.isEmpty) return "N/A";
  try {
    final credentials = EthPrivateKey.fromHex(privateKeyHex);
    final address = credentials.address.hex;
    return address;
  } catch (e) {
    debugPrint("❌ Error deriving address: $e");
    return "Invalid Key";
  }
}
Future<void> setSlaughterHouse(String name, String certifier) async {
    selectedSlaughterHouse = name;
    selectedCertificationBody = certifier;
    
    debugPrint("✅ PROVIDER UPDATED: $name certified by $certifier");

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('slaughter_house', name);
    await prefs.setString('certification_body', certifier);
    
    notifyListeners();
  }
  // Login logic
// lib/providers/auth_provider.dart

Future<void> login() async {
  _isLoading = true;
  notifyListeners();
  try {
    debugPrint("--- Web3Auth Login Started ---");
    _user = await _authService.loginWithGoogle();
    
    if (_user != null) {
      // 🟢 DERIVE THE PUBLIC ADDRESS HERE
      final publicAddress = getPublicAddress(_user?.privKey);

      debugPrint("✅ LOGIN SUCCESSFUL");
      debugPrint("📧 Email: ${_user?.userInfo?.email}");
      debugPrint("👤 Name: ${_user?.userInfo?.name}");
      
      // 🟢 ADJUSTED LOGS: Now prints the safe Public Address too
      debugPrint("📦 Public Wallet Address: $publicAddress"); 
      debugPrint("🔑 Secret Private Key: ${_user?.privKey}"); // Keep this for debugging but hide in production!
      
      // PERSISTENCE
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vendor_email', _user?.userInfo?.email ?? "");
      await prefs.setString('vendor_wallet', _user?.privKey ?? ""); // Storing PrivKey to sign transactions later
      await prefs.setString('vendor_public_address', publicAddress); // Also store the public one for easy UI access
    }
    
    debugPrint("-------------------------------");
  } catch (e) {
    debugPrint("❌ LOGIN FAILED: $e");
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
  Future<void> logout() async {
  _isLoading = true;
  notifyListeners();
  
  try {
    await _authService.logout();
    _user = null;
    
    // Clear local persistence
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('vendor_email');
    await prefs.remove('vendor_wallet');
    await prefs.remove('slaughter_house'); // Clear the locked slaughterhouse too
    
  } catch (e) {
    debugPrint("Logout Error: $e");
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
// Inside your AuthProvider class

double _walletBalance = 0.0;
double get walletBalance => _walletBalance;

Future<void> refreshBalance(String? privateKeyHex) async {
  if (privateKeyHex == null || privateKeyHex.isEmpty) {
    debugPrint("⚠️ Cannot refresh: Private key is empty");
    return;
  }

  try {
    // 1. Initialize the client using your specific RPC
    final String rpcUrl = "https://sepolia-eth.w3node.com/737f8a76f7001cc191c91bb7e73764dfa4c1cbb983507de7f1b81aee4fcad6d5/api";
    final client = Web3Client(rpcUrl, Client());

    // 2. Derive address
    final credentials = EthPrivateKey.fromHex(privateKeyHex);
    final address = credentials.address;
    
    debugPrint("📡 Fetching balance for: ${address.hex}");

    // 3. Fetch balance with error handling
    final balance = await client.getBalance(address);
    
    // 4. Detailed Logging
    final BigInt wei = balance.getInWei;
    debugPrint("🔢 Raw Wei Balance: $wei");

    // 5. Precise conversion using BigInt division or double
    // Using 1e18 to get the ETH value
    double etherValue = wei.toDouble() / 1000000000000000000;
    
    _walletBalance = etherValue;
    
    debugPrint("💰 Balance successfully updated: $_walletBalance ETH");
    
    // 6. Notify UI
    notifyListeners();

    // Small delay before disposing to ensure stream is closed properly
    await Future.delayed(const Duration(milliseconds: 500));
    await client.dispose();
    
  } catch (e) {
    debugPrint("❌ Web3 Error: $e");
    // If the error is a connection issue, it will show here
  }
}
}
