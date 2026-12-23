"""Cohen's kappa and PABAK between the logged decisions and a second, blinded coder.

Fill coder2_decision in data/processed/second_coder_blind_sheet.csv with INCLUDE, EC1, EC2, EC3 or EC4
without looking at merged_multidatabase_records.csv, then run this script.

For the effect sizes, fill data/processed/second_coder_effects_sheet.csv from the source tables:
  coder2_statistic_type: beta_se, t_stat, z_stat, r_corr or p_value (as printed in the paper)
  coder2_coefficient: the coefficient where one is printed; coder2_statistic_value: the SE, t, z, r or p
  coder2_higher_values_mean_more_positive_tone and coder2_tone_before_outcome: yes or no
"""
from pathlib import Path
import pandas as pd
P = Path(__file__).resolve().parents[1] / "data/processed"
a = pd.read_csv(P / "merged_multidatabase_records.csv", encoding="utf-8-sig")[["record_id", "decision"]]; b = pd.read_csv(P / "second_coder_blind_sheet.csv", encoding="utf-8-sig")
m = a.merge(b[["record_id", "coder2_decision"]], on="record_id").dropna().astype({"coder2_decision": str}); m["coder2_decision"] = m.coder2_decision.str.strip().str.upper()
if m.empty: print("coder2_decision is still empty")
for name, f in [] if m.empty else [("include or exclude", lambda s: s == "INCLUDE"), ("all codes", lambda s: s)]:
    x, y = f(m.decision), f(m.coder2_decision); po = (x == y).mean(); pe = sum((x == c).mean() * (y == c).mean() for c in set(x) | set(y))
    print(f"{name}: n = {len(m)}, agreement = {po:.3f}, kappa = {(po - pe) / (1 - pe):.3f}" + (f", PABAK = {2 * po - 1:.3f}" if name[0] == "i" else ""))

e = pd.read_csv(P / "meta_analysis_coding_template.csv", encoding="utf-8-sig"); c = pd.read_csv(P / "second_coder_effects_sheet.csv", encoding="utf-8-sig").dropna(subset=["coder2_statistic_value"])
if c.empty: raise SystemExit("second_coder_effects_sheet.csv is still empty")
x = e.merge(c.drop(columns=["authors", "year", "journal", "doi", "outcome_category", "study_id"]), on="effect_id"); num = lambda s: pd.to_numeric(s, errors="coerce")
first = num(x.stat_value).fillna(num(x.beta_se)); yes = lambda s: s.astype(str).str.strip().str.lower().eq("yes")
print(f"estimates recoded: {len(x)} of {len(e)}")
print(f"statistic within 1%: {((num(x.coder2_statistic_value) - first).abs() <= .01 * first.abs() + 1e-9).mean():.3f}")
print(f"sample size equal: {(num(x.coder2_sample_n) == num(x.sample_n)).mean():.3f}")
print(f"tone direction equal: {(yes(x.coder2_higher_values_mean_more_positive_tone) == (num(x.effect_sign_standardized) > 0)).mean():.3f}")
print(f"timing equal: {(yes(x.coder2_tone_before_outcome) == (x.horizon == 'Predictive')).mean():.3f}")
