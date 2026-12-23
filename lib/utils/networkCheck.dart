import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:travex/widgets/app/app_toast.dart';

class NetworkUtils {
  /// Vérifie la connectivité Internet.
  static Future<bool> checkInternetConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      return await InternetConnectionChecker.instance.hasConnection;
    }
    return false;
  }

  /// Vérifie la connectivité Internet et affiche un SnackBar si non connecté.
  static Future<bool> checkAndShowSnackBarIfNoConnection(BuildContext context) async {
    bool isConnected = await checkInternetConnectivity();
    if (!isConnected) {
      // Affiche un SnackBar si aucune connexion Internet
      AppToast.show(
        context,
        message: 'Connexion instable ou indisponible. Réessayez dans quelques instants.',
        kind: AppToastKind.warning,
      );
    }
    return isConnected;
  }
}

