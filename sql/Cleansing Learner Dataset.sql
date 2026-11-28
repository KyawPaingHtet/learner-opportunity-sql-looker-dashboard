-- learner dataset
-- Creating a new table with required fields (columns) from raw data
CREATE TABLE required_learner_data AS
SELECT
	sk AS learner_id,
	assigned_cohort,
	fee,
	status,
	accept_reject_date,
	amount_to_be_paid,
	transaction_id,
	payment_status,
	modified_at,
	apply_date,
	from_where_did_you_hear_about_us,
	category,
	not_started_date,
	cohort_p2,
	cohort_p1,
	relation_id,
	reward_awarded_date,
	completion_date,
	team_code,
	withdraw_date,
	created_at,
	work_item_sk,
	how_did_you_hear_about_this_opportunity,
	dropped_out_date
FROM learner_data;

-- Understanding the data structure
SELECT * FROM required_learner_data;
SELECT * FROM opportunity_data_cleaned;
SELECT * FROM required_learner_data limit 20;

-- Checking and removing null and messy learner_id
SELECT learner_id FROM required_learner_data 
WHERE learner_id NOT LIKE '%Learner#%' OR learner_id IS NULL;

DELETE FROM required_learner_data 
WHERE learner_id NOT LIKE '%Learner#%' OR learner_id IS NULL;

-- Checking outliers from fee
SELECT fee, COUNT(*) AS occurrence_count
FROM required_learner_data
WHERE fee IS NOT NULL 
  AND TRIM(fee) != ''
  AND fee !~ '^[0-9]+(\.[0-9]+)?$'
GROUP BY fee
ORDER BY occurrence_count DESC;

-- Changing fee data type from text to numeric
ALTER TABLE required_learner_data
ALTER COLUMN fee TYPE NUMERIC 
USING NULLIF(TRIM(fee), '')::NUMERIC;

-- Removing outliers value from fee
SELECT fee FROM required_learner_data 
WHERE fee >= 20000;

DELETE FROM required_learner_data 
WHERE fee >= 20000;

-- Checking status as category
SELECT
	status,
	COUNT(*) AS total_rows
FROM required_learner_data
GROUP BY 1
ORDER BY total_rows DESC;


-- Changing accept_reject_date data type
UPDATE required_learner_data
SET accept_reject_date = 
    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN accept_reject_date IS NULL OR TRIM(accept_reject_date) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp) to Date 
        WHEN accept_reject_date LIKE '%E+%' OR accept_reject_date LIKE '%e+%'
            THEN TO_TIMESTAMP(CAST(CAST(accept_reject_date AS NUMERIC) AS BIGINT) / 1000.0)::TEXT
            
        -- 3. ISO / Text Date to extract (YYYY-MM-DD) only
        WHEN accept_reject_date LIKE '____-__-__%' 
            THEN LEFT(TRIM(accept_reject_date), 10)
            
        ELSE NULL
    END;

SELECT accept_reject_date FROM required_learner_data;
SELECT accept_reject_date FROM required_learner_data WHERE accept_reject_date IS NULL;

--removing time extracted from scientific notation
UPDATE required_learner_data
SET accept_reject_date = LEFT(TRIM(accept_reject_date), 10)
WHERE accept_reject_date LIKE '____-__-__%';

-- Changing accept_reject_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN accept_reject_date TYPE DATE 
USING NULLIF(TRIM(accept_reject_date), '')::DATE;

-- Checking outliers from amount_to_be_paid
SELECT amount_to_be_paid, COUNT(*) AS occurrence_count
FROM required_learner_data
WHERE amount_to_be_paid IS NOT NULL 
  AND TRIM(amount_to_be_paid) != ''
  AND amount_to_be_paid !~ '^[0-9]+(\.[0-9]+)?$'
GROUP BY amount_to_be_paid
ORDER BY occurrence_count DESC;

DELETE FROM required_learner_data 
WHERE amount_to_be_paid LIKE '%E%';

-- Changing amount_to_be_paid data type from text to numeric
ALTER TABLE required_learner_data
ALTER COLUMN amount_to_be_paid TYPE NUMERIC 
USING NULLIF(TRIM(amount_to_be_paid), '')::NUMERIC;

-- Removing outliers value from amount_to_be_paid
SELECT amount_to_be_paid FROM required_learner_data 
WHERE amount_to_be_paid >= 5000;

DELETE FROM required_learner_data 
WHERE amount_to_be_paid >= 10000;


-- Checking outliers from transaction_id
SELECT transaction_id, COUNT(*) AS occurrence_count
FROM required_learner_data
WHERE transaction_id IS NOT NULL AND transaction_id NOT LIKE 'pi%' 
GROUP BY transaction_id
ORDER BY occurrence_count DESC;

SELECT * FROM required_learner_data 
WHERE transaction_id IS NULL OR transaction_id LIKE 'pi%';

SELECT * FROM required_learner_data 
WHERE transaction_id IS NOT NULL AND transaction_id NOT LIKE 'pi%';

DELETE FROM required_learner_data 
WHERE transaction_id IS NOT NULL AND transaction_id NOT LIKE 'pi%';

-- Checking payment_status by category
SELECT payment_status, count(*) AS category_count 
FROM required_learner_data
GROUP BY 1
ORDER BY category_count DESC;

--Checking modified_at data type
SELECT 
    modified_at AS raw_data,
    CASE 
        WHEN modified_at IS NULL OR TRIM(modified_at) = '' THEN NULL
        -- change long number (Epoch Timestamp) to Date format 
        ELSE TO_CHAR(TO_TIMESTAMP(CAST(modified_at AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
    END AS cleaned_date
FROM required_learner_data;

-- Changing modified_at data type
UPDATE required_learner_data
SET modified_at = 
    CASE 
        WHEN modified_at IS NULL OR TRIM(modified_at) = '' THEN NULL
        ELSE TO_CHAR(TO_TIMESTAMP(CAST(modified_at AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
    END;

SELECT modified_at FROM required_learner_data;
SELECT modified_at FROM required_learner_data WHERE modified_at IS NOT NULL;

-- Changing accept_reject_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN modified_at TYPE DATE 
USING NULLIF(TRIM(modified_at), '')::DATE;



--Checking apply_date data type
SELECT apply_date AS raw_data FROM required_learner_data WHERE apply_date LIKE '%E%' OR apply_date LIKE '%e%' ;

SELECT apply_date AS raw_data 
FROM required_learner_data 
WHERE apply_date LIKE '____-__-__%' OR apply_date IS NULL;

-- Changing apply_date data type
UPDATE required_learner_data
SET apply_date = 
    CASE 
        WHEN apply_date IS NULL OR TRIM(apply_date) = '' THEN NULL
        ELSE LEFT(TRIM(apply_date), 10)
    END; 

-- Changing apply_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN apply_date TYPE DATE 
USING NULLIF(TRIM(apply_date), '')::DATE;

-- Checking from_where_did_you_hear_about_us 
SELECT from_where_did_you_hear_about_us FROM required_learner_data WHERE from_where_did_you_hear_about_us IS NOT NULL;

--Checking category
SELECT
	category,
	COUNT(*) AS total_rows
FROM required_learner_data
GROUP BY 1
ORDER BY total_rows DESC;

--Checking not_started_date data type
SELECT not_started_date AS raw_data FROM required_learner_data WHERE not_started_date LIKE '%E%' OR not_started_date LIKE '%e%' OR not_started_date IS NOT NULL;
SELECT not_started_date AS raw_data FROM required_learner_data WHERE not_started_date LIKE '____-__-__%';

-- Changing not_started_date data type
UPDATE required_learner_data
SET not_started_date = 
    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN not_started_date IS NULL OR TRIM(not_started_date) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp with E+) to Date 
        WHEN not_started_date LIKE '%E+%' OR not_started_date LIKE '%e+%'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(CAST(not_started_date AS NUMERIC) AS BIGINT) / 1000.0), 'YYYY-MM-DD')
            
        -- 3. Long Integer / Epoch Timestamp to Date 
        WHEN not_started_date ~ '^[0-9]+(\.[0-9]+)?$'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(not_started_date AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
            
        -- 4.  ISO / Text Date  (e.g.: YYYY-MM-DD) to  catch first 10 character
        WHEN not_started_date LIKE '____-__-__%' 
            THEN LEFT(TRIM(not_started_date), 10)
            
        ELSE NULL
    END;

-- Changing not_started_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN not_started_date TYPE DATE 
USING NULLIF(TRIM(not_started_date), '')::DATE;

SELECT not_started_date FROM required_learner_data WHERE not_started_date IS NOT NULL;

--Checking reward_awarded_date data type
SELECT reward_awarded_date AS raw_data FROM required_learner_data WHERE reward_awarded_date LIKE '%E%' OR reward_awarded_date LIKE '%e%' ;
SELECT reward_awarded_date AS raw_data FROM required_learner_data WHERE reward_awarded_date ~ '^[0-9]+(\.[0-9]+)?$';
SELECT reward_awarded_date AS raw_data FROM required_learner_data WHERE reward_awarded_date IS NOT NULL;

SELECT reward_awarded_date AS raw_data 
FROM required_learner_data 
WHERE reward_awarded_date LIKE '____-__-__%' OR reward_awarded_date IS NULL;

-- Changing reward_awarded_date data type
UPDATE required_learner_data
SET reward_awarded_date =

    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN reward_awarded_date IS NULL OR TRIM(reward_awarded_date) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp with E+) to Date 
        WHEN reward_awarded_date LIKE '%E+%' OR reward_awarded_date LIKE '%e+%'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(CAST(reward_awarded_date AS NUMERIC) AS BIGINT) / 1000.0), 'YYYY-MM-DD')
            
        -- 3. Long Integer / Epoch Timestamp to Date 
        WHEN reward_awarded_date ~ '^[0-9]+(\.[0-9]+)?$'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(reward_awarded_date AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
            
            
        ELSE NULL
    END; 

-- Changing reward_awarded_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN reward_awarded_date TYPE DATE 
USING NULLIF(TRIM(reward_awarded_date), '')::DATE;

--Checking completion_date data type
SELECT completion_date AS raw_data FROM required_learner_data WHERE completion_date LIKE '%E%' OR completion_date LIKE '%e%' ;
SELECT completion_date AS raw_data FROM required_learner_data WHERE completion_date ~ '^[0-9]+(\.[0-9]+)?$';
SELECT completion_date AS raw_data FROM required_learner_data WHERE completion_date IS NOT NULL;

SELECT completion_date AS raw_data 
FROM required_learner_data 
WHERE completion_date LIKE '____-__-__%' OR completion_date IS NULL;

-- Changing completion_date data type
UPDATE required_learner_data
SET completion_date =

    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN completion_date IS NULL OR TRIM(completion_date) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp with E+) to Date 
        WHEN completion_date LIKE '%E+%' OR completion_date LIKE '%e+%'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(CAST(completion_date AS NUMERIC) AS BIGINT) / 1000.0), 'YYYY-MM-DD')
            
        -- 3. Long Integer / Epoch Timestamp to Date 
        WHEN completion_date ~ '^[0-9]+(\.[0-9]+)?$'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(completion_date AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
            
            
        ELSE NULL
    END; 

-- Changing completion_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN completion_date TYPE DATE 
USING NULLIF(TRIM(completion_date), '')::DATE;

--Checking withdraw_date data type
SELECT withdraw_date AS raw_data FROM required_learner_data WHERE withdraw_date LIKE '%E%' OR withdraw_date LIKE '%e%' ;
SELECT withdraw_date AS raw_data FROM required_learner_data WHERE withdraw_date ~ '^[0-9]+(\.[0-9]+)?$';
SELECT withdraw_date AS raw_data FROM required_learner_data WHERE withdraw_date IS NOT NULL;

SELECT withdraw_date AS raw_data 
FROM required_learner_data 
WHERE withdraw_date LIKE '____-__-__%' OR withdraw_date IS NULL;

-- Changing completion_date data type
UPDATE required_learner_data
SET withdraw_date =

    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN withdraw_date IS NULL OR TRIM(withdraw_date) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp with E+) to Date 
        WHEN withdraw_date LIKE '%E+%' OR withdraw_date LIKE '%e+%'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(CAST(withdraw_date AS NUMERIC) AS BIGINT) / 1000.0), 'YYYY-MM-DD')
            
        -- 3. Long Integer / Epoch Timestamp to Date 
        WHEN withdraw_date ~ '^[0-9]+(\.[0-9]+)?$'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(withdraw_date AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
            
            
        ELSE NULL
    END; 

-- Changing completion_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN withdraw_date TYPE DATE 
USING NULLIF(TRIM(withdraw_date), '')::DATE;

--Checking created_at data type
SELECT created_at AS raw_data FROM required_learner_data WHERE created_at LIKE '%E%' OR created_at LIKE '%e%' ;
SELECT created_at AS raw_data FROM required_learner_data WHERE created_at ~ '^[0-9]+(\.[0-9]+)?$';
SELECT created_at AS raw_data FROM required_learner_data WHERE created_at IS NOT NULL;

SELECT created_at AS raw_data 
FROM required_learner_data 
WHERE created_at LIKE '____-__-__%' OR created_at IS NULL;

-- Changing completion_date data type
UPDATE required_learner_data
SET created_at =

    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN created_at IS NULL OR TRIM(created_at) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp with E+) to Date 
        WHEN created_at LIKE '%E+%' OR created_at LIKE '%e+%'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(CAST(created_at AS NUMERIC) AS BIGINT) / 1000.0), 'YYYY-MM-DD')
            
        -- 3. Long Integer / Epoch Timestamp to Date 
        WHEN created_at ~ '^[0-9]+(\.[0-9]+)?$'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(created_at AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
            
            
        ELSE NULL
    END; 

-- Changing completion_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN created_at TYPE DATE 
USING NULLIF(TRIM(created_at), '')::DATE;

-- Checking messy reason from how_did_you_hear_about_this_opportunity 
SELECT
	how_did_you_hear_about_this_opportunity,
	COUNT(*) AS total_rows
FROM required_learner_data
GROUP BY 1
ORDER BY total_rows DESC;

--Checking dropped_out_date data type
SELECT dropped_out_date AS raw_data FROM required_learner_data WHERE dropped_out_date LIKE '%E%' OR dropped_out_date LIKE '%e%';
SELECT dropped_out_date AS raw_data FROM required_learner_data WHERE dropped_out_date ~ '^[0-9]+(\.[0-9]+)?$';
SELECT dropped_out_date AS raw_data FROM required_learner_data WHERE dropped_out_date LIKE '%storage%';
SELECT dropped_out_date AS raw_data FROM required_learner_data WHERE dropped_out_date IS NULL;

SELECT dropped_out_date AS raw_data 
FROM required_learner_data 
WHERE dropped_out_date LIKE '____-__-__%' OR dropped_out_date IS NOT NULL;

-- Changing one line of storage... to Null from dropped_out_date
UPDATE required_learner_data
SET dropped_out_date = NULL where dropped_out_date LIKE '%storage%'; 

-- Changing dropped_out_date data type
UPDATE required_learner_data
SET dropped_out_date =

    CASE 
        -- 1. Blank or NULL to NULL 
        WHEN dropped_out_date IS NULL OR TRIM(dropped_out_date) = '' THEN NULL
        
        -- 2. Scientific Notation (Epoch timestamp with E+) to Date 
        WHEN dropped_out_date LIKE '%E+%' OR dropped_out_date LIKE '%e+%'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(CAST(dropped_out_date AS NUMERIC) AS BIGINT) / 1000.0), 'YYYY-MM-DD')
            
        -- 3. Long Integer / Epoch Timestamp to Date 
        WHEN dropped_out_date ~ '^[0-9]+(\.[0-9]+)?$'
            THEN TO_CHAR(TO_TIMESTAMP(CAST(dropped_out_date AS NUMERIC) / 1000.0), 'YYYY-MM-DD')
            
            
        ELSE NULL
    END; 

-- Changing dropped_out_date's data type from text to date
ALTER TABLE required_learner_data
ALTER COLUMN dropped_out_date TYPE DATE 
USING NULLIF(TRIM(dropped_out_date), '')::DATE;

-- Checking null values in a field(column)
SELECT 
    COUNT(*) AS total_rows,
    COUNT(status) AS non_null_count,
    (COUNT(*) - COUNT(assigned_cohort)) AS exact_null_count
FROM learner_data;


--

-- Checking records without work_item code
SELECT work_item_sk
FROM required_learner_data
WHERE work_item_sk IS NULL OR TRIM(work_item_sk) = '';

SELECT DISTINCT work_item_sk
FROM required_learner_data
WHERE work_item_sk IS NOT NULL
  AND work_item_sk NOT LIKE 'WorkItem#%';

SELECT DISTINCT work_item_sk
FROM required_learner_data
WHERE work_item_sk ILIKE '%hash%' 
   OR work_item_sk ILIKE '%url%' 
   OR work_item_sk ILIKE '%Brooks%';

SELECT DISTINCT work_item_sk
FROM required_learner_data
WHERE  work_item_sk  LIKE 'WorkItem#%';

-- Changing messy records from work_item_sk to NULL
UPDATE required_learner_data
SET work_item_sk = NULL
WHERE work_item_sk ILIKE '%hash%' 
   OR work_item_sk ILIKE '%url%' 
   OR work_item_sk ILIKE '%Brooks%';

SELECT * FROM required_learner_data; 

-- Checking status with category
SELECT
	status,
	COUNT(*) AS total_rows
FROM required_learner_data
GROUP BY 1
ORDER BY total_rows DESC;

SELECT DISTINCT status
FROM required_learner_data
WHERE status IS NOT NULL
  AND TRIM(status) <> ''
  AND TRIM(status) !~ '^[0-9]+(\.[0-9]+)?$';

-- Changing data type of status from text to integer
ALTER TABLE required_learner_data
ALTER COLUMN status TYPE INTEGER
USING NULLIF(TRIM(status), '')::NUMERIC::INTEGER;


-- Adding status_mapping column
ALTER TABLE required_learner_data
ADD COLUMN status_mapping VARCHAR(50);

-- Adding status_mapping data
UPDATE required_learner_data
SET status_mapping = CASE
    	WHEN status = 1010 THEN 'Applied'
		WHEN status = 1011 THEN 'Send'
		WHEN status = 1020 THEN 'Accepted'
		WHEN status = 1030 THEN 'Rejected'
		WHEN status = 1040 THEN 'Waitlisted'
		WHEN status = 1050 THEN 'Dropped'
		WHEN status = 1055 THEN 'Not Started'
		WHEN status = 1060 THEN 'Paid'
		WHEN status = 1070 THEN 'Team Allocated'
		WHEN status = 1090 THEN 'Insufficient Payment'
		WHEN status = 1100 THEN 'Complete'
		WHEN status = 1080 THEN 'Started'
		WHEN status = 1110 THEN 'Withdraw'
		WHEN status = 1120 THEN 'Rewards'
	ELSE 'Unknown'
END;

-- Checking the result
SELECT status, status_mapping, COUNT(*) AS total_rows
FROM required_learner_data
GROUP BY status, status_mapping
ORDER BY status;

SELECT status_mapping FROM required_learner_data WHERE status_mapping = 'Unknown'; 