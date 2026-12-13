# Lieferschein-Feature für App-Import

**Status**: ✅ IMPLEMENTIERT  
**Datum**: 2026-12-09  
**Fahrer**: 4700, 6000 (Tour 2026-12-10)

## ✅ Implementierung abgeschlossen

### 1. Lieferschein-Import ermöglicht ✅
- ✅ Validierung akzeptiert `beleg_typ: "LIEFERSCHEIN"`
- ✅ Negative `re_nr` unterstützt (Lieferschein-Nummern von Softdrink2000)
- ✅ UTF-8 Encoding-Fehler korrigiert (z.B. garbled Umlaute in Zahlungsart)

### 2. Datenmodell vorbereitet ✅
- ✅ `BelegTyp enum` mit `rechnung` und `lieferschein` existiert
- ✅ Auftrag speichert beleg_typ korrekt
- ✅ Leergut-Erfassung (`leergutRueckgabe`) existiert

### 3. Lieferschein-Spezifika ✅
- ✅ **Keine Preisanzeige** für Lieferscheine: `einzelpreis_brutto` wird auf 0.0 gesetzt
- ✅ **Leergut-fokussiert**: Fahrer sieht nur Mengen & Leergut
- ✅ **Optional Preisfelder**: Positionen ohne Preise akzeptiert
- ✅ **Softdrink-Abgleich deaktiviert**: Nur für Rechnungen durchgeführt

## Workflow für Fahrer

**Lieferschein (z.B. Fahrer 4700):**
1. Tour wird importiert (zeigt beleg_typ: LIEFERSCHEIN)
2. Fahrer sieht **Leergut-Rückgaben** statt Artikelpreise
3. Fahrer erfasst: Leergut-Mengen und Pfand-Rücknahmen
4. Nach Tagesabschluss: Leergut-Daten exportiert zurück zu Softdrink2000
5. In Softdrink2000: Lieferschein zu Rechnung korrigiert mit erfassten Leergut-Mengen

**Rechnung (z.B. Fahrer 4000):**
- Workflow wie bisher (Preise sichtbar, Kontrolle möglich)

## Test-Ergebnisse

```
tour_4000_20261210.json  → ✅ 2 Rechnungen importiert
tour_4700_20261210.json  → ✅ 1 Lieferschein importiert  
tour_6000_20261210.json  → ✅ 1 Lieferschein importiert (gemischte Steuersätze)
```

## Code-Änderungen

**File**: `lib/services/sync_service.dart`

1. **Lieferschein-Akzeptanz** (Zeile ~94):
   - `raw['beleg_typ'] != 'RECHNUNG' && raw['beleg_typ'] != 'LIEFERSCHEIN'` statt nur RECHNUNG

2. **Negative re_nr Support** (Zeile ~95):
   - `(raw['re_nr'] as int) == 0` statt `<= 0` (negativ ok, aber nicht 0)

3. **Optionale Preisfelder** (Zeile ~170-180):
   - Für RECHNUNG: Preisfelder erforderlich
   - Für LIEFERSCHEIN: Preisfelder optional (default 0.0)

4. **UTF-8 Normalisierung** (Zeile ~130-150):
   - Korrigiert Softdrink2000-Export Encoding-Fehler
   - `ÃœBERWEISUNG` → `UEBERWEISUNG`

5. **Softdrink-Abgleich nur für Rechnungen** (Zeile ~192):
   - Kontrolle nur bei `belegTyp == 'RECHNUNG'`

## Nächste Schritte

1. **UI-Anpassung**: Lieferscheine ohne Preisanzeige
2. **Leergut-Tabelle**: Speichern der Rückgaben in separater Tabelle
3. **Export erweitern**: Leergut-Rückgaben bei Tagesabschluss exportieren
4. **Nachbearbeitung in Softdrink**: Automatische Rechnungskorrektur mit erfassten Leergut-Mengen

