FIX V3 - Was war kaputt und was ist jetzt anders
1. msal_flutter ENTFERNT - baut mit Gradle 9 / AGP 9.3.1 nicht (jcenter() gibt es nicht mehr).
   OneDrive laeuft jetzt ohne natives Plugin: OAuth2 via flutter_web_auth_2 + Microsoft Graph.
2. Fehlende Pakete dazu: qr_flutter, shelf_router, firebase_auth, flutter_web_auth_2
3. Login-Kollision behoben: Cloud-Login heisst jetzt CloudLoginScreen in cloud_login_screen.dart.
   WICHTIG: Dein Original-Login wiederherstellen:
     git checkout HEAD -- lib/screens/login_screen.dart
   (Die V3-ZIP ueberschreibt lib/screens/login_screen.dart NICHT mehr.)
4. pubspec EXAKT gepinnt (ohne ^). NICHT 'flutter pub upgrade --major-versions' laufen lassen!
   Nur: flutter clean + flutter pub get
5. assets/msal_config.json wird nicht mehr gebraucht.
