# Logical normalization notes

## Source limitation

The following is the target logical design of the operational schema; the staging table keeps the source record as text until its fields are mapped.

## UNF → 1NF → 2NF → 3NF

### UNF

A parking activity export may contain lot identity and repeated observations, or a list of entry and exit values in one record. The unnormalized form below follows that shape.

### 1NF

Represent one atomic parking event or session per row and ensure every cell contains one value. A repeating set of event values is separated into child event/session rows. This removes the repeating group.

### 2NF

Use a single-column surrogate identifier for each independently stored entity/event. Lot name/location/capacity depend on `lot_id`, tariff attributes depend on `rate_id`/vehicle type, and event timestamps and lot association depend on the session identifier. This avoids attributes that depend on only part of a composite key.

### 3NF

Store lot attributes in `PARKING_LOTS`, vehicle attributes in `VEHICLES`, rate attributes in `RATES`, attendant attributes in `ATTENDANTS`, visit timestamps/status/fee in `PARKING_SESSIONS`, payment facts in `PAYMENTS`, scheduled notices in `ALERTS`, and change events in `AUDIT_LOG`. A session references a vehicle rather than repeating plate, vehicle type and owner phone; vehicle type references a rate record. This removes transitive dependencies from session/payment rows.

`HOLIDAYS` is a separate reference table because holiday dates and names are managed independently of parking transactions. `STG_AUSTIN_RAW` is a temporary landing area and is not part of the normalized operational model.

## Source-to-target mapping

Complete this table against the real CSV schema and preserve all raw values in the original file.

| Raw field | Target table.column | Conversion / cleaning | Dropped? Why? |
|---|---|---|---|
| Source field mapping is recorded when the source file is loaded | | | |

## Demonstration rows

Sample source rows are added once the source file is loaded.

