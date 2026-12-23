"""Independent check of scripts/03_meta_analysis_pipeline.R.

Recomputes every partial correlation from the coded sheet, compares it with the R output,
and reports two simple estimators (DerSimonian-Laird on study means and unrestricted WLS).
The estimates used in the paper are those of the R script (three-level CHE model with CR2).
Run: python scripts/04_meta_analysis_pipeline.py   (pandas, numpy, scipy)
"""
from pathlib import Path
import numpy as np, pandas as pd
from scipy import stats
P = Path(__file__).resolve().parents[1]
d = pd.read_csv(P / "data/processed/meta_analysis_coding_template.csv", encoding="utf-8-sig")
def pcc(r):
    s = r.effect_sign_standardized          # orients tone only, applied once
    if r.stat_type == "r_corr": return r.stat_value * s
    if r.stat_type in ("t_stat", "z_stat"): t = r.stat_value
    elif r.stat_type == "beta_se": t = r.beta_coef / r.beta_se
    elif r.stat_type == "p_value": t = np.sign(r.beta_coef) * stats.t.isf(r.stat_value / 2, r.df)
    else: raise ValueError(r.stat_type)
    return s * t / np.sqrt(t * t + r.df)
d["pcc"] = d.apply(pcc, axis=1); d["yi"] = np.arctanh(d.pcc); d["vi"] = 1 / (d.df - 1)
R = pd.read_csv(P / "output/tables/meta_effects_computed.csv")
m = d.merge(R[["effect_id", "yi", "vi"]], on="effect_id", suffixes=("", "_R"))
assert len(m) == len(d) == len(R) and np.allclose(m.yi, m.yi_R, atol=1e-8) and np.allclose(m.vi, m.vi_R)
print(f"{len(d)} effects identical to the R script")
def dl(y, v):
    w = 1 / v; f = (w * y).sum() / w.sum(); q = (w * (y - f) ** 2).sum()
    t2 = max(0, (q - len(y) + 1) / (w.sum() - (w ** 2).sum() / w.sum())); w = 1 / (v + t2); b = (w * y).sum() / w.sum(); s = w.sum() ** -.5
    return b, s, t2
G = pd.read_csv(P / "output/tables/meta_study_aggregates.csv")
for o in ("Returns", "Volatility"):
    g = G[G.outcome == o]; b, s, t2 = dl(g.z.values, g.se.values ** 2)
    x = d[(d.outcome_category == o) & (d.sensitivity_flag.fillna("").isin(["", "supervised_tone"]))]
    u = (x.yi / x.vi).sum() / (1 / x.vi).sum()
    print(f"{o}: DL on study means r = {np.tanh(b):.3f} [{np.tanh(b-1.96*s):.3f}, {np.tanh(b+1.96*s):.3f}], tau2 = {t2:.4f}; UWLS r = {np.tanh(u):.3f}")
