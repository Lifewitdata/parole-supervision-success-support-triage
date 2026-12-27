# Parole Supervision Success & Support Triage

![Hero banner](outputs/charts/hero_banner.png)

**Who needs which support first - employment help, treatment and housing attention, or intensive casework - so officer hours prevent returns to custody?**

Built for the Recidiviz Data Analyst role: target a driver of incarceration (return to custody after release), work raw criminal-justice data into standardized tooling, check whether a state extract is product-launch-ready, and present findings stakeholders can act on.

## KPI cards

| People | Rearrested in 3 years | Rearrested in year 1 | Day-one model AUC | Baseline AUC |
|---:|---:|---:|---:|---:|
| 25,835 | 57.7% | 29.9% | 0.733 | 0.727 |

## Support tiers - a flag names the help

| Tier | People | Share | Rearrested in 3 years | Action |
|---|---:|---:|---:|---|
| Stable | 7,027 | 27.2% | 40.8% | Step down; free officer hours |
| Employment support | 4,679 | 18.1% | 67.5% | Job placement + retention coaching |
| Treatment & housing attention | 7,055 | 27.3% | 56.8% | Treatment slot + housing stability plan |
| High need | 7,074 | 27.4% | 68.9% | Intensive casework, weekly contact |

![Support tiers](outputs/charts/tiers.png)

## Key findings

1. **Age sets the baseline.** Rearrest falls from 72.0% at release age 18-22 to 41.9% at 48+. The agency risk score already separates 42.3% (score 1-3) from 67.8% (score 8-10).
2. **Year one is the danger window.** 29.9% of the whole cohort is rearrested in year one; support should front-load, then step down.
3. **Treatment need is the majority need.** 65.8% carry a mental-health/substance-use condition flag (61.7% rearrested vs 49.9% without).
4. **Employment is a support signal, not proof.** Whole-episode employment share is confounded by time at risk - the notebook shows the trap instead of hiding it.
5. **Day-one prediction is useful but bounded.** Gradient boosting AUC 0.733 vs logistic baseline 0.727, Brier 0.204, calibration close to the diagonal. The retrospective AUC 0.818 using during-supervision fields leaks the future and is never quoted as intake performance.
6. **Fairness needs active management.** At threshold 0.50 on the held-out test set, false positive rate is 52.1% for Black people vs 46.5% for White people, with race excluded from model inputs. Gender false negative rate is 33.6% for women vs 17.0% for men.
7. **Missing data is an operational signal.** Supervision level is missing for 6.7% (63.0% rearrested); gang affiliation is missing for exactly all 3,167 women; 20.0% have no drug-test record, which means not tested - not tested negative.

![Age gradient](outputs/charts/age_rate.png)
![Timing](outputs/charts/timing.png)
![Calibration](outputs/charts/calibration.png)
![Fairness](outputs/charts/fairness.png)
![Missingness](outputs/charts/missingness.png)

## Georgia in national context

BJS counted 3,772,000 adults under community supervision at yearend 2023 (3,103,400 probation, 680,400 parole). CSG Justice Center's Georgia snapshot (BJS state-reported data) reports Georgia's parole population fell 46% from 2013 to 2023, successful parole completion was 74% in 2023 vs 80% in 2013, and the Black parole supervision rate remained more than 3x the White rate. Vera Incarceration Trends: Georgia jail population about 40,328 in 2022 (about 27,564 pretrial), prison population 48,439.

## Launch readiness verdict

**Analysis-ready, not yet product-ready.** Pass: identifiers, outcome definition, risk-score completeness (98.2%). Fail: supervision level completeness (93.3%, gate 98%), offense completeness (87.3%), tested-vs-not-tested drug-test capture (20.0% no record), event timestamps, release dates. Full gates in `docs/launch_readiness_checklist.md`.

## How to run

```bash
python --version
python -m venv venv312
# activate the venv, then:
pip install -r requirements.txt
jupyter notebook notebooks/parole_supervision_success_support_triage.ipynb
streamlit run dashboard/app.py
python -m pytest tests/ -q
```

SQL (BigQuery-style, verified locally on DuckDB - no live BigQuery claim): run `sql/01` to `sql/06` in order in one DuckDB session from the `sql/` folder. Tier counts match the notebook row for row (25,835 of 25,835).

## Project structure

```text
data/raw/          untouched NIJ extract
data/processed/    cleaned person table, tiers, fairness, validation, launch files
notebooks/         one standalone executed notebook (102 cells, 0 errors)
sql/               01 standardize -> 02 features -> 03 tiers -> 04 fairness
                   -> 05 validation -> 06 launch readiness
dashboard/         Streamlit officer queue + leadership views
outputs/charts/    hero banner and chart exports
outputs/           stakeholder_brief.pdf (2-page decision memo), metrics_summary.csv
docs/              data dictionary, methods and limits, Georgia policy context,
                   launch readiness checklist
tests/             pytest reconciliation and tier-rule tests
```

## Data sources and terms

- NIJ Recidivism Forecasting Challenge Full Dataset, Georgia Department of Community Supervision / Georgia Crime Information Center, via https://catalog.data.gov/dataset/nijs-recidivism-challenge-full-dataset - public access, US public domain label, research and statistical use. Verified 25,835 rows x 54 columns.
- BJS, *Probation and Parole in the United States, 2023*: https://bjs.ojp.gov/document/ppus23.pdf
- Vera Institute Incarceration Trends: https://github.com/vera-institute/incarceration-trends
- CSG Justice Center, Georgia Criminal Justice Data Snapshot: https://projects.csgjusticecenter.org/justice-data-snapshots/
- Justice Reinvestment Initiative, Georgia brief: https://justicereinvestmentinitiative.org/publications/georgia-justice-reinvestment-initiative/

## Honest limits

Georgia only, discretionary parole releases 2013-2015. Rearrest is not reoffending and captures Georgia arrests only. Race is Black/White only. No release dates, so official train/test split used and time-based validation is impossible on this file. Supervision fields are whole-episode aggregates; production needs point-in-time windows. Correlations are not causal effects. Workload numbers are labelled planning scenarios.
