"""Cohen's kappa and PABAK between the logged decisions and a second, blinded coder.

Fill coder2_decision in data/processed/second_coder_blind_sheet.csv with INCLUDE, EC1, EC2, EC3 or EC4
without looking at merged_multidatabase_records.csv, then run this script.
"""
from pathlib import Path
import pandas as pd
P = Path(__file__).resolve().parents[1] / "data/processed"
a = pd.read_csv(P / "merged_multidatabase_records.csv", encoding="utf-8-sig")[["record_id", "decision"]]; b = pd.read_csv(P / "second_coder_blind_sheet.csv", encoding="utf-8-sig")
m = a.merge(b[["record_id", "coder2_decision"]], on="record_id").dropna().astype({"coder2_decision": str}); m["coder2_decision"] = m.coder2_decision.str.strip().str.upper()
if m.empty: raise SystemExit("coder2_decision is still empty")
for name, f in [("include or exclude", lambda s: s == "INCLUDE"), ("all codes", lambda s: s)]:
    x, y = f(m.decision), f(m.coder2_decision); po = (x == y).mean(); pe = sum((x == c).mean() * (y == c).mean() for c in set(x) | set(y))
    print(f"{name}: n = {len(m)}, agreement = {po:.3f}, kappa = {(po - pe) / (1 - pe):.3f}" + (f", PABAK = {2 * po - 1:.3f}" if name[0] == "i" else ""))
