"""Merge the OpenAlex, Scopus and Web of Science exports, remove duplicates and check the PRISMA counts.

Matching order: OpenAlex id, DOI, normalised title, then title prefix (subtitles are sometimes
dropped by one database). Screening decisions are read from data/processed; they are not automated.
Run: python scripts/05_merge_databases.py
"""
from pathlib import Path
import json, re, pandas as pd
P = Path(__file__).resolve().parents[1]
o = pd.read_csv(P / "data/raw/openalex_raw_records.csv", encoding="utf-8-sig"); s = pd.read_csv(P / "data/raw/scopus_export.csv", encoding="utf-8-sig"); w = pd.read_csv(P / "data/raw/wos_export.csv", encoding="utf-8-sig")
norm = lambda t: re.sub(r"[^a-z0-9]", "", str(t).lower()); doi = lambda x: re.sub(r"^https?://doi.org/", "", str(x).lower()) if pd.notna(x) else ""
seen, uniq, dup_o = {}, 0, 0
for r in o.itertuples():
    k = [r.openalex_id, doi(r.doi), norm(r.title)]
    if any(x and x in seen for x in k): dup_o += 1; continue
    uniq += 1; seen.update({x: 1 for x in k if x})
cross, hits, within = 0, {}, {}
for name, x in (("Scopus", s), ("WoS", w)):
    hits[name] = int(x.query_block.str.count("B").sum()); within[name] = hits[name] - len(x); new = []
    for r in x.itertuples():
        n, dd = norm(r.title), doi(r.doi)
        if (dd and dd in seen) or n in seen or (len(n) > 40 and any(len(k) > 40 and (n.startswith(k) or k.startswith(n)) for k in seen)): cross += 1
        else: uniq += 1
        new += [dd, n]
    seen.update({k: 1 for k in new if k})
inc = pd.read_csv(P / "data/processed/screened_included_corpus.csv", encoding="utf-8-sig"); exc = pd.read_csv(P / "data/processed/excluded_records_log.csv", encoding="utf-8-sig")
F = json.load(open(P / "data/processed/prisma_flow_counts.json"))
D = F["duplicates"]
got = dict(identified=len(o) + sum(hits.values()), within_openalex=dup_o, within_scopus=within["Scopus"], within_wos=within["WoS"], across=cross, screened=uniq, excluded=len(exc), included=len(inc)); print(got)
assert got == dict(identified=F["identified"]["total"], within_openalex=D["within_OpenAlex"], within_scopus=D["within_Scopus"], within_wos=D["within_WoS"], across=D["across_databases"], screened=F["screened"], excluded=F["excluded_total"], included=F["included"])
print("PRISMA counts reproduced")
