-- 03_support_tiers.sql
-- Transparent support-tier rules. Identical logic to the notebook.
-- A tier names the help offered, not a punishment label.

CREATE OR REPLACE TABLE support_tiers_sql AS
WITH scored AS (
    SELECT
        p.person_id, p.gender, p.race, p.age_at_release,
        p.supervision_level_first, p.supervision_risk_score_first,
        p.condition_mh_sa, p.rearrested_within_3years,
        f.any_drug_positive, f.residence_changes, f.delinquency_reports,
        f.percent_days_employed, f.employment_exempt,
        GREATEST(f.viol_electronic_monitoring, f.viol_instruction,
                 f.viol_fail_to_report, f.viol_move_without_permission) AS any_violation,
        (CASE WHEN f.percent_days_employed < 0.25 AND f.employment_exempt = 0 THEN 2
              WHEN f.percent_days_employed < 0.5 AND f.employment_exempt = 0 THEN 1
              ELSE 0 END
         + CASE WHEN f.residence_changes >= 2 THEN 2
                WHEN f.residence_changes = 1 THEN 1 ELSE 0 END
         + 2 * f.any_drug_positive
         + p.condition_mh_sa
         + CASE WHEN f.delinquency_reports >= 2 THEN 2
                ELSE LEAST(f.delinquency_reports, 1) END
         + GREATEST(f.viol_electronic_monitoring, f.viol_instruction,
                    f.viol_fail_to_report, f.viol_move_without_permission)
         + CASE WHEN p.supervision_risk_score_first >= 8 THEN 2
                WHEN p.supervision_risk_score_first >= 6 THEN 1 ELSE 0 END
         + CASE WHEN f.program_unexcused_absences >= 1 THEN 1 ELSE 0 END
        ) AS need_score
    FROM person_standardized p
    JOIN supervision_features f ON f.person_id = p.person_id
)
SELECT *,
    CASE
        WHEN need_score >= 7 THEN 'High need'
        WHEN any_drug_positive = 1 OR residence_changes >= 2
             OR (condition_mh_sa = 1 AND delinquency_reports >= 1)
            THEN 'Treatment & housing attention'
        WHEN percent_days_employed < 0.5 AND employment_exempt = 0
            THEN 'Employment support'
        ELSE 'Stable'
    END AS support_tier
FROM scored;

-- Tier summary: people and observed 3-year rearrest rate per tier
SELECT support_tier, COUNT(*) AS people,
       ROUND(100.0 * AVG(rearrested_within_3years), 1) AS rearrest_rate_pct
FROM support_tiers_sql
GROUP BY support_tier
ORDER BY rearrest_rate_pct;
