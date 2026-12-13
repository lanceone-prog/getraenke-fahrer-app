# Quick Reference: FoxPro Invoice Database Structure

## Three Core Tables

### 1️⃣ FAKTURA (Invoice Header)
- **Purpose:** Master invoice record
- **Key ID:** `fakt_nr` (invoice number)
- **Delivery Status:** `geliefert` (L) = `.F.` (not delivered) or `.T.` (delivered)
- **Invoice Status:** `abgerech` (L) = invoiced
- **Amounts:** `brutto`, `pfand`, `mwst`
- **Dates:** `liefer` (delivery), `rech_dat` (invoice), `ruckgabe` (return)

### 2️⃣ OFFPOST (Line Items)
- **Purpose:** Individual articles per invoice
- **Key ID:** `fakt_nr` + line sequence
- **Quantity:** `menge` (can be negative for corrections)
- **Pricing:** `preis` (unit), `brutto` (line total), `pfand` (deposit)
- **⭐ CRITICAL:** `storno` (L) = `.T.` marks reversals/corrections
- **Payment:** `zahlart` ("STORNO", "GUTSCHRIFT", "LEERGUT_RUECK")

### 3️⃣ LEERGUT (Returned Containers)
- **Purpose:** Track empty bottle/crate returns
- **Link:** `fakt_nr` → original invoice
- **Return Type:** `pfandnr` (container code like "FLASCHE", "KASTEN")
- **Quantity:** `menge` (how many returned)
- **Credit:** `preis` (refund per unit), `brutto` (total refund)

---

## Identifying Corrections/Refunds

### How System Marks Corrections:
```
OFFPOST.storno = .T.  ← This means REVERSAL/CREDIT
└─ Negative menge (quantity)
└─ Negative brutto (amount)
└─ zahlart = "STORNO" or "GUTSCHRIFT"
```

### Example: Correction Record
```
Before:  menge=100, brutto=500.00, storno=.F.  (normal sale)
After:   menge=-100, brutto=-500.00, storno=.T.  (reversal)
```

---

## "Not Yet Delivered" Query

```sql
SELECT * FROM faktura 
WHERE liefer = TODAY() AND geliefert = .F.
-- Shows invoices scheduled for today but not yet delivered
```

---

## Return Container Tracking

```
LEERGUT table stores all returns:
- Grouped by pfandnr (container type)
- Amount calculated as: menge × preis
- Converted to OFFPOST line with art_nr = "LEERGUT_RUECK"
```

---

## Field Types Quick Map

| Code | Meaning | Example |
|------|---------|---------|
| **N** | Number | 123, 45.67 |
| **C** | Character/Text | "FLASCHE", "KASTEN" |
| **D** | Date | {2024-12-09} |
| **L** | Logical | `.T.` (yes) or `.F.` (no) |
| **M** | Memo | Long text field |
| **T** | Timestamp | Date + Time |

---

## Key Findings Summary

✅ **Working Well:**
- Delivery tracking (geliefert flag)
- Correction marking (storno flag)
- Return container management (LEERGUT table)
- Deposit/tax integration

⚠️ **Gaps:**
- No reversal-to-original linkage field (implicit via amounts)
- No formal storno field in FAKTURA header (only in OFFPOST)
- GUTSCHR (credit notes table) not documented

📌 **Important:**
- Corrections stored as **negative line items** with `storno = .T.`
- Deposits (pfand) are **separate from article price**
- Empty returns (LEERGUT) are **aggregated per container type**

---

## For Implementation

**To create a valid correction:**
1. Add new OFFPOST line with same fakt_nr
2. Set `storno = .T.`
3. Use negative `menge` and `brutto`
4. Set `zahlart` to "STORNO" or "GUTSCHRIFT"
5. Keep `geliefert` consistent with original

**For returns:**
1. Record in LEERGUT table
2. Link via original `fakt_nr`
3. System auto-aggregates to OFFPOST as "LEERGUT_RUECK"
