"""Tests for tier rules, reconciliation and fairness table shape.

Run from project root: python -m pytest tests/ -q
"""
from pathlib import Path

import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parent.parent
PROC = ROOT / "data" / "processed"
RAW = ROOT / "data" / "raw" / "nij_recidivism_full.csv"

TIERS = {"Stable", "Employment support", "Treatment & housing attention", "High need"}


@pytest.fixture(scope="module")
def tiers():
    return pd.read_csv(PROC / "support_tiers.csv")


@pytest.fixture(scope="module")
def raw():
    return pd.read_csv(RAW, low_memory=False)


def test_raw_shape_and_ids(raw):
    assert raw.shape == (25835, 54)
    assert raw["ID"].is_unique


def test_tier_coverage_reconciles(tiers, raw):
    assert len(tiers) == len(raw)
    assert tiers["ID"].is_unique
    assert set(tiers["support_tier"].unique()) == TIERS
    assert tiers["support_tier"].notna().all()


def test_tier_counts_reconcile_to_cohort(tiers):
    counts = tiers["support_tier"].value_counts()
    assert counts.sum() == 25835
    # Verified counts from the executed notebook / SQL parity run
    assert counts["Stable"] == 7027
    assert counts["Employment support"] == 4679
    assert counts["Treatment & housing attention"] == 7055
    assert counts["High need"] == 7074


def test_high_need_rule_threshold(tiers):
    high = tiers[tiers["support_tier"] == "High need"]
    assert (high["need_score"] >= 7).all()
    others = tiers[tiers["support_tier"] != "High need"]
    assert (others["need_score"] < 7).all()


def test_every_tier_has_plain_word_reason(tiers):
    assert tiers["tier_reason"].notna().all()
    assert (tiers["tier_reason"].str.len() > 3).all()


def test_outcome_rate_reconciles(tiers):
    rate = tiers["Recidivism_Within_3years"].astype(str).isin(
        ["True", "TRUE", "true", "1"]).mean()
    assert rate == pytest.approx(14904 / 25835, abs=1e-9)


def test_fairness_table_shape():
    fairness = pd.read_csv(PROC / "fairness_audit.csv")
    assert {"group_type", "group", "people", "base_rate", "mean_predicted",
            "flagged_rate", "accuracy", "false_positive_rate",
            "false_negative_rate"} <= set(fairness.columns)
    assert set(fairness["group_type"].unique()) == {"Race", "Gender", "Age_at_Release"}
    race = fairness[fairness["group_type"] == "Race"]
    assert race["people"].sum() == 7807  # held-out test set
    for col in ["false_positive_rate", "false_negative_rate", "accuracy"]:
        assert fairness[col].between(0, 1).all()


def test_launch_and_validation_files():
    launch = pd.read_csv(PROC / "launch_readiness.csv")
    assert {"requirement", "threshold", "georgia_value", "status"} <= set(launch.columns)
    assert set(launch["status"].unique()) <= {"Pass", "Partial", "Fail"}
    validation = pd.read_csv(PROC / "validation_checks.csv")
    assert (validation["status"] == "Pass").all()
