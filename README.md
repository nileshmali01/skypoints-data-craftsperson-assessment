# SkyPoints Global Airline Loyalty — Data Engineering Assessment

## Overview
End-to-end data engineering solution for SkyPoints, a global airline loyalty program processing daily member profile feeds and semi-structured partner airline mileage redemption JSON feeds at scale (billions of daily records).

## Architecture & Pipeline Flow
1. **Raw / Landing Layer (`RAW`)**: Stores unprocessed daily member records (`RAW_MEMBERS`) and raw JSON redemption payloads (`RAW_REDEMPTIONS_JSON`) for auditability and reprocessing.
2. **Staging & Standardization Layer (`STAGING`)**: Harmonizes varying source schemas across regional feeds (`AUS`, `IND`, `USA`, and pipe-delimited `|H|`/`|D|` master flat files), standardizes heterogeneous date formats, quarantines invalid records, and derives `age` and `stale_member` (`days since flight_date > 90`).
3. **Country-Specific Target Tables (`CURATED`)**: Routes members into country tables (`TABLE_INDIA`, `TABLE_USA`, `TABLE_AUS`, etc.) using the **Latest Record Wins** rule when a member moves across countries, removing stale records from previous country tables.
4. **Flattened Redemption Feed (`FACT_REDEMPTIONS`)**: Flattens nested `redemptions` JSON arrays into a queryable relational table and joins back to member profiles.

## Joining Flattened Redemptions with Country-Split Member Tables
- Create a unified view (`VW_ALL_MEMBERS`) across country target tables via `UNION ALL` (or maintain a lightweight `member_id -> country` routing lookup) and `LEFT JOIN` `FACT_REDEMPTIONS` on `member_id`.
- For high-volume workloads (billions of records), cluster tables on `member_id` and date columns (`txn_date`, `last_flight_date`) to enable partition pruning and efficient joins.

## Key Data Quality Findings
- **Invalid Date**: `AUS(Sheet1).csv` contains `2021-13-13` (invalid month `13`) for `Jonnathan`.
- **Missing / Schema Differences**: `AUS` contains `NaN` for `Date of Birth`; `USA(in).csv` omits `DOB` and uses compact numeric dates (`6152022`, `12282021`); `IND(in).csv` uses `MM/DD/YYYY` dates and includes `Individual or Corporate`.
- **Key Column Design Observation**: The sample specification marks `Member Name` as a Key Column (`Y`) and `Member ID` as `N`. Member names repeat across countries (e.g., `Mike` appears in both `AUS` and `USA`), so `member_id` is enforced as the primary key.
