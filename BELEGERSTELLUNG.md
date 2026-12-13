# Steuerlich korrekte Belegerstellung & Verbuchung

## Übersicht

Die Belegerstellung für Rechnungskorrektionen (Gutschriften) und Leergut-Verbuchung erfolgt **hybrid**:
- **App-Seite:** Berechnet Kontrollbeträge mit BigInt-Präzision, bereitet Rückmeldungs-JSON vor
- **FoxPro-Seite:** Validiert und zeigt Korrektionen an, importiert Leergut zu Kundenlager
- **Softdrink2000-Admin:** Erstellt manuell oder halb-automatisch die Rechnungskorrektur und bucht Leergut

## Workflow

### 1. Fahrer-Rückmeldung (App)

```
Fahrer macht Rückmeldung:
├─ Mengenänderung pro Position (Ist-Menge < Soll-Menge = Storno)
├─ Neue Leergut-Rückgaben (Gebinde + Menge)
└─ Fahrer-Notiz
```

**Rückmeldungs-JSON v2** enthält:
```json
{
  "format": "softdrink2000_rueckmeldung_v2",
  "auftraege": [
    {
      "auftrag_id": "...",
      "positionen": [
        {
          "menge_soll": 100,
          "menge_ist": 85    // -> 15 Stück Storno
        }
      ],
      "leergut_rueckgabe": [
        {
          "gebinde_id": "...",
          "menge": 10,
          "pfand_einzel": 0.08  // Katalogwert vor Steuer
        }
      ],
      "kontrollbetrag": 1234.56  // BigInt-Berechnung
    }
  ],
  "belegkorrektionen": [
    {
      "rechnungsnummer": "RE-2026-1001",
      "mengen_aenderungen": [...],
      "leergut_verbuchungen": [...]
    }
  ]
}
```

**Steuern in der App:**
- Positionen-Steuersatz wird für jede Position berechnet (netto-weise)
- Pfand-Steuersatz wird zentral behandelt
- Kontrollbetrag = alle Warenpreise (Brutto nach Ist-Menge) + Pfand (mit Steuern) - Leergut-Rückgaben

### 2. Import in Softdrink2000 (Hybrid)

**FoxPro-Skripte:**
- `fahrer_ausgabe_import.prg` - Existierende Schnittstelle für V1-Export
- `fahrer_rechnungskorrektur.prg` - **NEU**: Belegerstellung-Vorschau & Validation

**Aufruf:**
```foxpro
* Vorschau (schreibfrei)
DO fahrer_rechnungskorrektur.prg WITH "C:\...\kontrolle_xxx.txt", "PREVIEW"

* Validation der Korrektionen
DO fahrer_rechnungskorrektur.prg WITH "C:\...\kontrolle_xxx.txt", "PREPARE"
```

### 3. Rechnungskorrektur (Manuell in Softdrink2000)

**Prozess:**
1. Admin öffnet Rechnungs-Beleg in Softdrink2000
2. Vergleicht Originalbetrag vs. Kontrollbetrag
3. Erstellt **Rechnungskorrektur / Gutschrift**:
   - Storno-Positionen (Menge-Differenz mit Rabatten/Steuern)
   - Leergut-Rückgaben (neue Einträge zu Kundenlager)
4. Verbucht Korrektur gegen Originalrechnung

**Rechnungskorrektur-Struktur (FAKTURA):**
```
- RE_NR: "RE-2026-1001-GUT" (Gutschrift)
- LIEFER: [Rückmeldedatum vom Fahrer]
- GELIEFERT: .T.  (sofort als geliefert markiert)
- KORREKTUR_FÜR: "RE-2026-1001"  (Referenz zur Original)
- Status: "GUTSCHRIFT" oder "KORREKTUR"
```

**Leergut-Verbuchung (LEERGUT):**
```
Für jede neue Rückgabe ein Eintrag:
- KUND_NR: "..."
- GEBINDE_ID: "..."
- MENGE: +10  (Rückgabe = positive Menge)
- BETRAG_BRUTTO: 0.80 EUR (Katalogwert x Menge, vor Steuern)
- DATUM: [Fahrers Rückmelde-Datum]
- FAHRER_NR: [Fahrer-Nummer]
- LAGER_TYP: "KUNDENLAGER"
```

### 4. Lieferschein vs. Rechnung

**Lieferscheine** (FAKTURA.LIEFER ohne Zahlungsbedingungen):
- `GELIEFERT = .F.` bis Fahrer rückmeldet
- Werden durch Rückmeldung auf `GELIEFERT = .T.` gesetzt
- Leergut-Rückgaben werden gegengerechnet
- **Keine separaten Rechnungskorrektionen** nötig; das Leergut wird einfach verbucht

**Rechnungen** (FAKTURA mit Zahlungsbedingungen):
- Bleiben unverändert
- Rechnungskorrektur wird als separater Beleg erstellt (Gutschrift)
- Leergut wird zum Kundenlager verbucht (reduziert Zahlbetrag in separatem Schritt)

## Steuerfälle & Einschränkungen

### ✅ Unterstützt
- **Einfache Steuersätze**: Ein Steuersatz pro Auftrag (z.B. 7% oder 19%)
- **Mengenänderungen**: Storno von überschüssigen Mengen mit korrektem Rabatt
- **Lieferscheine**: Rückmeldung setzt `GELIEFERT = .T.`
- **Leergut-Verbuchung**: Neue Rückgaben zum Kundenlager
- **Liefergutschriften**: Auf Lieferscheine können Leergut-Gutschriften entstehen

### ❌ Nicht unterstützt (vorerst)
- **Gemischte Steuersätze**: Positionen mit unterschiedlichen Steuersätzen (z.B. 7% + 19%)
- **Sammelrechnungen**: Mehrere Lieferscheine auf einer Rechnung
- **Rabatte auf Einzelpositionen**: Werden in der App-Seite abgelehnt
- **Biersteuer**: Spezialfall, noch nicht validiert
- **Lieferscheine nur teilweise**: Zurückgabe einzelner Positionen aus Multi-Position-Lieferschein

## Implementierungs-Checklist

### App (Dart)
- [x] `belegerstellung_service.dart` - Datenklassen
- [x] `sync_service.erstelleBelegkorrektionen()` - Belegerstellung aus Tour
- [x] JSON v2 mit `belegkorrektionen` Metadaten
- [x] Tests für Belegerstellung-Logik
- [ ] Admin-UI für Import-Review

### FoxPro
- [x] `fahrer_rechnungskorrektur.prg` - Vorschau & Validation
- [ ] Automatische Leergut-Verbuchung (optional)
- [ ] Kompilierung neuer PRG zu FXP/EXE

### Softdrink2000
- [ ] Admin-Training für manuelle Rechnungskorrektionen
- [ ] Checkliste: Lieferschein vs. Rechnung Unterscheidung
- [ ] Audit-Trail für Korrektionen (Tracking)

## Datei-Referenzen

| Datei | Zweck | Änderung |
|-------|-------|----------|
| `lib/services/belegerstellung_service.dart` | Belegerstellung-Datenklassen | NEU |
| `lib/services/sync_service.dart` | JSON v2, Belegerstellung-Export | Erweitert |
| `softdrink2000/fahrer_rechnungskorrektur.prg` | Vorschau & Validation | NEU |
| `softdrink2000/fahrer_ausgabe_import.prg` | V1 Export (unverändert, wenn neu kompiliert) | Bestehend |

## Nächste Schritte

1. **FoxPro-Struktur-Analyse** abwarten (Agent liest FAKTURA/OFFPOST Tabellen)
2. **Automatische Leergut-Verbuchung** in FoxPro erweitern (optional)
3. **Tests schreiben** für Belegerstellung-Logik
4. **PRG kompilieren** zu FXP/EXE
5. **Admin-Dokumentation** für Rechnungskorrektur-Prozess

## Validation & Testing

Sobald Struktur bekannt:
1. Test-Beleg aus Softdrink2000 (Lieferschein + Rechnung)
2. App-Rückmeldung simulieren
3. JSON in `fahrer_rechnungskorrektur.prg` importieren
4. Vorschau prüfen vs. Originalbeleg
5. Manuelle Rechnungskorrektur durchführen
6. Steuern & Beträge validieren
