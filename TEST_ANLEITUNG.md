# Test-Anleitung für Getränke-Zustellungs-App

## 📱 App Installation

### Schritt 1: APK bauen
```bash
cd C:\getraenke_zustellung
flutter clean
flutter build apk --release
```

Die APK wird hier erstellt:
```
C:\getraenke_zustellung\build\app\outputs\flutter-apk\app-release.apk
```

### Schritt 2: Auf Gerät installieren
```bash
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

Oder manuell:
- Datei auf Handy kopieren und antippen, oder
- Über VS Code Flutter Extension: Rechtsklick auf APK → `Install`

---

## 🧑‍💼 Fahrer Accounts

Folgende Fahrer sind bereits angelegt:

| Fahrernummer | PIN | Status |
|------------|-----|--------|
| **4000** | 1111 | ✅ Aktiv |
| **4700** | 1111 | ✅ Aktiv |
| **6000** | 1111 | ✅ Aktiv |
| **999** | 1111 | 🧪 Demo (für Testing) |

---

## 🚀 Test-Szenarien

### Test 1: Fahrer-Login
1. App starten
2. **Fahrernummer eingeben:** `4000`
3. **PIN eingeben:** `1111`
4. **Button:** "Tour abrufen & starten"
5. **Erwartet:**
   - App lädt Touren vom Server
   - Oder: "Keine Touren verfügbar" (wenn kein Server antwortet)
   - Oder: Automatisches Profil-Switching (wenn alte Tour existiert)

---

### Test 2: Multiple Fahrer-Profile
1. App starten
2. **Fahrernummer eingeben:** `4000`
3. **PIN eingeben:** `1111`
4. **Button:** "Tour abrufen & starten"
5. **Button unten links:** "Fahrer wechseln"
6. **Fahrernummer eingeben:** `4700`
7. **PIN eingeben:** `1111`
8. **Erwartet:** 
   - App wechselt zum anderen Fahrer
   - Unterschiedliche Touren werden geladen

---

### Test 3: Fahrer hinzufügen (Admin)
1. App starten
2. **Button (oben rechts):** 🔧 "Admin"
3. **Admin-PIN eingeben:** `1234`
4. **Button:** "Fahrer hinzufügen"
5. **Fahrernummer eingeben:** `9999`
6. **PIN eingeben:** `2222`
7. **Button:** "Fahrer speichern"
8. **Erwartet:** ✅ Neuer Fahrer wird in der Liste angezeigt

---

### Test 4: Cloud-Integration
1. App starten
2. **Button (oben rechts):** 🔧 "Admin"
3. **Admin-PIN eingeben:** `1234`
4. **Button:** "Cloud-Verwaltung" (neuer Button im Admin-Bereich)
5. **Verfügbare Optionen:**
   - Google Drive verbinden
   - Google Cloud Storage verbinden
   - Dropbox verbinden
   - OneDrive verbinden
   - AWS S3 verbinden
6. **Status:** 
   - 🟢 Grün = Verbunden
   - 🔴 Rot = Nicht verbunden
   - 🟡 Gelb = Fehler

---

### Test 5: Datenaustausch Softdrink2000
1. App starten
2. **Button (oben rechts):** 🔧 "Admin"
3. **Admin-PIN eingeben:** `1234`
4. **Button:** "Cloud-Verwaltung"
5. **Scrollen zu:** "Datenaustausch mit Softdrink2000"
6. **Button:** "Datenaustausch-Manager"
7. **Tabs:**
   - **📤 Upload:** Dateien, die zur Verarbeitung bereit sind
   - **📥 Download:** Dateien von Softdrink2000
   - **📦 Archiv:** Verarbeitete/archivierte Dateien

---

## 📂 Dateistruktur (Datenaustausch)

Nach der Installation befinden sich Datenaustauschdateien hier:

```
Android/data/com.lanceoneprog.getraenke_zustellung/files/
├── app_transfer/
│   ├── upload/              <- Dateien zum Hochladen
│   │   ├── tour_4000_2024-01-15.json
│   │   └── tour_4700_2024-01-15.json
│   ├── download/            <- Von Softdrink2000
│   │   ├── tour_4000_2024-01-16.json
│   │   └── lieferschein_4000_2024-01-16.json
│   └── archive/             <- Verarbeitete Dateien
│       └── tour_4000_2024-01-15.json
```

**Zugriff per ADB:**
```bash
adb shell
cd /data/data/com.lanceoneprog.getraenke_zustellung/files/app_transfer
ls -la
```

---

## 🔄 Workflow: Datenaustausch mit Softdrink2000

### Scenario A: Touren exportieren und hochladen
1. Fahrer arbeitet eine Tour ab
2. Tagesabschluss exportiert Daten → `upload/` Ordner
3. Admin öffnet Datenaustausch-Manager
4. Admin klickt "Teilen (WhatsApp/Email)" oder kopiert Datei manuell
5. Datei wird an Softdrink2000 Server übertragen
6. Nach Verarbeitung wird Datei nach `archive/` verschoben

### Scenario B: Lieferscheine von Softdrink2000 importieren
1. Lieferscheine von Softdrink2000 werden in `download/` Ordner kopiert
2. Fahrer öffnet App und wählt Fahrernummer
3. App erkennt neue Lieferscheine und bietet Import an
4. Fahrer arbeitet Lieferscheine ab
5. Nach Tagesabschluss werden Daten exportiert

---

## 🧪 Testing ohne Softdrink2000-Server

### Option 1: Lokale JSON-Dateien erstellen
```bash
# Datei erstellen in download-Ordner
cat > tour_4000_2024-01-15.json << 'EOF'
{
  "tour_id": "tour_4000_2024-01-15",
  "fahrer_nr": 4000,
  "datum": "2024-01-15",
  "positionen": [
    {
      "artikel_nr": "1001",
      "artikel_name": "Coca Cola 1,5L",
      "menge_soll": 24,
      "einzelpreis": 1.50,
      "pfand_einzel": 0.08
    }
  ]
}
EOF
```

### Option 2: Mock-Touren mit FakeTourProvider
In `lib/services/sync_service.dart` ändern:
```dart
// Für lokales Testing: 
// fetchTourForDriver() gibt immer Testdaten zurück
```

---

## 🐛 Häufige Fehler und Lösungen

| Fehler | Ursache | Lösung |
|--------|--------|--------|
| "Failed to connect to server" | Warenwirtschaft-Server nicht erreichbar | Server starten oder Offline-Modus nutzen |
| "other_driver:999" Meldung | Tour-Konflikt erkannt | Dialog bestätigen oder alten Fahrer wechseln |
| "Fahrer konnte nicht angelegt werden" | PIN zu kurz/falsch | PIN muss 4 Ziffern sein |
| "Datei nicht vorhanden" | Falsche app_transfer Struktur | Ordner manuel erstellen |
| APK-Installation fehlgeschlagen | Alte Version noch installed | `adb uninstall com.lanceoneprog.getraenke_zustellung` |

---

## 📊 Testing Checklist

- [ ] Fahrer 4000/4700/6000 können sich anmelden
- [ ] Neue Fahrer können im Admin-Bereich angelegt werden
- [ ] Cloud-Verbindungen können hergestellt werden
- [ ] Datenaustausch-Manager öffnet und zeigt Dateien
- [ ] Upload/Download/Archiv-Tabs funktionieren
- [ ] Dateien können gelöscht und geteilt werden
- [ ] App stürzt nicht ab bei schnellen Fahrer-Wechseln
- [ ] Datenbank wird korrekt migriert (v2→v3)
- [ ] Offline-Betrieb funktioniert

---

## 📞 Support

Bei Fragen oder Fehlern:
1. Logcat anschauen: `adb logcat | grep -i error`
2. App-Logs exportieren: Admin → Datenaustausch → Share Logs
3. Datenbank-Zustand prüfen: `adb shell sqlite3 /data/data/.../database.db`
