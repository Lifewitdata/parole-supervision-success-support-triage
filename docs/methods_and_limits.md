# Methods and Limits

## Question
Who starting parole supervision needs which kind of support first, so officer
hours are spent where they can prevent a return to custody? The driver of
incarceration targeted is return to custody after release.

## Data
NIJ Recidivism Forecasting Challenge Full Dataset: 25,835 people released from
Georgia prisons to discretionary parole, 2013-2015, 54 columns. Catalog:
https://catalog.data.gov/dataset/nijs-recidivism-challenge-full-dataset
(public, US public domain label; research and statistical use). Context:
BJS *Probation and Parole in the United States, 2023*; Vera Institute
Incarceration Trends; CSG Justice Center Georgia Criminal Justice Data
Snapshot. No synthetic rows.

## Cleaning decisions (each with a reason)
- Top-coded counts ("3 or more") converted to their numeric floor; reporting
  keeps original bands.
- Booleans converted to 0/1.
- Age and prison-time bands converted to midpoints for modelling only.
- Missing drug tests kept as a `drug_test_missing` flag: no record means not
  tested / not captured, not tested negative. Zeros are never invented.
- `Gang_Affiliated` is missing for exactly all 3,167 women - a collection
  rule. It is kept with missingness intact; no claim about women is made.
- Labels checked before modelling: within-3-years equals arrest in any single
  year for all 25,835 rows.

## Leakage control
Day-one features (demographics, history, prison case, conditions, first risk
score/level) are separated from during-supervision features (violations, drug
tests, employment, residence changes, program attendance). The second set
accumulates over the episode and partly results from how supervision went;
models using it are labelled retrospective upper bounds, never intake
performance. Employment share over the whole episode is confounded by time at
risk and is used only as a support-need signal.

## Models and split
Official challenge train/test flag (18,028 / 7,807). No release-date column
exists, so time-based validation is impossible on this file - stated, not
hidden. Strongest simple baseline first: logistic regression (median impute +
standardize). Comparator: histogram gradient boosting. Race is excluded from
features and reserved for the fairness audit. Metrics: AUC, Brier score,
calibration by predicted-probability decile, threshold table tied to officer
workload.

## Fairness audit
On the held-out test set at threshold 0.50: base rate, mean predicted, flagged
rate, accuracy, false positive rate and false negative rate by race, gender
and age band. Error rates differ across groups even with race excluded,
because correlated history fields carry disparity. A single threshold is not
neutral; production use requires group monitoring and threshold review with
agency and community stakeholders, and support-first actions.

## Support tiers
Transparent points (employment gap, housing instability, positive drug tests,
mental-health/substance-use condition, delinquency reports, violations, risk
score, program absences) plus priority rules assign Stable / Employment
support / Treatment & housing attention / High need, each with a plain-word
reason. Identical logic in notebook and SQL (verified row-for-row parity on
DuckDB). Tier inputs here are whole-episode aggregates; production must use
point-in-time windows and monthly refresh.

## Honest limits
- Georgia only, discretionary parole 2013-2015; transfer needs local validation.
- Rearrest is not reoffending; Georgia arrests only; arrest reflects policing.
- Race is Black/White only; ethnicity and other groups are invisible.
- No release dates; no event timestamps in the public file.
- EDA correlations are not causal program effects.
- Workload figures are labelled planning scenarios, not measured impact.
- SQL is BigQuery-style, verified locally on DuckDB. No live BigQuery or
  Looker run is claimed.
