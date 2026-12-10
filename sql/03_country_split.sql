CREATE OR REPLACE TEMPORARY TABLE STAGING.LATEST_MEMBERS AS
SELECT *
FROM STAGING.STG_MEMBERS
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY member_id
    ORDER BY COALESCE(last_flight_date, enrollment_date) DESC, enrollment_date DESC, updated_at DESC
) = 1;

DELETE FROM CURATED.TABLE_INDIA t USING STAGING.LATEST_MEMBERS s WHERE t.member_id = s.member_id AND s.country <> 'IND';
DELETE FROM CURATED.TABLE_USA   t USING STAGING.LATEST_MEMBERS s WHERE t.member_id = s.member_id AND s.country <> 'USA';
DELETE FROM CURATED.TABLE_AUS   t USING STAGING.LATEST_MEMBERS s WHERE t.member_id = s.member_id AND s.country <> 'AUS';

MERGE INTO CURATED.TABLE_INDIA tgt
USING (SELECT * FROM STAGING.LATEST_MEMBERS WHERE country = 'IND') src
ON tgt.member_id = src.member_id
WHEN MATCHED THEN UPDATE SET tgt.member_name = src.member_name, tgt.enrollment_date = src.enrollment_date, tgt.last_flight_date = src.last_flight_date, tgt.tier_code = src.tier_code, tgt.dob = src.dob, tgt.age = src.age, tgt.stale_member = src.stale_member, tgt.updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (member_id, member_name, enrollment_date, last_flight_date, tier_code, country, dob, age, stale_member)
VALUES (src.member_id, src.member_name, src.enrollment_date, src.last_flight_date, src.tier_code, src.country, src.dob, src.age, src.stale_member);

MERGE INTO CURATED.TABLE_USA tgt
USING (SELECT * FROM STAGING.LATEST_MEMBERS WHERE country = 'USA') src
ON tgt.member_id = src.member_id
WHEN MATCHED THEN UPDATE SET tgt.member_name = src.member_name, tgt.enrollment_date = src.enrollment_date, tgt.last_flight_date = src.last_flight_date, tgt.tier_code = src.tier_code, tgt.dob = src.dob, tgt.age = src.age, tgt.stale_member = src.stale_member, tgt.updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (member_id, member_name, enrollment_date, last_flight_date, tier_code, country, dob, age, stale_member)
VALUES (src.member_id, src.member_name, src.enrollment_date, src.last_flight_date, src.tier_code, src.country, src.dob, src.age, src.stale_member);

MERGE INTO CURATED.TABLE_AUS tgt
USING (SELECT * FROM STAGING.LATEST_MEMBERS WHERE country = 'AUS') src
ON tgt.member_id = src.member_id
WHEN MATCHED THEN UPDATE SET tgt.member_name = src.member_name, tgt.enrollment_date = src.enrollment_date, tgt.last_flight_date = src.last_flight_date, tgt.tier_code = src.tier_code, tgt.dob = src.dob, tgt.age = src.age, tgt.stale_member = src.stale_member, tgt.updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (member_id, member_name, enrollment_date, last_flight_date, tier_code, country, dob, age, stale_member)
VALUES (src.member_id, src.member_name, src.enrollment_date, src.last_flight_date, src.tier_code, src.country, src.dob, src.age, src.stale_member);
