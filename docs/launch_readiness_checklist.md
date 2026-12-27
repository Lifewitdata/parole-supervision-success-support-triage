# Product Launch Readiness Checklist

The analyst's launch job: confirm each product in each state has the
analytical data required to drive impact, before go-live. Gates below are
scored against the Georgia public extract as the worked example
(`data/processed/launch_readiness.csv`, `sql/06_launch_readiness.sql`).

## Gates
| # | Requirement | Threshold | Georgia extract | Status |
|---|---|---|---|---|
| 1 | Person identifier stable and unique | 100% present, unique | 25,835 unique of 25,835 | Pass |
| 2 | Outcome definition documented | Written definition + window | GA fingerprintable arrest, 3-year window | Pass |
| 3 | Risk score completeness | >= 98% | 98.2% | Pass |
| 4 | Supervision level completeness | >= 98% | 93.3% | Fail |
| 5 | Offense completeness | >= 98% | 87.3% | Fail |
| 6 | Drug-test capture distinguishes tested vs not tested | <= 2% no-record | 20.0% no record | Fail |
| 7 | Demographics for fairness audit | Race, gender, age present | Present; race Black/White only | Partial |
| 8 | Point-in-time event timestamps | Event-level dates | Whole-episode aggregates only | Fail |
| 9 | Release date for time-based validation | Present | Not in public file | Fail |
| 10 | Metric definitions agreed with agency | Signed definitions doc | Tier + outcome definitions in this repo | Partial |

## Verdict
Analysis-ready, not yet product-ready. Blockers are specific and fixable with
Implementation Engineering: supervision level and offense completeness,
tested-vs-not-tested capture, event timestamps, release dates.

## Metric definitions to agree before launch
- **Rearrest rate:** share with a fingerprintable arrest for a new felony or
  misdemeanor within the stated window. Never label as reoffending.
- **Successful completion:** exits coded complete / all exits, definition
  matched to the agency's exit codes (BJS exit-type logic).
- **Tier assignment:** rule version, input window (30/60/90 days), refresh
  cadence, owner, and the action each tier triggers.
- **Fairness metrics:** flagged rate, false positive rate, false negative
  rate and calibration by race, gender and age band, refreshed with tiers.
- **Data completeness:** per-field completeness reported with every extract;
  a field below gate blocks the features that depend on it.

## Roles
- State Engagement: agree tiers, thresholds and actions with agency leaders
  and officers; publish fairness results with the product.
- Implementation Engineering: close completeness and timestamp blockers;
  build point-in-time feature pipelines.
- Product / Data Science: calibration and group-error monitoring each refresh.
- Data Analyst: validation checks (`sql/05_validation_checks.sql`) on every
  extract; launch verdict with evidence, not opinion.
