# 🚚 Getränke-Fahrer-App v1.0.0

**Eine Flutter-basierte Touren-Management-App für Getränkezustellfahrer mit Multi-Profile Support, Cloud-Integration und Softdrink2000 Datenaustausch.**

---

## 🎯 Überblick

Diese App ermöglicht es Fahrern, Touren und Lieferscheine direkt vom Handy zu verwalten. Sie können:

- ✅ **Mit verschiedenen Fahrer-Profilen arbeiten** (4000, 4700, 6000)
- ✅ **Tours von Softdrink2000 abrufen** oder offline arbeiten
- ✅ **Rückgaben und Leergut erfassen** 
- ✅ **Daten in die Cloud speichern** (Google Drive, Dropbox, AWS, etc.)
- ✅ **Daten mit Softdrink2000 austauschen** (Upload/Download)
- ✅ **Offline arbeiten** - Daten werden lokal gespeichert

---

## 🚀 Quick Start

### Installation
```bash
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

Siehe auch: [APK_INSTALLATION.md](APK_INSTALLATION.md)

### App starten
```
Fahrernummer: 4000
PIN:          1111
```

Siehe auch: [QUICK_START.md](QUICK_START.md)

---

## 📱 Hauptfunktionen

### 1. 🧑‍💼 Multi-Profile Fahrer-Management
- Bis zu 10 Fahrer-Profile pro Gerät
- Schneller Wechsel zwischen Fahrern
- Separate Touren und Daten pro Fahrer
- Admin-Bereich zur Verwaltung (PIN: 1234)

### 2. 📦 Tour-Management
- Touren von Softdrink2000 abrufen
- Einzelne Positionen bearbeiten
- Rückgaben und Leergut erfassen
- Offline-Betrieb unterstützt
- Automatische Datenspeicherung

### 3. ☁️ Cloud-Integration
- Google Drive
- Google Cloud Storage
- Dropbox
- OneDrive
- AWS S3

### 4. 💾 Datenaustausch mit Softdrink2000
- **Upload-Ordner:** Exporte hochladen
- **Download-Ordner:** Dateien importieren
- **Archiv-Ordner:** Verarbeitete Dateien
- Datei-Teilen (WhatsApp, Email)

---

## 🗄️ Datenbank

**Schema v3** mit automatischer Migration von v2:
- `fahrers` - Fahrer-Profile
- `tours` - Touren und Lieferscheine
- `tour_positionen` - Einzelne Artikel
- `leergut_verbuchungen` - Rückgaben
- `belegerstellungen` - Tagesabschlüsse

Alle Daten werden lokal auf dem Gerät in SQLite gespeichert.

---

## 🧪 Testen

### Test-Fahrer
| Nummer | PIN | Funktion |
|--------|-----|----------|
| 4000 | 1111 | Testfahrer 1 |
| 4700 | 1111 | Testfahrer 2 |
| 6000 | 1111 | Testfahrer 3 |
| 1234 | - | Admin-PIN |

### Test-Szenarien
Siehe: [TEST_ANLEITUNG.md](TEST_ANLEITUNG.md)

### Test-Checklist
Siehe: [TESTING_SUMMARY.md](TESTING_SUMMARY.md)

---

## 📚 Dokumentation

| Datei | Beschreibung |
|-------|-------------|
| [QUICK_START.md](QUICK_START.md) | 3 Minuten Schnelleinstieg |
| [APK_INSTALLATION.md](APK_INSTALLATION.md) | Verschiedene Installationsmethoden |
| [TEST_ANLEITUNG.md](TEST_ANLEITUNG.md) | Detaillierte Test-Szenarien |
| [TESTING_SUMMARY.md](TESTING_SUMMARY.md) | Test-Zusammenfassung |
| [FEATURES.md](FEATURES.md) | Alle Features und Roadmap |
| [FIX_V3.md](FIX_V3.md) | Datenbank-Migration v2→v3 |
| [BERECHTIGUNGEN.md](BERECHTIGUNGEN.md) | App-Berechtigungen |

---

## 🛠️ Technologie-Stack

**Frontend:**
- Flutter 3.x
- Dart
- Provider (State Management)

**Backend/Datenbank:**
- SQLite (lokal)
- Cloud Storage Services (optional)
- Softdrink2000 API (optional)

**Android:**
- Target: Android 7.0+
- API Level: 24+
- Größe: ~72MB (Release-Build)

---

## 📂 Projektustruktur

```
lib/
├── screens/              # UI-Screens
│   ├── login_screen.dart
│   ├── tour_screen.dart
│   ├── cloud_admin_screen.dart
│   ├── data_exchange_screen.dart
│   └── ...
├── services/             # Business Logic
│   ├── sync_service.dart
│   ├── database_service.dart
│   ├── cloud_storage_service.dart
│   ├── data_exchange_service.dart
│   └── ...
├── providers/            # State Management
│   ├── tour_provider.dart
│   └── ...
├── models/               # Datenmodelle
│   ├── tour_models.dart
│   └── ...
└── main.dart            # App Entry Point
```

---

## 🔧 Entwicklung & Build

### Voraussetzungen
```
Flutter: 3.x
Dart: 3.x
Android SDK: 24+
```

### App bauen
```bash
flutter clean
flutter build apk --release
```

APK wird erstellt in:
```
build/app/outputs/flutter-apk/app-release.apk
```

### Tests ausführen
```bash
flutter test
```

---

## 🔐 Sicherheit

- ✅ 4-stellige PIN für Admin-Zugriff
- ✅ 4-stellige PIN für Fahrer-Authentifizierung
- ✅ Isolierte Fahrer-Profile (Daten-Segregation)
- ✅ Lokale Datenspeicherung auf dem Gerät
- ✅ Automatisches Logout nach Timeout (geplant)
- ✅ Datenverschlüsselung in Cloud (geplant)

---

## 📊 Status & Roadmap

### Version 1.0.0 (aktuell)
- ✅ Multi-Profile Fahrer-Management
- ✅ Tour-Verwaltung
- ✅ Cloud-Integration (Platzhalter)
- ✅ Datenaustausch mit Softdrink2000
- ✅ Offline-Betrieb

### Nächste Version (geplant)
- 🔲 OAuth2 für Cloud-Provider
- 🔲 Automatisches Cloud-Syncing
- 🔲 Datenbank-Backup-Automatisierung
- 🔲 Push-Notifications
- 🔲 GPS-Tracking
- 🔲 Multi-Sprachen Support

---

## 🐛 Known Issues

Siehe: [TESTING_SUMMARY.md#🐛-Bekannte-Einschränkungen](TESTING_SUMMARY.md#-bekannte-einschränkungen)

---

## 🤝 Beitragen

1. Feature-Request oder Bug melden → GitHub Issues
2. Code-Änderungen → Pull Request
3. Dokumentation verbessern → Gerne!

---

## 📞 Support

**Fragen?** Schau zuerst in der Dokumentation:
1. [QUICK_START.md](QUICK_START.md) - Schneller Einstieg
2. [TEST_ANLEITUNG.md](TEST_ANLEITUNG.md) - Test-Szenarien
3. [FEATURES.md](FEATURES.md) - Feature-Übersicht

**Bug gefunden?** GitHub Issue erstellen:
```
https://github.com/lanceone-prog/getraenke-fahrer-app/issues
```

---

## 📄 Lizenz & Credits

Entwickelt für: Getränkezustellung

Repo: https://github.com/lanceone-prog/getraenke-fahrer-app

---

**Viel Spaß mit der App!** 🚚🎉
der Bereitstellung geprüft und neu kompiliert werden. Bereits erzeugte Tourdateien
ändern sich nicht automatisch. Während des Exports müssen andere Schreiber ruhen
oder ein konsistenter Snapshot verwendet werden.
Für eine neue V2-Datei kann nach Prüfung und Bereitstellung der PRG ein eigener,
noch nicht verwendeter Transferordner angegeben werden, z. B.:
`DO fahrer_ausgabe_import.prg WITH "EXPORT", 4000, {^2026-10-09}, "C:\softdrink2000\app_transfer\v2_neu"`.
Der Export benötigt unter anderem den geöffneten Alias `pfand`. Eine bereits
vorhandene Datei für denselben Fahrer und Tag im Zielordner kann überschrieben
werden. Die alte Tourdatei ist kein V2-Export und wird nicht automatisch
aktualisiert.

Der lokale Standard-Pfandkatalog stammt aus der Leergut-App; seine Nummern
entsprechen nicht notwendigerweise den Softdrink2000-Pfandnummern. Vor einer
Rückmeldung müssen die Stammdaten und die steuerliche Bedeutung der Preise
zuverlässig abgeglichen werden.

Nach Prüfung und Bereitstellung der aktuellen PRG-Fassung kann der
Softdrink2000-Pfandstamm aus dem geöffneten FoxPro-System getrennt exportiert
werden: `DO fahrer_ausgabe_import.prg WITH "PFAND_EXPORT"`. Ein altes FXP kann
statt der geänderten PRG ausgeführt werden; die tatsächlich verwendete
kompilierte Fassung muss daher vorher aktualisiert werden. Der Alias `pfand`
muss geöffnet sein. Die Datei
`app_transfer\pfand_softdrink2000.json` wird im Adminbereich über die
Import-Schaltfläche ausgewählt. Erst nach Bestätigung ersetzt sie den gesamten
lokalen Katalog einschließlich manueller Änderungen. Bereits erfasste Rückgaben
behalten ihre gespeicherten Werte. Der Export liest `PFAND.ARTNR`, `BEZEICH`
und `PREIS`; er ändert keine FoxPro-Tabellen.

Bei mehr als zehn offenen Stopps versucht die App nach einer Warnung die
Übergabe aller Adressen über den älteren Google-Maps-Link. Google Maps kann
Stopps begrenzen oder auslassen; die Route muss dort kontrolliert werden. Links
über 2048 Zeichen werden nicht geöffnet. Der WhatsApp-Button öffnet die
installierte App ohne vorgewählten Chat; die Zentrale muss dort ausgewählt werden.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
