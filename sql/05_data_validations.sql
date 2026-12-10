SELECT * FROM RAW.RAW_MEMBERS
WHERE COALESCE(TRIM(member_id_raw), '') = ''
   OR COALESCE(TRIM(member_name), '') = ''
   OR COALESCE(TRIM(enrollment_date_raw), '') = '';

SELECT * FROM RAW.RAW_MEMBERS
WHERE COALESCE(
    TRY_TO_DATE(TRIM(enrollment_date_raw), 'YYYYMMDD'),
    TRY_TO_DATE(TRIM(enrollment_date_raw), 'YYYY-MM-DD'),
    TRY_TO_DATE(TRIM(enrollment_date_raw), 'MM/DD/YYYY'),
    TRY_TO_DATE(LPAD(TRIM(enrollment_date_raw), 8, '0'), 'MMDDYYYY')
) IS NULL;

SELECT member_id, COUNT(*) AS cnt
FROM CURATED.VW_ALL_MEMBERS
GROUP BY member_id
HAVING COUNT(*) > 1;
