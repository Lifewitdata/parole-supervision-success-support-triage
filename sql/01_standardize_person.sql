-- 01_standardize_person.sql
-- BigQuery-style SQL, verified locally on DuckDB. No live BigQuery run is claimed.
-- Standardizes the raw NIJ Georgia parole extract into one clean person table.
-- Run order: 01 -> 02 -> 03 -> 04 -> 05 -> 06 (same DuckDB session / database file).

CREATE OR REPLACE TABLE person_standardized AS
SELECT
    CAST(ID AS INTEGER) AS person_id,
    Gender AS gender,
    Race AS race,
    Age_at_Release AS age_at_release,
    CAST(Residence_PUMA AS INTEGER) AS residence_puma,
    -- Gang_Affiliated is structurally missing for all women in this extract;
    -- keep NULL, never impute a value that was not collected.
    CASE WHEN Gang_Affiliated IN ('True', 'TRUE') THEN 1
         WHEN Gang_Affiliated IN ('False', 'FALSE') THEN 0 END AS gang_affiliated,
    CAST(Supervision_Risk_Score_First AS DOUBLE) AS supervision_risk_score_first,
    Supervision_Level_First AS supervision_level_first,
    Education_Level AS education_level,
    CAST(regexp_extract(CAST(Dependents AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS dependents,
    Prison_Offense AS prison_offense,
    Prison_Years AS prison_years,
    CAST(regexp_extract(CAST(Prior_Arrest_Episodes_Felony AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS prior_arrest_felony,
    CAST(regexp_extract(CAST(Prior_Arrest_Episodes_Misd AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS prior_arrest_misd,
    CAST(regexp_extract(CAST(Prior_Arrest_Episodes_Violent AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS prior_arrest_violent,
    CAST(regexp_extract(CAST(Prior_Arrest_Episodes_Property AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS prior_arrest_property,
    CAST(regexp_extract(CAST(Prior_Arrest_Episodes_Drug AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS prior_arrest_drug,
    CASE WHEN CAST(Condition_MH_SA AS VARCHAR) IN ('True', 'TRUE', 'true') THEN 1 ELSE 0 END AS condition_mh_sa,
    CASE WHEN CAST(Condition_Cog_Ed AS VARCHAR) IN ('True', 'TRUE', 'true') THEN 1 ELSE 0 END AS condition_cog_ed,
    CASE WHEN CAST(Prior_Revocations_Parole AS VARCHAR) IN ('True', 'TRUE', 'true') THEN 1 ELSE 0 END AS prior_revocations_parole,
    CASE WHEN CAST(Prior_Revocations_Probation AS VARCHAR) IN ('True', 'TRUE', 'true') THEN 1 ELSE 0 END AS prior_revocations_probation,
    CASE WHEN CAST(Recidivism_Within_3years AS VARCHAR) IN ('True', 'TRUE', 'true') THEN 1 ELSE 0 END AS rearrested_within_3years,
    CASE WHEN CAST(Recidivism_Arrest_Year1 AS VARCHAR) IN ('True', 'TRUE', 'true') THEN 1 ELSE 0 END AS rearrested_year1,
    CAST(Training_Sample AS INTEGER) AS training_sample
FROM read_csv_auto('../data/raw/nij_recidivism_full.csv', header = true);
