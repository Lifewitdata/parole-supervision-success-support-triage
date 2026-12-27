-- 05_validation_checks.sql
-- Reusable validation tooling for a new state extract.
-- Each check returns one row: check name, result, expected, status.

SELECT 'row_count' AS check_name, COUNT(*) AS result, 25835 AS expected,
       CASE WHEN COUNT(*) = 25835 THEN 'Pass' ELSE 'Fail' END AS status
FROM person_standardized
UNION ALL
SELECT 'unique_person_ids', COUNT(DISTINCT person_id), 25835,
       CASE WHEN COUNT(DISTINCT person_id) = COUNT(*) THEN 'Pass' ELSE 'Fail' END
FROM person_standardized
UNION ALL
SELECT 'tier_coverage', COUNT(*), 25835,
       CASE WHEN COUNT(*) = 25835 THEN 'Pass' ELSE 'Fail' END
FROM support_tiers_sql
UNION ALL
SELECT 'risk_score_completeness_pct',
       CAST(ROUND(100.0 * AVG(CASE WHEN supervision_risk_score_first IS NOT NULL THEN 1 ELSE 0 END)) AS INTEGER),
       98,
       CASE WHEN AVG(CASE WHEN supervision_risk_score_first IS NOT NULL THEN 1 ELSE 0 END) >= 0.98
            THEN 'Pass' ELSE 'Fail' END
FROM person_standardized
UNION ALL
SELECT 'supervision_level_completeness_pct',
       CAST(ROUND(100.0 * AVG(CASE WHEN supervision_level_first IS NOT NULL THEN 1 ELSE 0 END)) AS INTEGER),
       98,
       CASE WHEN AVG(CASE WHEN supervision_level_first IS NOT NULL THEN 1 ELSE 0 END) >= 0.98
            THEN 'Pass' ELSE 'Fail' END
FROM person_standardized;
