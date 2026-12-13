import 'package:permission_handler/permission_handler.dart';

/// Fordert alle Berechtigungen an, die PC-Transfer + Import/Export brauchen.
/// Aufruf z.B. beim Start des PC-Transfers oder beim ersten Import.
class PermissionService {
  static Future<bool> requestAllForPcTransfer() async {
    final statuses = await [
      Permission.storage,
      Permission.photos,
      Permission.videos,
      Permission.audio,
      Permission.notification,
      Permission.locationWhenInUse, // Android braucht Location fuer WLAN-Scan
      Permission.nearbyWifiDevices,
    ].request();

    // Auf Android 13+ ist storage nicht mehr noetig, photos reicht.
    // Wir pruefen nur, ob nicht alles dauerhaft abgelehnt wurde.
    final permanentlyDenied = statuses.values.any((s) => s.isPermanentlyDenied);
    if (permanentlyDenied) {
      // Nutzer muss in Einstellungen
      await openAppSettings();
      return false;
    }
    return true;
  }

  static Future<bool> requestForImport() async {
    final s = await [Permission.photos, Permission.storage].request();
    return !s.values.any((v) => v.isPermanentlyDenied);
  }
}
