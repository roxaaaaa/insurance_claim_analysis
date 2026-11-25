CREATE TABLE fremtpl2_freq AS
SELECT * FROM 'hf://datasets/mabilton/fremtpl2/freMTPL2freq.csv';

CREATE TABLE fremtpl2_sev AS
SELECT * FROM 'hf://datasets/mabilton/fremtpl2/freMTPL2sev.csv';


SELECT * FROM fremtpl2_freq 
LIMIT 10;

SELECT * FROM fremtpl2_sev 
LIMIT 10;


SELECT COUNT(*) AS total_rows, -- 26 639 
COUNT(DISTINCT(IDpol)) AS numb_policies_with_claims, -- 24 950
ROUND(SUM(ClaimAmount), 2) AS total_amount, -- 60 697 930.68
ROUND(AVG(ClaimAmount), 2) AS average_amount -- 2 278.54
FROM fremtpl2_sev; 

SELECT COUNT(IDpol) AS total_policies, -- 678 013
ROUND(SUM(Exposure), 2) AS total_exposure, -- 358 499.45
SUM(ClaimNb)  AS total_claims, -- 36 102
ROUND(SUM(ClaimNb)/SUM(Exposure),2) AS claim_frequency -- 0.1
FROM fremtpl2_freq; 

--- data inconcistencies ---

SELECT COUNT(*) AS num_of_policies_with_exposure_over_1 FROM fremtpl2_freq
WHERE Exposure>1; -- 1224

DROP TABLE IF EXISTS fremtpl2_joined;

CREATE TABLE fremtpl2_joined AS 
SELECT f.IDpol, COALESCE(c.claim_amount,0) AS claim_amount, COALESCE(c.claim_rows,0) AS claim_rows,
 	f.ClaimNb, f.Exposure, f.VehPower, f.VehAge, f.DrivAge,
    f.BonusMalus, f.VehBrand, f.VehGas, f.Area, f.Density, f.Region
    FROM fremtpl2_freq f
LEFT JOIN (SELECT IDpol, 
			 SUM(ClaimAmount) AS claim_amount, 
			 COUNT(*) AS claim_rows
		   FROM fremtpl2_sev
		   GROUP BY IDpol
		   ) c ON c.IDpol = f.IDpol;

SELECT * FROM fremtpl2_joined
LIMIT 10;
SELECT COUNT(*)                    AS rows_total,       -- 678,013
       ROUND(SUM(Exposure), 2)     AS total_exposure,   -- 358,499.45
       SUM(claim_rows)    AS numb_claim_rows,   -- 26,444
       SUM(ClaimNb)      AS claim_nb,      -- 36102
       ROUND(SUM(claim_amount),2) AS total_claim_amount  --59 909 216.5
FROM fremtpl2_joined;

SELECT COUNT(*) AS numb_orphan_claim_rows, -- 195
		ROUND(SUM(ClaimAmount),2) AS total_orphan_claim_amount -- 788 714.18
FROM fremtpl2_sev s
LEFT JOIN fremtpl2_freq f on f.IDpol = s.IDpol
WHERE f.IDpol IS NULL; 


SELECT CASE WHEN ClaimNb > claim_rows THEN 1,
			WHEN ClaimNb = claim_rows THEN 2, 
			ELSE 3 END AS 
FROM fremtpl2_joined

WITH fremtpl2_joined AS (
    SELECT
    IDpol, claim_rows,  ClaimNb,
        CASE
            WHEN ClaimNb > claim_rows THEN '1'
            WHEN ClaimNb = claim_rows THEN '2'
            ELSE '3'
        END AS claims_numb_diff
    FROM fremtpl2_joined
)
SELECT
    COUNT(IDpol), ANY_VALUE(claim_rows ) , ANY_VALUE(ClaimNb )
FROM fremtpl2_joined
GROUP BY claims_numb_diff;
-- 9 117 polcicies - claim counted but no record
-- no NULL , no more records than claims categories presented
 --- WRONG LOGIC BC  1. claims whose policy is not in the policy list were dropped -  solution use COALESCE() 
--- 2. extra rows bc some policies have a few claims  - solution sum (their claim amount)

/*CREATE TABLE fremtpl2_joined AS
SELECT  f.IDpol,s.ClaimAmount ,f.ClaimNb, f.Exposure, f.VehPower,
		f.VehAge, f.DrivAge, f.BonusMalus , f.VehBrand, f.VehGas, f.Area,
		f.Density, f.Region
FROM fremtpl2_freq f
LEFT JOIN fremtpl2_sev s ON f.IDpol = s.IDpol;

SELECT COUNT(*) AS number_of_rows_joined_table
FROM fremtpl2_joined; --- 679 513

SELECT COUNT(*) AS absent_value
FROM fremtpl2_joined
WHERE ClaimAmount IS NULL; --- 653 069*/


