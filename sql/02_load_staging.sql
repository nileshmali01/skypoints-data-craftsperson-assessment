INSERT INTO STAGING.STG_MEMBERS (
    member_id, member_name, enrollment_date, last_flight_date,
    tier_code, country, dob, age, stale_member
)
WITH cleaned AS (
    SELECT
        TRIM(member_id_raw) AS member_id,
        TRIM(member_name) AS member_name,
        COALESCE(
            TRY_TO_DATE(TRIM(enrollment_date_raw), 'YYYYMMDD'),
            TRY_TO_DATE(TRIM(enrollment_date_raw), 'YYYY-MM-DD'),
            TRY_TO_DATE(TRIM(enrollment_date_raw), 'MM/DD/YYYY'),
            TRY_TO_DATE(LPAD(TRIM(enrollment_date_raw), 8, '0'), 'MMDDYYYY')
        ) AS enrollment_date,
        COALESCE(
            TRY_TO_DATE(TRIM(last_flight_date_raw), 'YYYYMMDD'),
            TRY_TO_DATE(TRIM(last_flight_date_raw), 'YYYY-MM-DD'),
            TRY_TO_DATE(TRIM(last_flight_date_raw), 'MM/DD/YYYY'),
            TRY_TO_DATE(LPAD(TRIM(last_flight_date_raw), 8, '0'), 'MMDDYYYY')
        ) AS last_flight_date,
        UPPER(TRIM(tier_code)) AS tier_code,
        CASE UPPER(TRIM(country_raw))
            WHEN 'AU' THEN 'AUS'
            WHEN 'IN' THEN 'IND'
            WHEN 'US' THEN 'USA'
            ELSE UPPER(TRIM(country_raw))
        END AS country,
        CASE
            WHEN UPPER(TRIM(dob_raw)) IN ('NULL', '') OR dob_raw IS NULL THEN NULL
            ELSE COALESCE(
                TRY_TO_DATE(TRIM(dob_raw), 'YYYY-MM-DD'),
                TRY_TO_DATE(TRIM(dob_raw), 'MM/DD/YYYY'),
                TRY_TO_DATE(LPAD(TRIM(dob_raw), 8, '0'), 'DDMMYYYY')
            )
        END AS dob
    FROM RAW.RAW_MEMBERS
)
SELECT
    member_id,
    member_name,
    enrollment_date,
    last_flight_date,
    tier_code,
    country,
    dob,
    CASE
        WHEN dob IS NOT NULL THEN
            DATEDIFF('year', dob, CURRENT_DATE())
            - IFF(DATEADD('year', DATEDIFF('year', dob, CURRENT_DATE()), dob) > CURRENT_DATE(), 1, 0)
        ELSE NULL
    END AS age,
    CASE
        WHEN last_flight_date IS NOT NULL AND DATEDIFF('day', last_flight_date, CURRENT_DATE()) > 90
        THEN TRUE ELSE FALSE
    END AS stale_member
FROM cleaned
WHERE member_id IS NOT NULL
  AND member_name IS NOT NULL
  AND enrollment_date IS NOT NULL;
