-- 04_fairness_audit.sql
-- Who receives which tier, and observed outcomes, by race and gender.
-- Model error-rate fairness (FPR/FNR/calibration) is in the notebook audit;
-- this SQL layer checks tier allocation parity from the standardized tables.

SELECT 'race' AS group_type, race AS group_value, support_tier,
       COUNT(*) AS people,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY race), 1) AS share_within_group_pct,
       ROUND(100.0 * AVG(rearrested_within_3years), 1) AS rearrest_rate_pct
FROM support_tiers_sql
GROUP BY race, support_tier
UNION ALL
SELECT 'gender', gender, support_tier, COUNT(*),
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY gender), 1),
       ROUND(100.0 * AVG(rearrested_within_3years), 1)
FROM support_tiers_sql
GROUP BY gender, support_tier
ORDER BY group_type, group_value, support_tier;
