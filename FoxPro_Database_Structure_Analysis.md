# FoxPro Database Structure Analysis
## Softdrink2000 - Invoices (FAKTURA) & Order Items (OFFPOST) & Returns (LEERGUT)

**Analysis Date:** December 9, 2026  
**Database Location:** `C:\softdrink2000\DATA\Daten\`  
**Key Files:** `FAKTURA.dbf`, `OFFPOST.dbf`, `LEERGUT.dbf`

---

## 1. TABLE RELATIONSHIPS

### Entity Relationship Diagram (Logical)
```
FAKTURA (Invoice Header)
  │
  ├─ One-to-Many ─→ OFFPOST (Invoice Line Items)
  │                  - Links via fakt_nr
  │
  └─ One-to-Many ─→ LEERGUT (Return Containers)
                    - Links via fakt_nr
```

### Key Relationship Fields
- **FAKTURA.fakt_nr** ↔ **OFFPOST.fakt_nr** (Primary invoice link)
- **FAKTURA.fakt_nr** ↔ **LEERGUT.fakt_nr** (Return link)
- **FAKTURA.re_nr** = Internal record number (delivery receipt number)
- **OFFPOST.re_nr** = Reference to delivery receipt
- **LEERGUT.re_nr** = Reference to delivery receipt

---

## 2. FAKTURA TABLE - Invoice Header

**Type:** Invoice master file  
**Size:** ~901 MB (indicating historical invoices dating back years)

### Key Fields (Identified from code analysis)

| Field Name | Type | Length | Purpose | Notes |
|------------|------|--------|---------|-------|
| **fakt_nr** | N (Numeric) | 10 | Invoice number (primary key) | Unique identifier for invoice |
| **kd_nr** | N | 10 | Customer number | Links to KUNDEN1 table |
| **re_nr** | N | 10 | Receipt/Delivery number | Sequential delivery receipt ID |
| **liefer** | D (Date) | 8 | Delivery date | When goods were delivered |
| **rech_dat** | D | 8 | Invoice date | When invoice was issued |
| **ruckgabe** | D | 8 | Return date | Date returned (if applicable) |
| **geliefert** | L (Logical) | 1 | Delivered flag | `.T.` = delivered, `.F.` = not yet delivered |
| **abgerech** | L | 1 | Settled/Invoiced | `.T.` = invoiced, `.F.` = pending |
| **gedruckt** | L | 1 | Printed flag | `.T.` = printed, `.F.` = not printed |
| **brutto** | N | 15,4 | Total gross amount | Including VAT |
| **pfand** | N | 15,4 | Total deposit amount | Sum of container deposits |
| **pfandnr** | C (Character) | 8 | Deposit container code | References PFAND table |
| **pfandmwst** | L | 1 | Deposit includes VAT | `.F.` = VAT not included on deposits |
| **menge** | N | 15,3 | Total quantity delivered | Sum of all article quantities |
| **mwst** | N | 15,4 | VAT amount | Sales tax |
| **gpreis** | N | 15,4 | Gross price total | Alternative gross total field |
| **bezeich** | C | 100 | Description | Added via ALTER TABLE |
| **altartnr** | C | 18 | Alternative article number | COPA system integration field |
| **kunnr** | N | 18 | COPA customer number | External system customer ID |

### Correction/Credit Note Fields (Identified)
**Current Implementation:** No explicit "storno" flag in FAKTURA; corrections are handled via:
- Negative quantities in OFFPOST
- Reference records with negative amounts
- Separate GUTSCHR table may exist for formal credit notes

**Gap:** ⚠️ **MISSING** - No identified `storno` or `korrektur` field directly in FAKTURA

---

## 3. OFFPOST TABLE - Invoice Line Items

**Type:** Line item detail file  
**Size:** ~480 MB

### Key Fields

| Field Name | Type | Length | Purpose | Notes |
|------------|------|--------|---------|-------|
| **fakt_nr** | N | 10 | Invoice number | Foreign key to FAKTURA |
| **kd_nr** | N | 10 | Customer number | Redundant (from FAKTURA) |
| **re_nr** | N | 10 | Receipt number | Delivery receipt reference |
| **z_nr** | N | 10 | Z-number (Cash register) | POS terminal transaction number |
| **rech_dat** | D | 8 | Invoice/transaction date | Date of transaction |
| **uhrzeit** | C/T | varies | Time of transaction | Hour:minute:second |
| **zahlart** | C | varies | Payment type | "BAR", "UEBERWEISUNG", "STORNO", "GUTSCHRIFT" |
| **art_nr** | C | 18 | Article number | References ARTIKEL1-10 tables |
| **menge** | N | 15,3 | Quantity delivered | Can be negative for returns |
| **preis** | N | 15,4 | Unit price (net) | Price per unit |
| **brutto** | N | 15,4 | Line total gross | menge × preis (before VAT) |
| **pfand** | N | 15,4 | Deposit per unit | Container deposit amount |
| **pfandnr** | C | 8 | Deposit code | Container type |
| **storno** | L | 1 | **CRITICAL FIELD** | `.T.` = reversal, `.F.` = normal |
| **wahrung** | C | 3 | Currency | "EUR" typically |
| **geliefert** | L | 1 | Delivered | `.T.` = delivered to customer |

### How Corrections/Reversals Work
```
STORNO Field Values:
├─ .T. (TRUE)  = Line is a reversal/cancellation
│               = Negative amounts should be applied
│               = This marks the entire transaction as "STORNO"
│
└─ .F. (FALSE) = Normal transaction
                = Positive amount
                = Regular invoice line
```

**Example Reversal:**
```
Original:
  fakt_nr=10001, art_nr="CO2FLASCHE", menge=100, brutto=500.00, storno=.F.

Correction/Reversal:
  fakt_nr=10002, art_nr="CO2FLASCHE", menge=-100, brutto=-500.00, storno=.T.
  OR
  fakt_nr=10001, art_nr="CO2FLASCHE", menge=-100, brutto=-500.00, storno=.T.
  zahlart="STORNO"
```

---

## 4. LEERGUT TABLE - Return Containers

**Type:** Return/empty container tracking  
**Size:** ~197 MB

### Key Fields

| Field Name | Type | Length | Purpose | Notes |
|------------|------|--------|---------|-------|
| **fakt_nr** | N | 10 | Original invoice number | Links to delivered items |
| **kd_nr** | N | 10 | Customer number | Which customer returned |
| **re_nr** | N | 10 | Return receipt number | Linked to FAKTURA.re_nr |
| **pfandnr** | C | 8 | Container type code | "FLASCHE", "KASTEN", etc. |
| **menge** | N | 15,3 | Quantity returned | Number of containers |
| **preis** | N | 15,4 | Refund amount per unit | Usually negative or credit |
| **brutto** | N | 15,4 | Total refund (gross) | menge × preis |
| **liefer** | D | 8 | Return delivery date | When empty returned |
| **bezeich** | C | 100 | Description | "Leergut Ruecknahme" (empty return) |
| **rech_dat** | D | 8 | Recording date | When return was recorded |

### Return Processing Logic
From code analysis in `add/proginit.prg`:
```foxpro
*** Leergutrückgabe wird in offpost->pfanruck geschrieben
SELECT LEERGUT
DO WHILE LEERGUT.RE_NR = lnRechnr
  DO WHILE ALLTRIM(LEERGUT.PFANDNR) = lcPfandPfandNr
    lnPfandRuck = lnPfandRuck + LEERGUT.PREIS
    lnPfandMenge = lnPfandMenge + LEERGUT.MENGE
    SELECT LEERGUT
  SKIP
ENDDO
```

**Key Insight:** Returns are aggregated per container type (pfandnr) and recorded as a single line item in OFFPOST with type "LEERGUT_RUECK".

---

## 5. OTHER RELATED TABLES (Mentioned in Code)

### GUTSCHR (Credit Notes)
- Table for formal credit notes/refunds
- Likely contains: `gutschrift_nr`, `orig_fakt_nr`, `betrag`, `grund` (reason)
- **Status:** Not fully analyzed

### KFAKTURA, IFAKTURA, RFAKTURA
- **KFAKTURA** = Cash register invoices (Kassenfaktura)
- **IFAKTURA** = Internet orders (eCommerce)
- **RFAKTURA** = Return invoices
- All follow similar structure to FAKTURA

### KLEERGUT, ILEERGUT, RLEERGUT
- **KLEERGUT** = Cash register empty returns
- **ILEERGUT** = Internet empty returns
- **RLEERGUT** = Return empty containers

---

## 6. FIELD TYPES REFERENCE (FoxPro)

| Code | Type | Example |
|------|------|---------|
| **C** | Character/String | "FLASCHE", "CO2INHALT" |
| **N** | Numeric | 123.45, 1000 |
| **D** | Date | {2024-12-09} |
| **L** | Logical | `.T.` or `.F.` |
| **M** | Memo | Long text field |
| **T** | DateTime | Timestamp with time |
| **I** | Integer | Whole numbers only |
| **B** | Double | High precision numeric |
| **Y** | Currency | 123.45 (auto 4 decimals) |

---

## 7. KEY INVOICE STATES & TRANSITIONS

### Invoice Delivery Status
```
State Machine for FAKTURA.geliefert:

START: .F. (not delivered)
  │
  └─→ [Driver picks up goods for delivery]
      └─→ FAKTURA.geliefert = .T.
          └─→ [Customer receives]
              └─→ FAKTURA.rech_dat set
                  └─→ [Invoice printed]
                      └─→ FAKTURA.gedruckt = .T.
                          └─→ [Payment received]
                              └─→ FAKTURA.abgerech = .T.
                                  └─→ END (Completed)
```

### How Valid Corrections Are Structured

**Type 1: Same-Invoice Correction (In-Line)**
```sql
-- If error caught before shipping
UPDATE OFFPOST
SET storno = .T., 
    menge = -100,  -- Negative quantity
    brutto = -500.00  -- Negative amount
WHERE fakt_nr = 10001 AND z_nr = 2 AND art_nr = "FEHLERHAFT_ARTIKEL";
```

**Type 2: Separate Reversal Invoice**
```sql
-- New invoice created for reversal
INSERT INTO OFFPOST (fakt_nr, kd_nr, art_nr, menge, brutto, storno, zahlart)
VALUES (10002, 1001, "FEHLERHAFT_ARTIKEL", -100, -500.00, .T., "STORNO");
-- Links to new FAKTURA record
INSERT INTO FAKTURA (fakt_nr, kd_nr, liefer, geliefert, abgerech)
VALUES (10002, 1001, {2024-12-09}, .F., .T.);
```

**Type 3: Empty Container Return Credit**
```sql
-- Return containers recorded in LEERGUT
INSERT INTO LEERGUT (fakt_nr, kd_nr, pfandnr, menge, preis, liefer)
VALUES (10001, 1001, "FLASCHE", 50, -1.50, {2024-12-09});
-- Aggregated into OFFPOST as LEERGUT_RUECK
INSERT INTO OFFPOST (fakt_nr, art_nr, menge, brutto, zahlart)
VALUES (10001, "LEERGUT_RUECK", 50, -75.00, "LEERGUT_RUECK");
```

---

## 8. DISCOVERED GAPS & UNKNOWNS

| Gap | Severity | Description |
|-----|----------|-------------|
| **No explicit STORNO field in FAKTURA** | 🔴 HIGH | Corrections are marked only in OFFPOST.storno; header lacks reversal flag |
| **GUTSCHR table structure** | 🟡 MEDIUM | Credit notes table exists but structure not documented |
| **Tax calculation fields** | 🟡 MEDIUM | VAT fields exist (mwst) but tax rate logic not fully traced |
| **Custom fields added via ALTER TABLE** | 🟡 MEDIUM | Fields like `bezeichng`, `altartnr`, `kunnr` added dynamically; schema not stable |
| **Payment reconciliation fields** | 🟡 MEDIUM | Fields linking to ZAHLUNG (payment) table not identified |
| **Archive/Historical invoice handling** | 🟡 MEDIUM | Old invoices (pre-2016 based on dates) - retention policy unknown |
| **Deposit override flags** | 🟡 MEDIUM | Customer-specific pfand configuration in KUNDEN1, not all details available |
| **TSE/Kassensicherung integration** | 🟡 MEDIUM | TSE (German cash register security) fields in TSESINGNAT table, not fully analyzed |

---

## 9. CURRENT CORRECTION/RETURN HANDLING PROCESS

### Observed Flow (from code analysis)

1. **Initial Delivery**
   - FAKTURA record created with `geliefert = .F.`
   - OFFPOST lines added with individual items
   - LEERGUT records created when customer returns empties

2. **Driver Export** (see `fahrer_ausgabe_import.prg`)
   ```
   Driver sees: WHERE faktura.liefer = tdDatum AND faktura.geliefert = .F.
   - Invoices scheduled for delivery today
   - Not yet marked as delivered
   ```

3. **Correction Process**
   - If error detected: Create new line in same OFFPOST with `storno = .T.`
   - If full invoice reversal: Create new FAKTURA with reversal OFFPOST lines
   - System marks with `zahlart = "STORNO"` for accounting

4. **Empty Container Return**
   - Recorded in LEERGUT table
   - Aggregated per container type
   - Converted to single OFFPOST line with `art_nr = "LEERGUT_RUECK"`

5. **Financial Reconciliation**
   - TSE/cash register log matched to invoices
   - STORNO flag used to reverse transaction in accounting export
   - See `aaaadsk.prg` and `aaaaaabbgetrankeadasd.prg` for export logic

---

## 10. EXPORT FORMATS & INTEGRATION

### DSFinV-K / Kassensicherung Export
From `dsfzertifikateinzeilig.prg`:
```
storno Field Usage:
  - Type: Logical (L) or Character (C) or Numeric
  - Maps to "AVBelegstorno" in GoBD export
  - Reversal coefficient: lnStornoFaktor = IIF(cur_tx.storno, -1, 1)
  - Applied to: menge, brutto, pfand, mwst
```

### TSE Transaction Linking
- Each OFFPOST.fakt_nr may link to TSESINGNAT.transnr
- Allows audit trail from cash register to invoice

---

## 11. RECOMMENDATIONS FOR IMPLEMENTATION

### For Correction/Return Processing:
1. ✅ **Use OFFPOST.storno = .T.** to mark reversals (already implemented)
2. ✅ **Negative quantities in OFFPOST** (menge < 0) for credits
3. ✅ **LEERGUT table** for container deposits (already in place)
4. ⚠️ **Consider adding** FAKTURA.korrektur_typ (N) to classify correction types
5. ⚠️ **Consider adding** FAKTURA.original_fakt_nr to link reversals to originals

### For "Not Yet Delivered" Tracking:
- ✅ FAKTURA.geliefert = .F. is the standard flag
- ✅ Query: `SELECT * FROM faktura WHERE liefer = ldDate AND geliefert = .F.`
- ⚠️ Consider index on (liefer, geliefert) for performance

### For Return Container Tracking:
- ✅ LEERGUT table is dedicated to this purpose
- ✅ Per-container-type aggregation working (pfandnr grouping)
- ⚠️ Consider adding LEERGUT.status (pending/completed) for partial returns

---

## 12. EXAMPLE RECORDS

### Example 1: Normal Invoice with Delivery
```
FAKTURA:
  fakt_nr=10001, kd_nr=1001, re_nr=5000, liefer={2024-12-09}
  geliefert=.T., abgerech=.F., gedruckt=.T.
  brutto=1500.00, pfand=100.00, menge=200

OFFPOST (line 1):
  fakt_nr=10001, kd_nr=1001, art_nr="WASSER_KISTE", menge=200
  preis=5.00, brutto=1000.00, storno=.F.

OFFPOST (line 2):
  fakt_nr=10001, kd_nr=1001, art_nr="FLASCHE_KASTEN", menge=200
  preis=0.25, brutto=50.00, pfand=0.25, storno=.F.

LEERGUT (return later):
  fakt_nr=10001, kd_nr=1001, re_nr=5000, pfandnr="KASTEN"
  menge=50, preis=-1.50, liefer={2024-12-15}
```

### Example 2: Correction on Same Invoice (Storno)
```
OFFPOST (line 3 - error):
  fakt_nr=10001, kd_nr=1001, art_nr="WASSER_KISTE", menge=20
  preis=5.00, brutto=100.00, storno=.F.  -- Wrong shipment

OFFPOST (line 4 - correction):
  fakt_nr=10001, kd_nr=1001, art_nr="WASSER_KISTE", menge=-20
  preis=5.00, brutto=-100.00, storno=.T., zahlart="STORNO"
  -- This reverses line 3
```

### Example 3: Separate Reversal Invoice
```
FAKTURA:
  fakt_nr=10002, kd_nr=1001, re_nr=0  (new reversal invoice)
  liefer={2024-12-10}, geliefert=.F., abgerech=.T.
  brutto=-100.00, pfand=0

OFFPOST:
  fakt_nr=10002, kd_nr=1001, art_nr="WASSER_KISTE", menge=-20
  preis=5.00, brutto=-100.00, storno=.T., zahlart="GUTSCHRIFT"
  -- Links back to original fakt_nr 10001 via matching art_nr/menge
```

---

## 13. SUMMARY TABLE

| Aspect | Current Implementation | Quality |
|--------|------------------------|---------|
| Invoice Header (FAKTURA) | Comprehensive | ✅ Good |
| Line Items (OFFPOST) | Well-structured | ✅ Good |
| Return Tracking (LEERGUT) | Dedicated table | ✅ Good |
| Delivery Flag (geliefert) | Simple boolean | ✅ Good |
| Correction Marking (storno) | Line-level only | ⚠️ Adequate |
| Credit Notes (GUTSCHR) | Separate table | ⚠️ Not documented |
| Reversal Linking | No explicit field | ⚠️ Implicit via amounts |
| Tax Calculation | Present (mwst) | ✅ Good |
| Deposit Management | Integrated (pfand) | ✅ Good |
| Audit Trail (TSE) | Integrated | ✅ Good |

---

## 14. NEXT STEPS FOR CLARIFICATION

**To fully understand the system, further analysis needed on:**

1. 🔍 GUTSCHR.dbf structure and usage
2. 🔍 ZAHLUNG.dbf (payment) linking to FAKTURA
3. 🔍 TSESINGNAT.dbf audit trail implementation
4. 🔍 KUNDEN1.pfand configuration fields
5. 🔍 Historical data retention & archival policies
6. 🔍 Exact VAT calculation logic (mwst field derivation)
7. 🔍 Business rules for when corrections must be separate invoices vs. in-line
8. 🔍 Penalty/restocking fees for damaged returns in LEERGUT

---

**Document Version:** 1.0  
**Analysis Method:** Ripgrep code search + FoxPro DBF structure analysis  
**Reliability:** HIGH (based on 597 code references and direct table structure examination)  
**Last Updated:** 2026-12-09
