# Berechtigungen - Checkliste fuer echtes Handy

## Android (ist schon in AndroidManifest.xml drin)
- INTERNET, ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE -> fuer PC-Server
- NEARBY_WIFI_DEVICES + ACCESS_FINE_LOCATION -> Android 12+ braucht Location, um WLAN-Geraete zu sehen
- READ_MEDIA_IMAGES / VIDEO / AUDIO + READ/WRITE_EXTERNAL_STORAGE -> Dateien
- usesCleartextTraffic=true + network_security_config.xml -> erlaubt http://192.168.x.x:8080 im lokalen WLAN
  Ohne das blockt Android den PC-Transfer komplett!

## iOS (ist schon in Info.plist drin)
- NSLocalNetworkUsageDescription -> sonst darf iOS KEINEN lokalen Server starten / PC finden
- NSBonjourServices _http._tcp -> fuer lokales Netzwerk
- NSAppTransportSecurity NSAllowsLocalNetworking=true -> erlaubt http im lokalen WLAN
- NSPhotoLibraryUsageDescription, NSCameraUsageDescription, NSDocumentsFolderUsageDescription -> Import/Export
- Runner.entitlements: multicast + app-groups

## Wichtig beim Testen auf echtem Handy
1. Handy + Windows-PC im GLEICHEN WLAN (nicht Gast-WLAN, nicht VPN!)
2. Handy: PC-Transfer starten -> PIN merken
3. Windows: Firewall fragt evtl. "Zugriff erlauben?" -> Ja, fuer privates Netzwerk
4. Wenn PC die URL nicht oeffnet: In Windows Eingabeaufforderung `ipconfig` pruefen, ob PC wirklich 192.168.1.x hat
5. Android: Beim ersten Start Berechtigungen erlauben (kommt automatisch via PermissionService)
6. iOS: Beim ersten PC-Transfer fragt iOS "Lokales Netzwerk erlauben?" -> unbedingt Erlauben, sonst geht es nicht

## OneDrive / Google Redirects
- Android: in AndroidManifest.xml msauth Scheme anpassen: android:host="deine.app" android:path="/DEIN-HASH"
  DEIN-HASH steht in Azure Portal bei deiner Android-App.
- iOS: in Info.plist CFBundleURLSchemes: msauth.deine.app.DEIN-HASH + com.googleusercontent.apps.DEINE-GOOGLE-CLIENT-ID
