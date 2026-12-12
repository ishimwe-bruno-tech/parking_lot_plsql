# Logical normalization notes

## Source limitation

The source record and its columns have not yet been downloaded or verified. The official portal returned HTTP 403 from the implementation environment. Therefore the following is the target logical design, not a claim that the Austin source contains each operational field. Add 3–5 genuine source rows and the exact source-field mapping after obtaining the unchanged source file.

## UNF → 1NF → 2NF → 3NF

### UNF

A parking activity export may contain lot identity and repeated observations or a list of entry/exit values in one record. At this stage the source layout must be shown from the actual downloaded file; do not invent sample rows.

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
| _Map from the downloaded source_ | | | |

## Demonstration rows

Insert 3–5 rows copied from the downloaded source in each normalization stage, redact any identifying data, and label transformations. Do not populate this section with fabricated source examples.

