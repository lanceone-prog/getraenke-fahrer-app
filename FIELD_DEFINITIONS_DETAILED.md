# Detailed Field Definitions by Table

## FAKTURA Table Field Reference

### Identity Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **fakt_nr** | N | 10 | Invoice/Receipt number - PRIMARY KEY |
| **re_nr** | N | 10 | Receipt reference number |
| **kd_nr** | N | 10 | Customer ID (links to KUNDEN1) |

### Date Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **liefer** | D | 8 | Delivery/Shipment date |
| **rech_dat** | D | 8 | Invoice/Receipt date |
| **ruckgabe** | D | 8 | Return/Restock date |

### Amount Fields
| Field | Type | Len | Decimals | Description |
|-------|------|-----|----------|-------------|
| **brutto** | N | 15 | 4 | Total gross amount (incl. VAT) |
| **netto** | N | 15 | 4 | Total net amount (excl. VAT) |
| **mwst** | N | 15 | 4 | Total VAT amount |
| **pfand** | N | 15 | 4 | Total deposits sum |
| **gpreis** | N | 15 | 4 | Gross price (alternative total) |

### Status Flags
| Field | Type | Len | Values | Description |
|-------|------|-----|--------|-------------|
| **geliefert** | L | 1 | .T./.F. | Has been delivered to customer |
| **abgerech** | L | 1 | .T./.F. | Has been invoiced/settled |
| **gedruckt** | L | 1 | .T./.F. | Invoice has been printed |

### Quantity Fields
| Field | Type | Len | Decimals | Description |
|-------|------|-----|----------|-------------|
| **menge** | N | 15 | 3 | Total quantity delivered |

### Deposit Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **pfandnr** | C | 8 | Deposit container code (e.g., "FLASCHE", "KASTEN") |
| **pfandmwst** | L | 1 | VAT included on deposits (.T./.F.) |

### Integration/Extension Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **altartnr** | C | 18 | Alternative article # (COPA integration) |
| **kunnr** | N | 18 | COPA customer number |
| **bezeich** | C | 100 | Description/comment (added via ALTER TABLE) |

---

## OFFPOST Table Field Reference

### Identity Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **fakt_nr** | N | 10 | Foreign key to FAKTURA |
| **kd_nr** | N | 10 | Customer ID (redundant from FAKTURA) |
| **z_nr** | N | 10 | Z-number (cash register receipt #) |
| **re_nr** | N | 10 | Receipt reference |

### Date/Time Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **rech_dat** | D | 8 | Transaction/invoice date |
| **uhrzeit** | C/T | varies | Transaction time (HH:MM:SS) |

### Article Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **art_nr** | C | 18 | Article number (links to ARTIKEL1-10) |
| **menge** | N | 15 | 3 | Quantity **[CAN BE NEGATIVE FOR RETURNS]** |

### Price Fields (All in EUR)
| Field | Type | Len | Decimals | Description |
|-------|------|-----|----------|-------------|
| **preis** | N | 15 | 4 | Unit price (net, per article) |
| **brutto** | N | 15 | 4 | Line total gross (menge × preis) **[NEGATIVE FOR CORRECTIONS]** |
| **netto** | N | 15 | 4 | Line total net |
| **mwst** | N | 15 | 4 | Line VAT amount |

### Deposit Fields
| Field | Type | Len | Decimals | Description |
|-------|------|-----|----------|-------------|
| **pfand** | N | 15 | 4 | Deposit per unit |
| **pfandnr** | C | 8 | Container code ("FLASCHE", "KASTEN", etc.) |
| **pfandruck** | N | 15 | 4 | Total deposit refund (if applicable) |

### Status Fields
| Field | Type | Len | Values | Description |
|-------|------|-----|--------|-------------|
| **storno** | L | 1 | .T./.F. | **⭐ CRITICAL: .T. = This is a reversal/correction** |
| **geliefert** | L | 1 | .T./.F. | Delivered (.T.) or pending (.F.) |

### Payment Fields
| Field | Type | Len | Values | Description |
|-------|------|-----|--------|-------------|
| **zahlart** | C | varies | "BAR", "UEBERWEISUNG", "STORNO", "GUTSCHRIFT", "LEERGUT_RUECK" | Payment method / transaction type |
| **wahrung** | C | 3 | "EUR" | Currency code |

### Common zahlart Values
| Value | Meaning | Context |
|-------|---------|---------|
| **BAR** | Cash payment | Normal sale |
| **UEBERWEISUNG** | Bank transfer | Normal sale |
| **STORNO** | Reversal/Cancellation | Correction line (storno=.T.) |
| **GUTSCHRIFT** | Credit note/refund | Formal credit (may also have storno=.T.) |
| **LEERGUT_RUECK** | Empty container return | Auto-generated from LEERGUT aggregation |

---

## LEERGUT Table Field Reference

### Identity Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **fakt_nr** | N | 10 | Original invoice being returned from |
| **kd_nr** | N | 10 | Customer returning |
| **re_nr** | N | 10 | Delivery receipt reference |

### Return Item Fields
| Field | Type | Len | Decimals | Description |
|-------|------|-----|----------|-------------|
| **pfandnr** | C | 8 | Container type code |
| **menge** | N | 15 | 3 | Quantity of containers returned |
| **preis** | N | 15 | 4 | Refund amount PER UNIT **[TYPICALLY NEGATIVE]** |
| **brutto** | N | 15 | 4 | Total refund = menge × preis |

### Date Fields
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **liefer** | D | 8 | Date of return |
| **rech_dat** | D | 8 | Date recorded in system |

### Description Field
| Field | Type | Len | Description |
|-------|------|-----|-------------|
| **bezeich** | C | 100 | "Leergut Ruecknahme" (empty container return) |

---

## Related Tables (Supporting)

### KUNDEN1 (Customers)
| Field | Purpose |
|-------|---------|
| **kd_nr** | Customer ID (links to FAKTURA.kd_nr) |
| **kdpfanda** | Customer deposit flag for Leergut processing |
| **firma**, **name1** | Business/contact name |
| **blz**, **kontonr** | Bank account for transfers |

### PFAND (Deposit Types)
| Field | Purpose |
|-------|---------|
| **pfandnr** | Deposit code (matches FAKTURA.pfandnr, LEERGUT.pfandnr) |
| **betrag** | Standard deposit amount |

### ZAHLUNG (Payments)
| Field | Purpose |
|-------|---------|
| Links to FAKTURA via fakt_nr |
| Tracks payment receipts |

### TSESINGNAT (TSE Audit Log)
| Field | Purpose |
|-------|---------|
| **id_vorgang** | Links to OFFPOST.fakt_nr |
| **transnr** | Transaction number |
| **sige** | Digital signature |
| **logtimes**, **logtimee** | Timestamp range |

---

## STORNO Field In-Depth

### Field Definition
```
Field Name: storno
Type: L (Logical)
Values: .T. or .F.
Location: OFFPOST table (not in FAKTURA header)
Default: .F. (normal transaction)
```

### Semantic Meaning
```
.T. (TRUE)   = This line is a REVERSAL / CORRECTION
              = The amounts are negative/reversed
              = Typically paired with:
                  zahlart = "STORNO" or "GUTSCHRIFT"
                  menge < 0 (negative quantity)
                  brutto < 0 (negative amount)
                  
.F. (FALSE)  = This is a NORMAL transaction
              = Positive amounts
              = zahlart = "BAR", "UEBERWEISUNG", etc.
```

### Example in Context
```foxpro
* Normal sale
INSERT INTO OFFPOST VALUES (..., 100, 500.00, .F., "BAR")
  menge=100, brutto=500.00, storno=.F.

* Correction on same invoice
INSERT INTO OFFPOST VALUES (..., -100, -500.00, .T., "STORNO")
  menge=-100, brutto=-500.00, storno=.T.
  -- This reverses the normal sale line above
```

### Used In Exports
When exporting to DSFinV-K (German tax format):
```
IF storno = .T.
  lnFaktor = -1  // Reverse the signs
  zahlart_export = "AVBelegstorno"
ELSE
  lnFaktor = 1   // Keep original signs
  zahlart_export = "Beleg" or "Gutschrift"
END
```

---

## Delivery Flag ("Not Yet Delivered") Usage

### FAKTURA.geliefert Field

```
Definition:
  Field: geliefert
  Type: L (Logical)
  Meaning: .F. = not delivered, .T. = delivered

Usage Pattern:
  .F. (FALSE)
    └─ Invoice created
    └─ Assigned to driver for delivery
    └─ Driver has not yet completed delivery
    └─ Query: WHERE liefer = ldDate AND geliefert = .F.

  .T. (TRUE)
    └─ Driver confirmed delivery
    └─ Customer has received goods
    └─ Next step: invoice printing & payment
```

### Combined With Other Flags
```
State Machine:

1. geliefert = .F., gedruckt = .F., abgerech = .F.
   → Invoice created, waiting for delivery

2. geliefert = .T., gedruckt = .F., abgerech = .F.
   → Delivered, invoice ready to print

3. geliefert = .T., gedruckt = .T., abgerech = .F.
   → Printed, awaiting payment

4. geliefert = .T., gedruckt = .T., abgerech = .T.
   → Complete (paid)
```

### Query Examples
```sql
-- Invoices due for delivery today
SELECT * FROM faktura 
WHERE CAST(liefer AS D) = TODAY() AND geliefert = .F.

-- Overdue deliveries
SELECT * FROM faktura 
WHERE liefer < TODAY() AND geliefert = .F.

-- Recently delivered
SELECT * FROM faktura 
WHERE geliefert = .T. AND liefer >= TODAY() - 7
```

---

## Return Container Type Codes (pfandnr Examples)

| Code | Description | Deposit Typical |
|------|-------------|-----------------|
| **FLASCHE** | Individual bottle | €0.08-0.15 |
| **KASTEN** | Bottle crate | €1.50-3.00 |
| **ZIEGLER** | Specific crate type | €2.00 |
| **EURO_K** | Euro pallet | €5.00+ |
| **MEHRWEG** | Multi-use container | Variable |

---

## VAT/Tax Fields (mwst)

```
Field Pattern: mwst, mwst_01, mwst_02
Type: N (Numeric, 15 chars, 4 decimals)

Meaning:
  FAKTURA.mwst = Total VAT across all lines
  OFFPOST.mwst = VAT for this line only

Calculation:
  For line: brutto = netto + (netto × rate%)
           mwst = brutto - netto

Common rates in Germany:
  - 19% Standard rate
  - 7% Reduced rate (some beverages)
  - 0% For certain exports

Note: Deposits (pfand) may be VAT-exempt or included
      Flagged by FAKTURA.pfandmwst
```

---

## Indices Present (from code analysis)

| Table | Index Name | Fields | Purpose |
|-------|-----------|--------|---------|
| FAKTURA | fakt_nr | fakt_nr | Primary lookup |
| FAKTURA | kd_nr | kd_nr | Customer lookup |
| FAKTURA | liefer | liefer | Delivery date range queries |
| OFFPOST | fakt_nr | fakt_nr | Link to invoice |
| OFFPOST | rech_dat | rech_dat | Date filtering |
| OFFPOST | z_nr | z_nr | Cash register reconciliation |
| LEERGUT | fakt_nr | fakt_nr | Link to original invoice |
| LEERGUT | pfandnr | pfandnr | Group by container type |
| LEERGUT | re_nr | re_nr | Receipt linking |

---

## Field Validation Rules (Inferred)

| Rule | Table.Field | Validation |
|------|-------------|-----------|
| **Not Null** | FAKTURA.fakt_nr | Must have invoice number |
| **Not Null** | FAKTURA.kd_nr | Must have customer |
| **Date Logic** | FAKTURA.liefer ≤ FAKTURA.rech_dat | Invoice after/on delivery |
| **Amount Logic** | OFFPOST.menge × OFFPOST.preis ≈ OFFPOST.brutto | Line math must balance |
| **Sign Logic** | storno = .T. → menge < 0 | Reversals must be negative |
| **Consistency** | FAKTURA.geliefert must be synced with OFFPOST.geliefert | Delivery flags must match |
| **Link Integrity** | LEERGUT.fakt_nr must exist in FAKTURA | No orphan returns |

