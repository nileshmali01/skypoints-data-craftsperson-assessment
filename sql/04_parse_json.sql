MERGE INTO CURATED.FACT_REDEMPTIONS tgt
USING (
    SELECT
        f.value:txn_id::STRING AS txn_id,
        COALESCE(r.payload:"member id", r.payload:"member_id")::STRING AS member_id,
        TRY_TO_DATE(r.payload:feed_date::STRING, 'YYYYMMDD') AS feed_date,
        TRY_TO_DATE(f.value:txn_date::STRING, 'YYYYMMDD') AS txn_date,
        f.value:partner::STRING AS partner,
        f.value:miles_redeemed::NUMBER(18,2) AS miles_redeemed,
        f.value:status::STRING AS status
    FROM RAW.RAW_REDEMPTIONS_JSON r,
    LATERAL FLATTEN(input => r.payload:redemptions) f
    QUALIFY ROW_NUMBER() OVER (PARTITION BY txn_id ORDER BY r.ingested_at DESC) = 1
) src
ON tgt.txn_id = src.txn_id
WHEN MATCHED THEN UPDATE SET tgt.status = src.status, tgt.miles_redeemed = src.miles_redeemed
WHEN NOT MATCHED THEN INSERT (txn_id, member_id, feed_date, txn_date, partner, miles_redeemed, status)
VALUES (src.txn_id, src.member_id, src.feed_date, src.txn_date, src.partner, src.miles_redeemed, src.status);

CREATE OR REPLACE VIEW CURATED.VW_ALL_MEMBERS AS
SELECT * FROM CURATED.TABLE_INDIA
UNION ALL
SELECT * FROM CURATED.TABLE_USA
UNION ALL
SELECT * FROM CURATED.TABLE_AUS;

SELECT r.*, m.member_name, m.country, m.tier_code
FROM CURATED.FACT_REDEMPTIONS r
LEFT JOIN CURATED.VW_ALL_MEMBERS m
    ON r.member_id = m.member_id;
