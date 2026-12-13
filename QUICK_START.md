# 🚀 Quick Start - App auf Handy testen

## 1️⃣ APK installieren

Die fertige APK ist hier: 
```
C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk
```

**Option A: ADB (einfach)**
```bash
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

**Option B: Manuell**
- Datei auf Handy kopieren und antippen
- Oder Datei-Manager öffnen und Installation bestätigen

**Option C: VS Code**
- Handy per USB verbinden
- Rechtsklick auf APK in Explorer → "Open with Code"
- Dann: Terminal → `adb install -r <datei>`

---

## 2️⃣ App starten und testen

### Bildschirm 1: Fahrer-Auswahl
```
Fahrernummer: 4000
PIN:          1111
```
👉 Button: "Tour abrufen & starten"

### Bildschirm 2 (wenn Tour vorhanden)
- Lieferscheine werden angezeigt
- Rückgaben erfassen
- Leergut dokumentieren

### Bildschirm 3: Fahrer wechseln
👉 Button unten links: "Fahrer wechseln"
```
Fahrernummer: 4700
PIN:          1111
```

---

## 3️⃣ Admin-Bereich testen

### Admin-Button (oben rechts: 🔧)
Admin-PIN: `1234`

**Optionen:**
- ✅ Fahrer hinzufügen (Nummern wie 9999)
- ✅ Cloud-Verwaltung (Google Drive, Dropbox, etc.)
- ✅ Datenaustausch (Upload/Download zu Softdrink2000)

---

## 📊 Test-Matrix

| Fahrer | PIN | Status | Test-Focus |
|--------|-----|--------|-----------|
| 4000 | 1111 | ✅ | Hauptfahrer |
| 4700 | 1111 | ✅ | Fahrer-Wechsel |
| 6000 | 1111 | ✅ | Drittes Profil |
| 999 | 1111 | 🧪 | Demo-Tour (optional) |

---

## 🔧 Häufige Probleme

| Problem | Lösung |
|---------|--------|
| App lässt sich nicht installieren | `adb uninstall com.lanceoneprog.getraenke_zustellung` dann erneut versuchen |
| "Failed to connect to server" | Das ist OK - Warenwirtschaft ist offline. App funktioniert auch offline! |
| "other_driver:999" Fehler | Alten Fahrer-Dialog auswählen |
| Fahrer lässt sich nicht hinzufügen | Admin-PIN korrekt? (1234) |

---

## 📱 Version-Info

```
App-Name: Getränke-Fahrer-App
Version: 1.0.0
Größe: ~72MB (Release-Build)
Anforderung: Android 7.0+
```

---

## 🔗 Weitere Infos

Ausführliche Test-Anleitung: [TEST_ANLEITUNG.md](TEST_ANLEITUNG.md)

GitHub Repository:
```
https://github.com/lanceone-prog/getraenke-fahrer-app
```

Letzter Commit:
```
feat: Datenaustausch-Manager und Test-Anleitung (6c026e8)
```
