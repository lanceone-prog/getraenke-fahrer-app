# 📲 APK auf Handy übertragen - Verschiedene Methoden

## 🔧 Methode 1: ADB (empfohlen für Entwicklung)

### Voraussetzung:
- Android Phone per USB-Kabel verbunden
- USB-Debugging aktiviert (Einstellungen → Entwickleroptionen → USB-Debugging)

### Befehl:
```bash
adb install -r C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk
```

**Shortcuts in PowerShell:**
```bash
# Erneut installieren (wenn bereits vorhanden)
adb install -r C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk

# Deinstallieren (falls nötig)
adb uninstall com.lanceoneprog.getraenke_zustellung

# Status prüfen
adb shell pm list packages | grep getraenke
```

---

## 📱 Methode 2: Manuell über Dateimanager

### Schritt 1: Datei auf Handy kopieren
```bash
# Option A: Über Explorer
# 1. Datei-Explorer öffnen
# 2. C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk
# 3. Rechtsklick → Kopieren
# 4. Handy-Speicher öffnen (via USB)
# 5. Datei einfügen

# Option B: Über PowerShell
Copy-Item -Path "C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk" `
         -Destination "X:\Downloads\" -Force
```

### Schritt 2: Auf Handy installieren
1. Datei-Manager auf Handy öffnen
2. `Downloads` Ordner öffnen
3. `app-release.apk` antippen
4. "Installieren" bestätigen
5. "Fertig" oder "App öffnen"

---

## ☁️ Methode 3: Über Cloud (Google Drive / Dropbox)

### Google Drive:
```
1. Drive öffnen: https://drive.google.com
2. app-release.apk hochladen
3. Link teilen oder direkt auf Handy öffnen
4. APK herunterladen
5. Installation bestätigen
```

### Dropbox:
```
1. Dropbox öffnen: https://www.dropbox.com
2. app-release.apk hochladen
3. Auf Handy: Dropbox-App öffnen
4. Datei antippen → "Öffnen in..."
5. Installation bestätigen
```

---

## 📧 Methode 4: Über Email/WhatsApp

```
1. APK-Datei anhängen
2. An dich selbst oder Testfahrer senden
3. Auf Handy runterladen
4. Installation bestätigen
```

**Größe beachten:** 71.8 MB (manche Email-Anbieter haben Limits)

---

## 🔍 Verifikation nach Installation

### App ist installiert, wenn:
```bash
adb shell pm list packages | grep getraenke_zustellung
```

**Ergebnis sollte sein:**
```
com.lanceoneprog.getraenke_zustellung
```

### App starten über ADB:
```bash
adb shell am start -n com.lanceoneprog.getraenke_zustellung/.MainActivity
```

---

## ⚙️ USB-Debugging aktivieren (Falls nicht aktiv)

**Android 12 und älter:**
1. Einstellungen öffnen
2. Über Telefon → Sieben Mal auf "Build-Nummer" tippen
3. Entwickleroptionen erscheinen
4. USB-Debugging aktivieren

**Android 13+:**
1. Einstellungen öffnen
2. System → Entwickleroptionen
3. USB-Debugging aktivieren

---

## 🚨 Häufige Probleme

| Problem | Lösung |
|---------|--------|
| "adb: command not found" | Flutter SDK richtig installiert? `flutter doctor` |
| "device not found" | USB-Debugging aktiviert? USB-Kabel getestet? |
| "app already installed" | Erst deinstallieren: `adb uninstall com.lanceoneprog.getraenke_zustellung` |
| "INSTALL_FAILED_INVALID_APK" | APK beschädigt? Neu bauen: `flutter build apk --release` |
| "installation blocked" | Unbekannte Quellen erlaubt? Einstellungen prüfen |

---

## 🔄 Schneller Update-Workflow

Wenn du die App oft neu installt:

```bash
# 1. Neue Version bauen
cd C:\getraenke_zustellung
flutter build apk --release

# 2. Alte Version deinstallieren + neue installieren
adb uninstall com.lanceoneprog.getraenke_zustellung
adb install build\app\outputs\flutter-apk\app-release.apk

# 3. App starten
adb shell am start -n com.lanceoneprog.getraenke_zustellung/.MainActivity
```

**Oder als Shortcut in PowerShell:**
```powershell
function update-apk {
    $apk = "C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk"
    adb uninstall com.lanceoneprog.getraenke_zustellung
    adb install -r $apk
    Write-Host "✅ App aktualisiert"
}
```

---

## 💾 APK als Release verteilen

Wenn du die App für andere freigeben möchtest:

### Upload zu GitHub Releases:
```bash
1. GitHub öffnen: https://github.com/lanceone-prog/getraenke-fahrer-app
2. "Releases" → "Create a new release"
3. Tag: v1.0.0
4. Title: Getränke-Fahrer-App v1.0.0
5. Description: Siehe FEATURES.md
6. app-release.apk hochladen
7. Publish Release
```

### Download für andere:
```
Link: https://github.com/lanceone-prog/getraenke-fahrer-app/releases/download/v1.0.0/app-release.apk
```

---

## 📋 Checkliste

- [ ] USB-Debugging aktiviert
- [ ] Android Phone per USB verbunden
- [ ] APK erfolgreich gebaut (71.8 MB)
- [ ] APK auf Handy übertragen
- [ ] Installation erfolgreich
- [ ] App startet und Login-Screen sichtbar
- [ ] Fahrernummer 4000 / PIN 1111 eingeben
- [ ] "Tour abrufen & starten" funktioniert

---

**Wenn alles klappt:** Viel Spaß beim Testen! 🎉
