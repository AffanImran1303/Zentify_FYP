import 'package:web3auth_flutter/enums.dart';
import 'package:web3auth_flutter/input.dart';
import 'package:web3auth_flutter/output.dart';
import 'package:web3auth_flutter/web3auth_flutter.dart';

class Web3AuthService {
  Future<void> init() async {
    await Web3AuthFlutter.init(
      Web3AuthOptions(
        clientId: 'BGrQU3httXJ6rMPR_3NeI8lLtsrpTeDr5X9NWLFepNFyzwchEvzjD4ry-OMtOnfZVSdx2cMuJRAHQeM641uD4g0',
        network: Network.sapphire_devnet,
        redirectUrl: Uri.parse('com.example.zentify://auth'),
      ),
    );
    
    // IMPORTANT: Call initialize() to catch any returning redirect
    try {
      await Web3AuthFlutter.initialize();
    } catch (e) {
      // No session found, which is fine for fresh starts
    }
  }

  Future<Web3AuthResponse> loginWithGoogle() async {
    try {
      return await Web3AuthFlutter.login(
        LoginParams(loginProvider: Provider.google),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await Web3AuthFlutter.logout();
  }
}