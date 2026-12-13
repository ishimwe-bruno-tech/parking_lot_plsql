# Dataset card: City of Austin Parking Lot Entrances and Exits

## Identification

| Property | Verified value |
|---|---|
| Dataset title | Parking Lot Entrances and Exits |
| Publisher | City of Austin |
| Source URL | <https://data.austintexas.gov/d/ij6a-fwpi> |
| Dataset identifier | `ij6a-fwpi` |
| Downloaded filename | _To record after downloading the unmodified source_ |
| Format | _Verify from downloaded file_ |
| Licence / reuse terms | _Verify on the source record before submission_ |
| Download date | _Record the actual date downloaded_ |
| File size | _Measure the downloaded file_ |
| Record count | _Count records in the downloaded file; target at least 500_ |
| Unit of observation | _Verify whether a row represents an entrance/exit event, a time interval, or another event_ |

## Intended use

Use this public dataset as the source for parking-lot activity and occupancy analysis. It is not assumed to contain vehicle plates, individual payments, attendants or tariff amounts. Those operational entities must not be falsely inferred from the source; any synthetic operational test fixtures must be identified separately from the raw source.

## Privacy

Inspect the downloaded columns for personal or identifying information. Do not publish real plates, personal names, phone numbers or identifiers. If any appear, preserve the original only where the course explicitly requires it and store a properly anonymized working copy separately; document the procedure and never overwrite the raw source.

## Quality profile

Complete these counts from the raw file before cleaning:

| Check | Count / result |
|---|---|
| Total data rows (excluding header) | _Not yet measured_ |
| Duplicate rows | _Not yet measured_ |
| Missing values by source column | _Not yet measured_ |
| Invalid / unparsable dates | _Not yet measured_ |
| Invalid numeric values | _Not yet measured_ |
| Distinct lot identifiers and variants | _Not yet measured_ |
| Other anomalies | _Describe with counts_ |

## Status

The raw file is not yet stored in this repository; the fields above are completed from the file when it is added to `data/raw/`.

## Synthetic companion dataset

A synthetic parking dataset (600 rows; plates SYN-, lots and attendants named SYNTHETIC) is published at <https://www.kaggle.com/datasets/ishimwebruno/parking-lot>. It is demonstration data, not the City of Austin source, and is kept separate from data/raw/.
