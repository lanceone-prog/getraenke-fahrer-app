# Meine App - Import / Export
## Starten in VS Code
1. Ordner in VS Code oeffnen
2. Terminal: flutter pub get
3. Firebase einrichten: flutterfire configure
4. OneDrive: assets/msal_config.json Client-ID eintragen
5. flutter run

## Funktionen
- Cloud: Firebase, OneDrive, Google Drive, Nextcloud - alle mit Master-Passwort AES-256-GCM verschluesselt
- Nur App-Ordner bei Google Drive (drive.appdata) und OneDrive (Files.ReadWrite.AppFolder)
- Nextcloud mit App-Passwort
- Windows-PC Transfer ueber WLAN mit PIN + QR-Code, ohne Cloud, ohne Installation auf dem PC

## Windows-PC Transfer
1. App: Tab Windows-PC -> Transfer starten
2. PIN + URL + QR-Code werden angezeigt, z.B. http://192.168.1.45:8080
3. Am Windows-PC im Browser URL oeffnen, Benutzer app + PIN eingeben
4. Dateien hochladen / runterladen
