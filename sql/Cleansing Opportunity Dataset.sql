-- Cleansing the raw Opportunity Dataset

-- Understanding the structure of the dataset
SELECT COUNT(*) FROM opportunity_data;
SELECT * FROM opportunity_data limit 20;

SELECT * FROM opportunity_data_cleaned limit 20;
SELECT * FROM opportunity_data_cleaned;


-- Selecting and creating a new table for required columns(fields) from the raw dataset
CREATE TABLE  opportunity_data_cleaned AS
SELECT 
	opportunity_id,
-- Badge
    SUBSTRING(Badge FROM 'sk:([^,}]+)') AS badge_sk,
    SUBSTRING(Badge FROM 'relation_id[\\:]+([A-Za-z0-9]+)') AS badge_relation_id,
	category,
	code,
-- Cohort
    SUBSTRING(cohort FROM 'sk:([^,}]+)') AS cohort_sk,
    SUBSTRING(cohort FROM 'relation_id[\\:]+([A-Za-z0-9]+)') AS cohort_relation_id,
-- created_at
	CASE 
        -- Blank or NULL to NULL
        WHEN created_at IS NULL OR TRIM(created_at) = '' THEN NULL
		 -- Scientific Notation (e.g. "1.69709E+12") -> Numeric -> Timestamp/Date
        WHEN created_at LIKE '%E+%' OR created_at LIKE '%e+%'
            THEN TO_TIMESTAMP(CAST(CAST(created_at AS NUMERIC) AS BIGINT) / 1000.0)::DATE
		ELSE NULL
    END AS created_at,
	currency_type,
	dropout_transaction,
	duration,
	duration_type,
-- eligibility
    SUBSTRING(eligibility FROM 'sk:([^,}]+)') AS eligibility_sk,
    SUBSTRING(eligibility FROM 'relation_id[\\:]+([A-Za-z0-9]+)') AS eligibility_relation_id,
	fee,
	image_link,
	is_archived,
	is_auto_approve,
-- last_date_to_apply
	CASE 
        -- Blank or NULL to NULL
        WHEN last_date_to_apply IS NULL OR TRIM(last_date_to_apply) = '' THEN NULL
		 -- Scientific Notation (e.g. "1.69709E+12") -> Numeric -> Timestamp/Date
        WHEN last_date_to_apply LIKE '%E+%' OR last_date_to_apply LIKE '%e+%'
            THEN TO_TIMESTAMP(CAST(CAST(last_date_to_apply AS NUMERIC) AS BIGINT) / 1000.0)::DATE
		ELSE NULL
    END AS last_date_to_apply,
	location,
	microscholarship,
-- modified_at
	CASE 
        -- Blank or NULL to NULL
        WHEN modified_at IS NULL OR TRIM(modified_at) = '' THEN NULL
		 -- Scientific Notation (e.g. "1.69709E+12") -> Numeric -> Timestamp/Date
        WHEN modified_at LIKE '%E+%' OR modified_at LIKE '%e+%'
            THEN TO_TIMESTAMP(CAST(CAST(modified_at AS NUMERIC) AS BIGINT) / 1000.0)::DATE
		ELSE NULL
    END AS modified_at,
	name,
	not_started_transaction,
-- reward
    SUBSTRING(reward FROM 'sk:([^,}]+)') AS reward_sk,
    SUBSTRING(reward FROM 'relation_id[\\:]+([A-Za-z0-9]+)') AS reward_relation_id
FROM opportunity_data;

-- Checking messy data records
SELECT
	opportunity_id
FROM opportunity_data_cleaned
WHERE opportunity_id NOT LIKE '%Oppo%';

-- Removing messy data records
DELETE FROM opportunity_data_cleaned
WHERE opportunity_id NOT LIKE '%Oppo%';

-- Checking NULL values without using WHERE Clause
SELECT 
    COUNT(*) AS total_rows,
    COUNT(badge_sk) AS non_null_count,
    (COUNT(*) - COUNT(badge_sk)) AS exact_null_count
FROM opportunity_data_cleaned;

-- Checking null currency_type
SELECT 
    COUNT(*) AS total_rows,
    COUNT(currency_type) AS non_null_count,
    (COUNT(*) - COUNT(currency_type)) AS exact_null_count
FROM opportunity_data_cleaned;

-- for currency NULL isn't actual null but text "NULL"
SELECT currency_type FROM opportunity_data_cleaned WHERE currency_type LIKE '%NULL%';

-- Adding dropout_relation_id field for 10 dropout transaction records
ALTER TABLE opportunity_data_cleaned 
ADD COLUMN IF NOT EXISTS dropout_transaction_relation_id VARCHAR(50);
-- updating relation_id by extracting JSON format from dropout_transaction 
UPDATE opportunity_data_cleaned
SET dropout_transaction_relation_id = SUBSTRING(dropout_transaction FROM 'relation_id["\\]*[:=]["\\]*([A-Za-z0-9_]+)')
WHERE dropout_transaction LIKE '%relation_id%';
-- rechecking the result
SELECT dropout_transaction, dropout_transaction_relation_id
FROM opportunity_data_cleaned
WHERE dropout_transaction  LIKE '%relation_id%';

-- Making consistent duration_type (e.g. da,days,day)
SELECT duration_type, count(*) AS type_count 
FROM opportunity_data_cleaned
GROUP BY 1
ORDER BY type_count DESC;

UPDATE opportunity_data_cleaned SET duration_type = 'days' WHERE duration_type LIKE '%da%';

UPDATE opportunity_data_cleaned SET duration_type = 'weeks' WHERE duration_type LIKE '%week%';

UPDATE opportunity_data_cleaned SET duration_type = 'months' WHERE duration_type LIKE '%month%';

UPDATE opportunity_data_cleaned SET duration_type = 'years' WHERE duration_type LIKE '%year%';

UPDATE opportunity_data_cleaned SET duration_type = 'hours' WHERE duration_type LIKE '%hour%';

UPDATE opportunity_data_cleaned SET duration_type = 'minutes' WHERE duration_type LIKE '%minute%';

-- Changing data type for numerical values
ALTER TABLE opportunity_data_cleaned
ALTER COLUMN duration TYPE INTEGER 
USING NULLIF(TRIM(duration), '')::INTEGER;

-- Removing outliers 20000, 65000, 200000 and scientic num for one records per each num
SELECT fee FROM opportunity_data_cleaned WHERE fee LIKE '%E%';
DELETE FROM opportunity_data_cleaned WHERE fee LIKE '%E%';

ALTER TABLE opportunity_data_cleaned
ALTER COLUMN fee TYPE INTEGER 
USING NULLIF(TRIM(fee), '')::INTEGER;

SELECT fee FROM opportunity_data_cleaned WHERE fee >=20000;
DELETE FROM opportunity_data_cleaned WHERE fee >=20000;


-- Removing outliers for microscholarship
SELECT microscholarship FROM opportunity_data_cleaned WHERE microscholarship LIKE '%E%';
DELETE FROM opportunity_data_cleaned WHERE microscholarship LIKE '%E%';

ALTER TABLE opportunity_data_cleaned
ALTER COLUMN microscholarship TYPE INTEGER 
USING NULLIF(TRIM(microscholarship), '')::INTEGER;

SELECT microscholarship FROM opportunity_data_cleaned 
WHERE microscholarship >3000
ORDER BY microscholarship DESC;

SELECT microscholarship FROM opportunity_data_cleaned 
WHERE microscholarship IS NULL;

UPDATE opportunity_data_cleaned 
SET microscholarship = NULL 
WHERE microscholarship > 3000;