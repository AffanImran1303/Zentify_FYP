import 'package:flutter/material.dart';
import 'package:zentify/features/admin/dashboard/vendor_home_screen.dart';
import 'package:zentify/features/auth/role_selection_screen.dart';
import 'package:zentify/features/auth/vendor_login_screen.dart';
import 'package:zentify/features/user/home/user_home_screen.dart';
import 'package:zentify/features/user/maps/map_screen.dart';
import 'package:zentify/features/user/qr/qr_result_screen.dart';
import 'package:zentify/features/user/qr/qr_scanner_screen.dart';
import 'package:zentify/features/user/stores/store_detail_screen.dart';
import 'package:zentify/features/user/stores/featured_screen.dart';
import 'package:zentify/features/user/stores/popular_screen.dart';
import 'package:zentify/data/models/verified_stores.dart'; // Add this import
import '../../features/splash/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String roleSelection = '/role-selection';
  static const String vendorLogin = '/admin-login';
  static const String userHome = '/user-home';
  static const String vendorHome="/admin-home";
  static const String popularStores = '/popular-stores';
  static const String featuredStores = '/featured-stores';
  static const String qrScanner = "/qr-scanner";
  static const String mapScreen = "/maps";
  static const String storeDetails =
      "/store-details"; // Define the new constant
  static const String qrResult = '/qr-result';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case roleSelection:
        return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());
      case vendorLogin:
        return MaterialPageRoute(builder: (_) => const VendorLoginScreen());
      case userHome:
        return MaterialPageRoute(builder: (_) => const UserHomeScreen());
      case vendorHome:
      return MaterialPageRoute(builder: (_) => const AdminHomeScreen());
      case popularStores:
        return MaterialPageRoute(builder: (_) => const PopularStoresScreen());
      case featuredStores:
        return MaterialPageRoute(builder: (_) => const FeaturedStoresScreen());
      case qrScanner:
        return MaterialPageRoute(builder: (_) => const QrScannerScreen());
      case mapScreen:
        return MaterialPageRoute(builder: (_) => const HalalMeatMapScreen());
      case qrResult:
        final args = settings.arguments;
        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => QrResultScreen(batchNumber: args),
          );
        }
        // If arguments fail, show an error instead of letting the app reset
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("Navigation Error: No Data")),
          ),
        );

      // Dynamic Route with Arguments
      case storeDetails:
        final store = settings.arguments as VerifiedStore;
        return MaterialPageRoute(
          builder: (_) => StoreDetailsScreen(store: store),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
