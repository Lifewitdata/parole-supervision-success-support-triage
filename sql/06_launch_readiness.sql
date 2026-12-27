-- 06_launch_readiness.sql
-- Product launch readiness scoring for a state extract, Georgia as worked example.
-- Thresholds are the analyst-agreed gates documented in docs/launch_readiness_checklist.md.

WITH completeness AS (
    SELECT
        AVG(CASE WHEN supervision_risk_score_first IS NOT NULL THEN 1.0 ELSE 0 END) AS risk_complete,
        AVG(CASE WHEN supervision_level_first IS NOT NULL THEN 1.0 ELSE 0 END) AS level_complete,
        AVG(CASE WHEN prison_offense IS NOT NULL THEN 1.0 ELSE 0 END) AS offense_complete
    FROM person_standardized
),
drug AS (
    SELECT AVG(drug_test_missing) AS drug_missing_share FROM supervision_features
)
SELECT 'Risk score completeness >= 98%' AS requirement,
       ROUND(100 * risk_complete, 1) AS georgia_value_pct,
       CASE WHEN risk_complete >= 0.98 THEN 'Pass' ELSE 'Fail' END AS status
FROM completeness
UNION ALL
SELECT 'Supervision level completeness >= 98%',
       ROUND(100 * level_complete, 1),
       CASE WHEN level_complete >= 0.98 THEN 'Pass' ELSE 'Fail' END
FROM completeness
UNION ALL
SELECT 'Offense completeness >= 98%',
       ROUND(100 * offense_complete, 1),
       CASE WHEN offense_complete >= 0.98 THEN 'Pass' ELSE 'Fail' END
FROM completeness
UNION ALL
SELECT 'Drug-test record present (tested vs not tested)',
       ROUND(100 * (1 - drug_missing_share), 1),
       CASE WHEN drug_missing_share <= 0.02 THEN 'Pass' ELSE 'Fail' END
FROM drug;
