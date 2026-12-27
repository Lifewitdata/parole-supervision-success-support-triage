# Data Dictionary

Source file: `data/raw/nij_recidivism_full.csv` - NIJ Recidivism Forecasting Challenge Full Dataset (Georgia Department of Community Supervision / Georgia Crime Information Center), via https://catalog.data.gov/dataset/nijs-recidivism-challenge-full-dataset . Public access, US public domain label, research and statistical use.

Verified shape: 25,835 rows x 54 columns. One row per person released from a Georgia prison to discretionary parole supervision, 2013-2015.

| Column | Meaning | Notes |
|---|---|---|
| `ID` | Unique person identifier (1-26,761 range; 25,835 present) | Missing: 0 (0.0%) |
| `Gender` | M / F | Missing: 0 (0.0%) |
| `Race` | BLACK / WHITE only in this file | Missing: 0 (0.0%) |
| `Age_at_Release` | Age band at prison release | Missing: 0 (0.0%) |
| `Residence_PUMA` | Census Public Use Microdata Area group at release (1-25) | Missing: 0 (0.0%) |
| `Gang_Affiliated` | Gang affiliation flag - structurally missing for all women | Missing: 3,167 (12.3%) |
| `Supervision_Risk_Score_First` | First supervision risk assessment score, 1 (lowest) to 10 | Missing: 475 (1.8%) |
| `Supervision_Level_First` | Standard / Specialized / High; 6.7% missing | Missing: 1,720 (6.7%) |
| `Education_Level` | Less than HS diploma / High School Diploma / At least some college | Missing: 0 (0.0%) |
| `Dependents` | Number of dependents, top-coded at 3 or more | Missing: 0 (0.0%) |
| `Prison_Offense` | Most serious prison offense category; 12.7% missing | Missing: 3,277 (12.7%) |
| `Prison_Years` | Time served band | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_Felony` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_Misd` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_Violent` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_Property` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_Drug` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_PPViolationCharges` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_DVCharges` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Arrest_Episodes_GunCharges` | Prior Georgia arrest episodes of this type before prison entry (top-coded counts) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_Felony` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_Misd` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_Viol` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_Prop` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_Drug` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_PPViolationCharges` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_DomesticViolenceCharges` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Conviction_Episodes_GunCharges` | Prior Georgia conviction episodes of this type (top-coded counts / flags) | Missing: 0 (0.0%) |
| `Prior_Revocations_Parole` | Any prior revocation of this supervision type | Missing: 0 (0.0%) |
| `Prior_Revocations_Probation` | Any prior revocation of this supervision type | Missing: 0 (0.0%) |
| `Condition_MH_SA` | Mental-health / substance-use supervision condition | Missing: 0 (0.0%) |
| `Condition_Cog_Ed` | Cognitive / education condition | Missing: 0 (0.0%) |
| `Condition_Other` | Other supervision condition | Missing: 0 (0.0%) |
| `Violations_ElectronicMonitoring` | Supervision violation of this type recorded during episode | Missing: 0 (0.0%) |
| `Violations_Instruction` | Supervision violation of this type recorded during episode | Missing: 0 (0.0%) |
| `Violations_FailToReport` | Supervision violation of this type recorded during episode | Missing: 0 (0.0%) |
| `Violations_MoveWithoutPermission` | Supervision violation of this type recorded during episode | Missing: 0 (0.0%) |
| `Delinquency_Reports` | Count of delinquency reports, top-coded at 4 or more | Missing: 0 (0.0%) |
| `Program_Attendances` | Program attendances, top-coded at 10 or more | Missing: 0 (0.0%) |
| `Program_UnexcusedAbsences` | Unexcused program absences, top-coded at 3 or more | Missing: 0 (0.0%) |
| `Residence_Changes` | Residence changes during supervision, top-coded at 3 or more | Missing: 0 (0.0%) |
| `Avg_Days_per_DrugTest` | Average days between drug tests; missing if no test record | Missing: 6,103 (23.6%) |
| `DrugTests_THC_Positive` | Share of drug tests positive for this substance; missing if no test record | Missing: 5,172 (20.0%) |
| `DrugTests_Cocaine_Positive` | Share of drug tests positive for this substance; missing if no test record | Missing: 5,172 (20.0%) |
| `DrugTests_Meth_Positive` | Share of drug tests positive for this substance; missing if no test record | Missing: 5,172 (20.0%) |
| `DrugTests_Other_Positive` | Share of drug tests positive for this substance; missing if no test record | Missing: 5,172 (20.0%) |
| `Percent_Days_Employed` | Share of supervision days employed (whole-episode aggregate) | Missing: 462 (1.8%) |
| `Jobs_Per_Year` | Jobs per year during supervision | Missing: 808 (3.1%) |
| `Employment_Exempt` | Exempt from employment requirement | Missing: 0 (0.0%) |
| `Recidivism_Within_3years` | Georgia fingerprintable arrest for new felony/misdemeanor within 3 years - rearrest, not conviction | Missing: 0 (0.0%) |
| `Recidivism_Arrest_Year1` | Rearrest occurred in this year after supervision start | Missing: 0 (0.0%) |
| `Recidivism_Arrest_Year2` | Rearrest occurred in this year after supervision start | Missing: 0 (0.0%) |
| `Recidivism_Arrest_Year3` | Rearrest occurred in this year after supervision start | Missing: 0 (0.0%) |
| `Training_Sample` | Official challenge split flag: 1 = training (18,028), 0 = test (7,807) | Missing: 0 (0.0%) |

## Processed files

- `data/processed/person_clean.csv` - cleaned person table from the notebook (ordinal counts numeric, booleans 0/1, tier and reason columns added).
- `data/processed/support_tiers.csv` - one row per person: tier, need score, plain-word reason.
- `data/processed/fairness_audit.csv` - model error rates by race, gender, age band on the held-out test set.
- `data/processed/validation_checks.csv` - reusable validation check results.
- `data/processed/launch_readiness.csv` - launch gate scoring for this extract.
