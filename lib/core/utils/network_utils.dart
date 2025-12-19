import 'dart:io';
import 'dart:developer' as developer;

class NetworkUtils {
  /// Check if the device has network connectivity
  static Future<bool> hasNetworkConnection() async {
    try {
      developer.log('🌐 Checking network connectivity...', name: 'NetworkUtils');
      
      // Try to ping Google's DNS server
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 10));
      
      final hasConnection = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      developer.log('🌐 Network connection: ${hasConnection ? "Available" : "Not available"}', name: 'NetworkUtils');
      
      return hasConnection;
    } on SocketException catch (e) {
      developer.log('❌ SocketException during connectivity check: $e', name: 'NetworkUtils');
      return false;
    } catch (e) {
      developer.log('❌ Exception during connectivity check: $e', name: 'NetworkUtils');
      return false;
    }
  }

  /// Check Firebase connectivity specifically
  static Future<bool> canReachFirebase() async {
    try {
      developer.log('🔥 Checking Firebase connectivity...', name: 'NetworkUtils');
      
      // Try to reach Firebase Auth and Firestore endpoints
      final futures = await Future.wait([
        InternetAddress.lookup('firebase.googleapis.com'),
        InternetAddress.lookup('firestore.googleapis.com'),
      ]).timeout(const Duration(seconds: 10));
      
      final canReach = futures.every((result) => 
          result.isNotEmpty && result[0].rawAddress.isNotEmpty);
      
      developer.log('🔥 Firebase connectivity: ${canReach ? "Available" : "Not available"}', name: 'NetworkUtils');
      
      return canReach;
    } catch (e) {
      developer.log('❌ Exception during Firebase connectivity check: $e', name: 'NetworkUtils');
      return false;
    }
  }

  /// Get a user-friendly network error message
  static String getNetworkErrorMessage() {
    return 'Unable to connect to the server. Please check:\n'
           '• Your internet connection\n'
           '• VPN or firewall settings\n'
           '• Try again in a few moments';
  }
}