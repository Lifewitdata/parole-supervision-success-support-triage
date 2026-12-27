-- 02_supervision_features.sql
-- During-supervision features. These are whole-episode aggregates in the public
-- file; production use requires point-in-time (30/60/90-day) versions.

CREATE OR REPLACE TABLE supervision_features AS
SELECT
    CAST(ID AS INTEGER) AS person_id,
    CASE WHEN CAST(Violations_ElectronicMonitoring AS VARCHAR) IN ('True','TRUE','true') THEN 1 ELSE 0 END AS viol_electronic_monitoring,
    CASE WHEN CAST(Violations_Instruction AS VARCHAR) IN ('True','TRUE','true') THEN 1 ELSE 0 END AS viol_instruction,
    CASE WHEN CAST(Violations_FailToReport AS VARCHAR) IN ('True','TRUE','true') THEN 1 ELSE 0 END AS viol_fail_to_report,
    CASE WHEN CAST(Violations_MoveWithoutPermission AS VARCHAR) IN ('True','TRUE','true') THEN 1 ELSE 0 END AS viol_move_without_permission,
    CAST(regexp_extract(CAST(Delinquency_Reports AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS delinquency_reports,
    CAST(regexp_extract(CAST(Program_Attendances AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS program_attendances,
    CAST(regexp_extract(CAST(Program_UnexcusedAbsences AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS program_unexcused_absences,
    CAST(regexp_extract(CAST(Residence_Changes AS VARCHAR), '^([0-9]+)', 1) AS INTEGER) AS residence_changes,
    CAST(Avg_Days_per_DrugTest AS DOUBLE) AS avg_days_per_drug_test,
    CAST(DrugTests_THC_Positive AS DOUBLE) AS drug_thc_positive,
    CAST(DrugTests_Cocaine_Positive AS DOUBLE) AS drug_cocaine_positive,
    CAST(DrugTests_Meth_Positive AS DOUBLE) AS drug_meth_positive,
    CAST(DrugTests_Other_Positive AS DOUBLE) AS drug_other_positive,
    -- Missing drug-test record means "not tested / no record", not "tested negative".
    CASE WHEN DrugTests_THC_Positive IS NULL THEN 1 ELSE 0 END AS drug_test_missing,
    CASE WHEN COALESCE(CAST(DrugTests_THC_Positive AS DOUBLE), 0) > 0
           OR COALESCE(CAST(DrugTests_Cocaine_Positive AS DOUBLE), 0) > 0
           OR COALESCE(CAST(DrugTests_Meth_Positive AS DOUBLE), 0) > 0
           OR COALESCE(CAST(DrugTests_Other_Positive AS DOUBLE), 0) > 0
         THEN 1 ELSE 0 END AS any_drug_positive,
    CAST(Percent_Days_Employed AS DOUBLE) AS percent_days_employed,
    CAST(Jobs_Per_Year AS DOUBLE) AS jobs_per_year,
    CASE WHEN CAST(Employment_Exempt AS VARCHAR) IN ('True','TRUE','true') THEN 1 ELSE 0 END AS employment_exempt
FROM read_csv_auto('../data/raw/nij_recidivism_full.csv', header = true);
