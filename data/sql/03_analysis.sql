-- Q1: How are admissions distributed by type, and how long do they last?
-- Skills: GROUP BY, window function (share of total), date arithmetic
SELECT admission_type,
       COUNT(*) AS admissions,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total,
       ROUND(AVG(EXTRACT(EPOCH FROM (dischtime - admittime)) / 86400)::numeric, 1) AS avg_los_days
FROM hosp.admissions
GROUP BY admission_type
ORDER BY admissions DESC;

-- Q2: What are the 10 most common principal diagnoses?
-- Skills: JOIN on a composite key, filtering, ranking
-- (seq_num = 1 is the primary diagnosis of each stay)
SELECT d.icd_version, d.icd_code, dd.long_title, COUNT(*) AS n
FROM hosp.diagnoses_icd d
JOIN hosp.d_icd_diagnoses dd
  ON dd.icd_code = d.icd_code AND dd.icd_version = d.icd_version
WHERE d.seq_num = 1
GROUP BY d.icd_version, d.icd_code, dd.long_title
ORDER BY n DESC, d.icd_code
LIMIT 10;

-- Q3: How does in-hospital mortality vary by age group?
-- Skills: CASE, JOIN, aggregation with ratios
-- Caveat: anchor_age is the age in the patient's anchor year, not at admission
SELECT CASE WHEN p.anchor_age < 40 THEN '<40'
            WHEN p.anchor_age < 60 THEN '40-59'
            WHEN p.anchor_age < 80 THEN '60-79'
            ELSE '80+' END AS age_group,
       COUNT(*) AS admissions,
       SUM(a.hospital_expire_flag) AS deaths,
       ROUND(100.0 * SUM(a.hospital_expire_flag) / COUNT(*), 1) AS mortality_pct
FROM hosp.admissions a
JOIN hosp.patients p ON p.subject_id = a.subject_id
GROUP BY age_group
ORDER BY MIN(p.anchor_age);

-- Q4: Do admissions with an ICU stay last longer than those without?
-- Skills: LEFT JOIN, subquery, boolean grouping
SELECT (i.hadm_id IS NOT NULL) AS had_icu_stay,
       COUNT(*) AS admissions,
       ROUND(AVG(EXTRACT(EPOCH FROM (a.dischtime - a.admittime)) / 86400)::numeric, 1) AS avg_los_days
FROM hosp.admissions a
LEFT JOIN (SELECT DISTINCT hadm_id FROM icu.icustays) i ON i.hadm_id = a.hadm_id
GROUP BY had_icu_stay;

-- Q5: Which ICU units are used most, and how long do stays last?
-- Skills: mean vs. median (percentile_cont)
SELECT first_careunit,
       COUNT(*) AS stays,
       ROUND(AVG(los)::numeric, 1) AS avg_los_days,
       ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY los))::numeric, 1) AS median_los_days
FROM icu.icustays
GROUP BY first_careunit
ORDER BY stays DESC;

-- Q6: How many admissions follow a discharge within 30 days (readmissions)?
-- Skills: CTE, LAG() window function, FILTER
WITH ordered AS (
  SELECT subject_id, hadm_id, admittime,
         LAG(dischtime) OVER (PARTITION BY subject_id ORDER BY admittime) AS prev_dischtime
  FROM hosp.admissions
)
SELECT COUNT(*) FILTER (WHERE admittime - prev_dischtime <= INTERVAL '30 days') AS readmissions_30d,
       COUNT(*) AS total_admissions,
       ROUND(100.0 * COUNT(*) FILTER (WHERE admittime - prev_dischtime <= INTERVAL '30 days')
             / COUNT(*), 1) AS readmission_pct
FROM ordered;

-- Q7: How much time do patients spend in each hospital unit?
-- Skills: filtering NULLs, time arithmetic
SELECT careunit,
       COUNT(*) AS stays,
       ROUND(AVG(EXTRACT(EPOCH FROM (outtime - intime)) / 3600)::numeric, 1) AS avg_hours
FROM hosp.transfers
WHERE careunit IS NOT NULL AND outtime IS NOT NULL
GROUP BY careunit
ORDER BY stays DESC;

-- Q8: Which patients were admitted most often?
-- Skills: aggregation + HAVING
SELECT subject_id, COUNT(*) AS admissions
FROM hosp.admissions
GROUP BY subject_id
HAVING COUNT(*) > 1
ORDER BY admissions DESC
LIMIT 10;