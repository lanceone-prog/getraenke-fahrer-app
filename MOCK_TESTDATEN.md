# 🧪 Mock-Testdaten für Offline-Testing

## Das Problem
Der Warenwirtschaft-Server ist nicht immer online. Deshalb haben wir **Mock-Testdaten** implementiert, damit du die App auch **offline testen** kannst!

---

## ✅ Wie funktioniert es?

Die App erkennt automatisch, wenn du einen **Test-Fahrer** eingibst:

```
Fahrernummer: 4000  ← Test-Fahrer mit Mock-Daten
PIN:          1111
```

**Was passiert intern:**
1. App erkennt Fahrernummer `4000`
2. Statt Server abzufragen → Lädt Mock-Testdaten
3. 3 realistische Touren/Lieferscheine werden angezeigt
4. Fahrer kann sofort arbeiten!

---

## 🎯 Verfügbare Test-Fahrer

| Fahrernummer | PIN | Testdaten | Status |
|------------|-----|-----------|--------|
| **4000** | 1111 | ✅ Mock-Touren | ✅ Aktiv |
| **4700** | 1111 | ✅ Mock-Touren | ✅ Aktiv |
| **6000** | 1111 | ✅ Mock-Touren | ✅ Aktiv |
| **999** | 1111 | ✅ Mock-Touren | ✅ Demo |

---

## 📋 Mock-Testdaten enthalten

### Tour 1: Rechnung (Vollständig)
```
Auftrag ID: RE-2026-1001
Typ: RECHNUNG (mit Preisen)
Kunde: Alpha Getränke · Lorenz Huber

Positionen:
├─ 8x Helles Vollbier 20x0,5l
│  Preis: €16,90 pro Kasten
│  Pfand: €3,10 pro Kasten
└─ 5x Mineralwasser Classic 12x0,7l
   Preis: €6,50 pro Kasten
   Pfand: €3,30 pro Kasten
```

### Tour 2: Lieferschein (Ohne Preise)
```
Auftrag ID: LS-2026-1002
Typ: LIEFERSCHEIN (keine Preise auf Beleg!)
Kunde: Gasthof zum Hirsch

Positionen:
├─ 12x Helles Vollbier 20x0,5l
│  Pfand: €3,10 pro Kasten
└─ 4x Apfelschorle 12x0,7l
   Pfand: €3,30 pro Kasten
```

### Tour 3: Rechnung (Einfach)
```
Auftrag ID: RE-2026-1003
Typ: RECHNUNG
Kunde: Büro-Service TechPark

Positionen:
└─ 10x Mineralwasser Classic 12x0,7l
   Preis: €6,50 pro Kasten
   Pfand: €3,30 pro Kasten
```

---

## 🚀 So testest du mit Mock-Daten

### Schritt 1: App starten
```
App-Screen: Login
```

### Schritt 2: Fahrer eingeben
```
Fahrernummer: 4000
PIN:          1111
```

### Schritt 3: "Tour abrufen & starten" drücken
```
✅ App zeigt jetzt 3 Test-Touren!
```

### Schritt 4: Mit Touren arbeiten
- Positionen bearbeiten (Menge ändern)
- Leergut erfassen
- Rückgaben dokumentieren
- Tagesabschluss exportieren

---

## 🔄 Wie funktioniert es technisch?

**Code in `lib/services/sync_service.dart`:**

```dart
/// 1. Tour per Fahrernummer über WLAN/Netz abrufen
Future<Tour> fetchTourForDriver(String fahrerNummer) async {
  // Test-Fahrer 4000, 4700, 6000, 999 mit Mock-Testdaten laden
  if (['999', '4000', '4700', '6000'].contains(fahrerNummer)) {
    await Future.delayed(const Duration(milliseconds: 500));
    return _getDemoTour(fahrerNummer);
  }

  // Sonst: Versuche von Warenwirtschaft-Server zu laden
  final response = await _dio.get('$apiBaseUrl/touren', ...);
  return parseTourForImport(jsonEncode(response.data));
}
```

**Das heißt:**
1. `['999', '4000', '4700', '6000']` = Test-Fahrer
2. `_getDemoTour()` = Mock-Testdaten zurückgeben
3. Alle anderen = Versuch Server zu laden

---

## 🎓 Wichtig zu wissen

### Offline-Betrieb
✅ App funktioniert auch ohne Server!
- Mock-Daten werden sofort geladen
- Keine Wartezeit
- Perfekt zum Testen

### Reale Touren
Wenn der Server **später** online ist:
1. Gib eine **andere Fahrernummer** ein (z.B. 5000, 8000, etc.)
2. App versucht vom echten Server zu laden
3. Wenn erfolgreich → Reale Touren

### Wechsel zwischen Mock und Server
```
Test-Session:        → Fahrer 4000/PIN 1111 → Mock-Daten
Produktion:          → Fahrer 5000/PIN 1234 → Echte Daten
```

---

## 🧪 Test-Szenarien mit Mock-Daten

### Test 1: Rechnung mit Preisen
1. Fahrer: 4000, PIN: 1111
2. Erste Tour: RE-2026-1001 (Rechnung)
3. Menge ändern
4. Leergut erfassen
5. Preis neu berechnen

### Test 2: Lieferschein ohne Preise
1. Fahrer: 4000, PIN: 1111
2. Zweite Tour: LS-2026-1002 (Lieferschein)
3. Rückgaben erfassen
4. Unterschrift erfassen
5. Exportieren

### Test 3: Fahrer-Wechsel
1. Fahrer: 4000 starten
2. Button: "Fahrer wechseln"
3. Fahrer: 4700 eingeben
4. Neue Mock-Touren für 4700 laden

### Test 4: Admin-Bereich
1. Admin-PIN: 1234
2. Neuer Fahrer anlegen (z.B. 7000)
3. Fahrer: 7000 anmelden
4. ❌ **Kein Server** → Fehler (erwartet)
5. Oder Mock-Fahrer 4000 → ✅ Funktioniert

---

## ❓ Häufige Fragen

**F: Warum zeigt die App 3 Touren auf einmal?**
A: Das sind die Mock-Testdaten. Der Server würde nur 1 echte Tour pro Tag geben.

**F: Warum hat der Lieferschein keine Preise?**
A: Das ist korrekt! Lieferscheine zeigen nur Mengen und Pfand, keine Verkaufspreise.

**F: Kann ich die Mock-Daten ändern?**
A: Ja! Siehe Datei: `lib/services/sync_service.dart` Zeile 590+

**F: Wie mache ich Mock-Daten aus?**
A: Wenn du möchtest, dass nur der echte Server funktioniert:
   1. Die `if` Abfrage entfernen (Zeile 24-27)
   2. App neu bauen
   3. Jetzt funktionieren nur echte Fahrer

---

## 🔧 Mock-Daten anpassen

**Datei:** `lib/services/sync_service.dart` (Zeile 590-680)

**Beispiel: Neue Position hinzufügen**

```dart
AuftragsPosition(
  pos: 3,  // neue Position
  artNr: '5000',
  bezeichnung: 'Softdrink XYZ',
  mengeSoll: 20,
  einzelPreisBrutto: 10.00,
  pfandEinzel: 2.50,
),
```

**Beispiel: Neuen Auftrag hinzufügen**

```dart
Auftrag(
  auftragId: 'RE-2026-9999',
  belegTyp: BelegTyp.rechnung,
  zahlungsArtSoll: ZahlungsArt.bar,
  sortIndex: 3,
  kunde: Kunde(
    kdNr: '99999',
    name: 'Dein Kunde',
    strasse: 'Deine Straße 1',
    plz: '12345',
    ort: 'Deine Stadt',
    telefon: '+49 123 456789',
    bemerkung: 'Bemerkung',
  ),
  positionen: [/* ... */],
),
```

Danach: `flutter build apk --release` und neu installieren.

---

## 🚀 Nächste Schritte

1. **Jetzt testen:** Mit Mock-Daten und Fahrer 4000/PIN 1111
2. **Bugs melden:** Wenn etwas nicht stimmt
3. **Später:** Wenn Server online: Echte Fahrer verwenden
4. **Produktion:** Server-URL in `sync_service.dart` Zeile 19 eintragen

---

**Viel Erfolg beim Testen!** 🎉

Die Mock-Daten sind realistisch und enthalten alle Testfälle, die du brauchst!
