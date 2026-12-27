"""Parole Supervision Success & Support Triage - Streamlit dashboard.

Officer view: caseload queue by support tier with plain-word reasons.
Leadership view: tier distribution, fairness, data quality, launch readiness.
Real data only: NIJ Georgia parole cohort 2013-2015 (see README for source).
"""
from pathlib import Path

import pandas as pd
import plotly.graph_objects as go
import streamlit as st

ROOT = Path(__file__).resolve().parent.parent
PROC = ROOT / "data" / "processed"

st.set_page_config(page_title="Parole Support Triage", layout="wide")

st.markdown(
    """
    <style>
    .hero {background: linear-gradient(120deg, #12355B, #1B998B, #12355B);
           background-size: 200% 200%; animation: flow 9s ease infinite;
           border-radius: 18px; padding: 28px 32px; color: white;
           box-shadow: 0 12px 32px rgba(18,53,91,.35);}
    @keyframes flow {0%{background-position:0% 50%} 50%{background-position:100% 50%}
                     100%{background-position:0% 50%}}
    .hero h1 {margin:0; font-size:2.1rem; letter-spacing:.3px;}
    .hero p {margin:.45rem 0 0; opacity:.92; font-size:1.02rem;}
    .kpi {background:var(--secondary-background-color); border-radius:14px;
          padding:16px 18px; border-top:4px solid #1B998B;
          box-shadow:0 4px 14px rgba(0,0,0,.08);}
    .kpi .v {font-size:1.7rem; font-weight:800; color:#12355B;}
    .kpi .l {font-size:.85rem; opacity:.75;}
    </style>
    <div class="hero">
      <h1>Parole Supervision Success &amp; Support Triage</h1>
      <p>Who needs which support first - employment, treatment &amp; housing, or intensive
         casework - so officer hours prevent returns to custody. Georgia parole cohort
         2013-2015, real NIJ data, 25,835 people.</p>
    </div>
    """,
    unsafe_allow_html=True,
)


@st.cache_data
def load():
    tiers = pd.read_csv(PROC / "support_tiers.csv")
    fairness = pd.read_csv(PROC / "fairness_audit.csv")
    launch = pd.read_csv(PROC / "launch_readiness.csv")
    validation = pd.read_csv(PROC / "validation_checks.csv")
    return tiers, fairness, launch, validation


tiers, fairness, launch, validation = load()
TIER_ORDER = ["Stable", "Employment support", "Treatment & housing attention", "High need"]
TIER_COLORS = {"Stable": "#1B998B", "Employment support": "#E8A33D",
               "Treatment & housing attention": "#12355B", "High need": "#C0392B"}

rearrest_rate = 100 * tiers["Recidivism_Within_3years"].astype(str).isin(
    ["True", "TRUE", "true", "1"]).mean()
high_need = int((tiers["support_tier"] == "High need").sum())
stable = int((tiers["support_tier"] == "Stable").sum())

cols = st.columns(4)
kpis = [
    (f"{len(tiers):,}", "People in cohort"),
    (f"{rearrest_rate:.1f}%", "Rearrested within 3 years"),
    (f"{high_need:,}", "High need tier - intensive support first"),
    (f"{stable:,}", "Stable tier - step down, free officer hours"),
]
for col, (value, label) in zip(cols, kpis):
    col.markdown(f'<div class="kpi"><div class="v">{value}</div>'
                 f'<div class="l">{label}</div></div>', unsafe_allow_html=True)

st.write("")
officer_tab, leadership_tab = st.tabs(["Officer caseload queue", "Leadership & launch readiness"])

with officer_tab:
    st.subheader("Caseload queue - highest need first, reason in plain words")
    f1, f2, f3 = st.columns(3)
    tier_filter = f1.multiselect("Support tier", TIER_ORDER, default=["High need"])
    gender_filter = f2.multiselect("Gender", sorted(tiers["Gender"].unique()),
                                   default=sorted(tiers["Gender"].unique()))
    race_filter = f3.multiselect("Race (audit only)", sorted(tiers["Race"].unique()),
                                 default=sorted(tiers["Race"].unique()))
    queue = tiers[tiers["support_tier"].isin(tier_filter)
                  & tiers["Gender"].isin(gender_filter)
                  & tiers["Race"].isin(race_filter)].sort_values(
                      "need_score", ascending=False)
    st.caption(f"{len(queue):,} people match. Showing first 200 by need score. "
               "A tier names the help offered - it is not a punishment label.")
    st.dataframe(queue[["ID", "Gender", "Race", "Age_at_Release",
                        "Supervision_Level_First", "Supervision_Risk_Score_First",
                        "need_score", "support_tier", "tier_reason"]].head(200),
                 use_container_width=True, hide_index=True)

    summary = (tiers.groupby("support_tier")
               .agg(people=("ID", "count"),
                    rearrest_rate=("Recidivism_Within_3years",
                                   lambda s: 100 * s.astype(str).isin(
                                       ["True", "TRUE", "true", "1"]).mean()))
               .reindex(TIER_ORDER).reset_index())
    fig = go.Figure(go.Bar(
        x=summary["support_tier"], y=summary["rearrest_rate"],
        marker_color=[TIER_COLORS[t] for t in summary["support_tier"]],
        text=[f"{v:.1f}%" for v in summary["rearrest_rate"]], textposition="outside"))
    fig.update_layout(title="Tiers separate outcomes - and each tier names a different action",
                      xaxis_title="Support tier",
                      yaxis_title="Rearrested within 3 years (%)", showlegend=False)
    st.plotly_chart(fig, use_container_width=True)

with leadership_tab:
    st.subheader("Tier distribution and workload")
    dist = tiers["support_tier"].value_counts().reindex(TIER_ORDER).reset_index()
    dist.columns = ["support_tier", "people"]
    fig2 = go.Figure(go.Pie(
        labels=dist["support_tier"], values=dist["people"], hole=0.45,
        marker=dict(colors=[TIER_COLORS[t] for t in dist["support_tier"]])))
    fig2.update_layout(title="Share of cohort by support tier")
    st.plotly_chart(fig2, use_container_width=True)
    st.caption("Planning scenario (labelled, not measured impact): at 60 cases per "
               "officer, the High need tier alone needs about "
               f"{high_need / 60:.0f} officers for this cohort size.")

    st.subheader("Fairness audit - model error rates by group (test set, threshold 0.50)")
    st.dataframe(fairness, use_container_width=True, hide_index=True)
    st.caption("Error rates differ by race, gender and age even though race was not a "
               "model input. Monitor every refresh; review thresholds with agency and "
               "community stakeholders.")

    st.subheader("Data quality and product launch readiness")
    st.dataframe(validation, use_container_width=True, hide_index=True)
    st.dataframe(launch, use_container_width=True, hide_index=True)
    st.caption("Verdict: analysis-ready, not yet product-ready. Blockers are specific: "
               "supervision level and offense completeness, tested-vs-not-tested "
               "drug-test capture, event timestamps, release dates.")

st.caption("Source: NIJ Recidivism Forecasting Challenge Full Dataset (Georgia Department "
           "of Community Supervision / GCIC), catalog.data.gov. Rearrest is not "
           "reoffending. See docs/methods_and_limits.md.")
