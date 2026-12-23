"""Figures 1 to 10 and the graphical abstract, drawn from the CSV and JSON files of this project.
Run: python scripts/07_figures.py   (colours and type are set in scripts/figure_style.py)"""
from pathlib import Path
import json, os, sys, numpy as np, pandas as pd
P = Path(__file__).resolve().parents[1]; sys.path.insert(0, str(P/"scripts"))
from figure_style import *
from matplotlib.patches import FancyBboxPatch, Rectangle
from matplotlib.lines import Line2D
apply(); T = P/"output/tables"; O = Path(os.environ.get("FIG_OUT", P/"output/figures"))
CHECK = globals().get("CHECK", lambda f, p: None)
def save(f, n, **k):
    f.savefig(O/f"{n}.png", metadata={"Software": None}, **k); f.savefig(O/f"{n}.svg", metadata={"Creator": None, "Date": None}, **k); CHECK(f, O/f"{n}.png"); plt.close(f)

# Figure 1: PRISMA 2020 flow
F = json.load(open(P/"data/processed/prisma_flow_counts.json")); i, d, e, m = F["identified"], F["duplicates"], F["excluded"], F["meta_module"]
f, ax = plt.subplots(figsize=(7.2, 7.0)); ax.set_xlim(-.5,101); ax.set_ylim(0,100); ax.axis("off")
def box(x,y,w,h,t,fc="white"):
    ax.add_patch(FancyBboxPatch((x,y),w,h,boxstyle="round,pad=0,rounding_size=0.8",fc=fc,ec=INK,lw=.9)); ax.text(x+1.6,y+h/2,t,va="center",ha="left",fontsize=7.6,linespacing=1.45,color=INK)
def arr(a,b): ax.annotate("",xy=b,xytext=a,arrowprops=dict(arrowstyle="-|>",lw=.9,color=INK,shrinkA=0,shrinkB=0))
for y,h,t in [(77,21,"Identification"),(41,34,"Screening"),(2,36,"Included")]:
    ax.add_patch(plt.Rectangle((0,y),4,h,fc=PAPER,ec="none")); ax.text(2,y+h/2,t,rotation=90,ha="center",va="center",fontsize=8,fontweight="bold",color=INK)
box(7,77,44,21,f"Records identified (n = {i['total']})\n  (search block 1 + block 2)\n  Scopus: {i['Scopus_block1_protocol_string']} + {i['Scopus_block2_amendment_A1']}\n  OpenAlex: {i['OpenAlex_block1']} + {i['OpenAlex_block2']}\n  Web of Science: {i['WoS_block1_protocol_string']} + {i['WoS_block2_amendment_A1']}")
box(57,80,43,15,f"Duplicates removed (n = {d['total']})\n  within Scopus: {d['within_Scopus']}\n  within OpenAlex: {d['within_OpenAlex']}\n  within Web of Science: {d['within_WoS']}\n  across databases: {d['across_databases']}")
ti = F["excluded_total"]-e["IC4"]; el = F["screened"]-ti; so = el-m["design_not_convertible"]; na = m["full_text_not_accessible"]
box(7,62,44,9,f"Records screened on title,\nabstract and keywords (n = {F['screened']})")
box(57,56.5,43,20,f"Records excluded (n = {ti})\n  EC1, no media construct: {e['EC1']}\n  EC2, no market outcome: {e['EC2']}\n  EC3, no crisis regime: {e['EC3']}\n  EC4, not a peer-reviewed\n  journal article: {e['EC4']}")
box(7,43.5,44,11,f"Eligible on abstract (n = {el})\n  Full texts sought: {so}\n  Full texts read: {so-na}")
box(57,42.5,43,11,f"Full texts not obtained: {na}\nExcluded at full text (n = {e['IC4']})\n  IC4, text not in English: {e['IC4']}")
box(7,28.5,44,8,f"Studies in the review and\nbibliometric corpus (n = {F['included']})",PALE)
box(57,24.5,43,14,f"Not entered in the meta-analysis:\n  design not convertible: {m['design_not_convertible']}\n  read, no codable tone estimate: {m['read_not_eligible']}\n  full text not obtained: {na}")
assert el-e["IC4"]==F["included"] and so-na==m["read_not_eligible"]+m["coded_baseline"]+m["coded_sensitivity"]+e["IC4"]
E = pd.read_csv(T/"meta_effects_computed.csv"); b = E[E.sensitivity_flag.fillna("").isin(["","supervised_tone"])]; r = b[b.outcome_category=="Returns"]; v = b[b.outcome_category=="Volatility"]
box(7,3.5,44,17,f"Baseline meta-analysis: {b.study_id.nunique()} studies\n  Returns: {r.study_id.nunique()} studies, {len(r)} estimates\n  Volatility: {v.study_id.nunique()} studies, {len(v)} estimates\nSensitivity only: {m['coded_sensitivity']} further studies","#F8E6BF")
for a,c in [((29,77),(29,71)),((29,62),(29,54.5)),((29,43.5),(29,36.5)),((29,28.5),(29,20.5)),((51,87.5),(57,87.5)),((51,66.5),(57,66.5)),((51,49),(57,49)),((51,32),(57,32))]: arr(a,c)
save(f,"fig1_prisma_2020_flow")

# Figure 2
y = pd.read_csv(T/"table1_annual_publications_2008_2026.csv"); f, ax = plt.subplots(figsize=(7.2,2.7))
ax.bar(y.year,y.publications,color=[NAVY if a>=2020 else GREY for a in y.year],width=.75)
assert y.publications.sum()==F["included"]
for a,n in zip(y.year,y.publications):
    if n: ax.text(a,n+.35,str(n),ha="center",fontsize=7)
ax.set_xticks(range(2008,2027,2)); ax.set_ylabel("Included studies"); ax.set_xlabel("Publication year"); ax.set_ylim(0,y.publications.max()*1.12); ax.set_yticks(range(0,21,5))
ax.set_title(f"{int(y[y.year>=2020].publications.sum())} of {int(y.publications.sum())} studies appeared from 2020 onward"); save(f,"fig2_publication_trend_2008_2026")

def hb(ax,lab,val,title,xl="Studies",cols=None):
    k=np.arange(len(lab))[::-1]; ax.barh(k,val,color=cols or NAVY,height=.68); ax.set_yticks(k,lab); ax.set_title(title); ax.set_xlabel(xl); ax.set_xlim(0,max(val)*1.14)
    for a,n in zip(k,val): ax.text(n+max(val)*.015,a,str(n),va="center",fontsize=7)
N={"COVID_19":"COVID-19","Multi_Crisis":"Several crises","Geopolitical_Energy":"Geopolitical, energy","GFC_Sovereign_Banking":"2008 crisis, sovereign, banking","Inflation_Monetary":"Inflation, monetary","News_media":"News media","Social_media":"Social media","News_and_social":"News and social","Search_attention":"Search attention","Ready_made_index":"Ready-made index","Classical_ML":"Classical machine learning","Deep_learning_LLM":"Deep learning, LLM","Human_or_event_coding":"Human or event coding","Search_volume":"Search volume","Spillover_Connectedness":"Spillovers","Herding_Behaviour":"Herding","Interest_Rates_Yields":"Interest rates","Bank_Stability_Systemic_Risk":"Bank and systemic risk","Crash_or_Crisis_Prediction":"Crash prediction","Not_applicable":"Not applicable (review)"}
g=lambda s:N.get(s,s)
j=pd.read_csv(T/"table2_top_journals.csv").head(10); c=pd.read_csv(T/"table3_crisis_regimes.csv")
f,a=plt.subplots(1,2,figsize=(6.4,3.1),gridspec_kw=dict(wspace=1.0,width_ratios=[1,1.1]))
short=j.journal.str.replace("International Review of Economics & Finance","Int. Rev. Economics & Finance").str.replace("International Journal of Finance & Economics","Int. J. Finance & Economics").str.replace("International Review of Financial Analysis","Int. Rev. Financial Analysis").str.replace("Research in International Business and Finance","Research in Int. Business & Finance").str.replace("The North American Journal of Economics and Finance","N. Am. J. Economics & Finance").str.replace("The Quarterly Review of Economics and Finance","Q. Rev. Economics & Finance")
hb(a[0],short,j.articles,"a  Leading journals"); hb(a[1],c.crisis_regime.map(g),c.articles,"b  Crisis regime"); save(f,"fig3_top_journals_and_crises")
f,a=plt.subplots(1,3,figsize=(7.2,2.9),gridspec_kw=dict(wspace=1.35))
for x,(t,k,n) in zip(a,[("table4_media_channels","media_channel","a  Media channel"),("table5_sentiment_methods","sentiment_method","b  Tone measure"),("table6_market_outcomes","outcome_category","c  Main outcome")]):
    q=pd.read_csv(T/f"{t}.csv"); hb(x,q[k].map(g),q.articles,n)
save(f,"fig4_channels_methods_outcomes")

S = pd.read_csv(T/"meta_overall_summary.csv"); B = pd.read_csv(T/"meta_publication_bias_fat_pet_peese.csv"); RB = pd.read_csv(T/"meta_robustness.csv").set_index("model")
L = pd.read_csv(T/"meta_leave_one_out.csv"); C = pd.read_csv(T/"meta_within_study_regime_contrast.csv"); G = pd.read_csv(T/"meta_study_aggregates.csv")
E["sensitivity_flag"] = E.sensitivity_flag.fillna(""); L["model"] = L.model.str.replace("Zhang et al.", "Zhang, F., et al."); G["study"] = G.study.str.replace("Zhang et al.", "Zhang, F., et al.")
def ci(m_, l, h): return f"{num(m_)} [{num(l)}, {num(h)}]"
def diamond(x, y, s, h=.38): x.fill([s.ci_lb, s.pooled_r, s.ci_ub, s.pooled_r], [y, y+h, y, y-h], fc=GOLD, ec=INK, lw=.7, zorder=5)
def pval(p): return "p < 0.001" if p < .001 else f"p = {p:.3f}"

# Figure 5: evidence map (crisis regime by main outcome)
A = pd.read_csv(P/"data/processed/screened_included_corpus.csv", encoding="utf-8-sig"); A = A[A.outcome_category != "Not_applicable"]
A["coded"] = A.meta_status.str.startswith("coded"); rows_ = ["COVID_19", "Multi_Crisis", "GFC_Sovereign_Banking", "Geopolitical_Energy", "Inflation_Monetary"]
cols_ = ["Returns", "Volatility", "Spillover_Connectedness", "Herding_Behaviour", "Interest_Rates_Yields", "Bank_Stability_Systemic_Risk", "Crash_or_Crisis_Prediction", "Liquidity"]
f, ax = plt.subplots(figsize=(7.2, 3.9)); K = 26
for a, r_ in enumerate(rows_):
    for c_, o in enumerate(cols_):
        q = A[(A.crisis_regime == r_) & (A.outcome_category == o)]; n, k = len(q), int(q.coded.sum())
        if a % 2 == 0 and c_ == 0: ax.axhspan(4-a-.5, 4-a+.5, color=PAPER, zorder=0)
        if not n: ax.plot(c_, 4-a, marker="_", color=GREY, ms=5, mew=.8); continue
        ax.scatter(c_, 4-a, s=K*n, color=PALE, ec=NAVY, lw=.7, zorder=2)
        if k: ax.scatter(c_, 4-a, s=K*k, color=NAVY, lw=0, zorder=3)
        ax.annotate(f"{n}" + (f" ({k})" if k else ""), (c_, 4-a), xytext=(np.sqrt(K*n)/2+2.5, 0), textcoords="offset points", va="center", fontsize=7)
ax.set_xlim(-.5, 7.75); ax.set_ylim(-.55, 4.6); ax.set_yticks(range(5), [g(x) for x in rows_[::-1]]); ax.xaxis.tick_top()
ax.set_xticks(range(8), ["Returns", "Volatility", "Spillovers", "Herding", "Interest\nrates", "Bank and\nsystemic risk", "Crash\nprediction", "Liquidity"])
for q in ax.spines.values(): q.set_visible(False)
ax.tick_params(length=0); ax.set_title("Evidence gathers in two cells; most crisis and outcome pairs hold few studies or none", pad=30)
ax.legend(handles=[Line2D([], [], marker="o", ls="", ms=7, mfc=PALE, mec=NAVY, label="Studies in the corpus"), Line2D([], [], marker="o", ls="", ms=7, color=NAVY, label="of which coded for the meta-analysis (in brackets)"), Line2D([], [], marker="_", ls="", ms=6, color=GREY, label="No study")], loc="upper center", bbox_to_anchor=(.45, -.01), ncol=3, handletextpad=.3)
save(f, "fig5_evidence_map")

# Figure 6: forest plots
nR = (G.outcome == "Returns").sum(); f, a = plt.subplots(2, 1, figsize=(6.85, 6.3), gridspec_kw=dict(height_ratios=[nR+2.6, 7+2.6], hspace=.33), sharex=True)
for x, o, s, t in [(a[0], "Returns", S.iloc[0], "a  Returns: positive on average, but it varies widely across studies"), (a[1], "Volatility", S.iloc[1], "b  Volatility: small negative effect, interval includes zero")]:
    q = G[G.outcome == o].sort_values("z").reset_index(drop=True); k = np.arange(len(q)); rr = np.tanh(q.z); lo, hi = np.tanh(q.z-1.96*q.se), np.tanh(q.z+1.96*q.se)
    for u in k[::2]: x.axhspan(u-.5, u+.5, color=PAPER, zorder=0)
    x.axvline(0, color=GREY, lw=.7); x.hlines(k, lo, hi, color=NAVY, lw=1); w = 1/q.se**2; x.scatter(rr, k, s=12+40*np.sqrt(w/w.max()), marker="s", color=NAVY, zorder=3)
    x.hlines(-1.5, s.pi_lb, s.pi_ub, color=INK, lw=.9, ls=(0, (2, 1.5))); diamond(x, -1.5, s)
    x.set_yticks(list(k)+[-1.5], [f"{n}, k = {c}" for n, c in zip(q.study, q.k)]+["Pooled effect"]); x.set_ylim(-2.3, len(q)-.4); x.set_xlim(-.45, 1.32); x.set_xticks(np.arange(-.4, 1.01, .2)); x.set_title(t)
    for yy, m_, l, h in list(zip(k, rr, lo, hi))+[(-1.5, s.pooled_r, s.ci_lb, s.ci_ub)]: x.text(1.31, yy, ci(m_, l, h), va="center", ha="right", fontsize=7)
a[1].set_xlabel("Partial correlation with more positive tone, 95% interval (dashed: 95% prediction interval)"); save(f, "fig6_forest_plot_studies")

# Figure 7: every specification
def spec(x, base, items, o, title, lim):
    x.axvspan(base.ci_lb, base.ci_ub, color=GOLD, alpha=.16, lw=0); x.axvline(base.pooled_r, color=GOLD, lw=1.4); x.axvline(0, color=INK, lw=.7)
    n = len(items)+2; diamond(x, n-1, base, .33); lab = ["Baseline"]; q = L[L.outcome == o]
    x.scatter(q.pooled_r, np.full(len(q), n-2), s=14, marker="|", color=NAVY, lw=1); lab.append(f"Leaving out one study at a time ({len(q)} runs)"); tx = [(n-1, base.p_value), (n-2, None)]
    for i_, (l, key) in enumerate(items):
        v_ = RB.loc[key]; y_ = n-3-i_; sig = v_.p_value < .05; low = v_.df_satt < 4
        x.hlines(y_, v_.ci_lb, v_.ci_ub, color=GREY if low else NAVY, lw=1); x.scatter(v_.pooled_r, y_, s=24, marker="o", fc=GREY if low else NAVY if sig else "white", ec=GREY if low else NAVY, lw=1, zorder=3); lab.append(f"{l} ({int(v_.n_studies)})"); tx.append((y_, -1 if low else v_.p_value))
    for y_, p_ in tx: x.text(1.01, y_, "df < 4" if p_ == -1 else pval(p_) if p_ is not None else (f"p = {q.p_value.min():.3f} to {q.p_value.max():.3f}" if (q.df_satt >= 4).all() else f"df < 4 in {(q.df_satt < 4).sum()} runs"), transform=x.get_yaxis_transform(), va="center", fontsize=6.6)
    x.set_yticks(range(n)[::-1], lab); x.set_ylim(-.7, n-.4); x.set_xlim(*lim); x.set_title(title)
f, a = plt.subplots(2, 1, figsize=(5.15, 6.9), gridspec_kw=dict(height_ratios=[19, 7], hspace=.22))
spec(a[0], S.iloc[0], [("Without Taffler et al. (2024)", "Returns, without Taffler et al. (quarterly, at most 14 observations)"), ("Without tone learned from market reactions", "Returns, without market-supervised tone"), ("Without either of these two", "Returns, without Taffler et al. and market-supervised tone"), ("Adding Karoubi and Seeballack (2026)", "Returns, adding Karoubi and Seeballack (interaction only)"), ("Adding the same study, sign reversed", "Returns, adding Karoubi and Seeballack with sign reversed"),
  ("Same period", "Returns, contemporaneous"), ("Same period, without Taffler et al. (2024)", "Returns, contemporaneous, without Taffler et al."), ("Tone first", "Returns, predictive (tone precedes return)"), ("Tone first, adding Chen et al. (2022)", "Returns, predictive, adding Chen et al. (N from calendar)"), ("Tone first, adding conditional lags", "Returns, predictive, adding conditional lags (Lee, Smales)"), ("Equities only", "Returns, equities only"), ("Regression estimates only", "Returns, regression estimates only"), ("Exact degrees of freedom only", "Returns, exact df only"), ("Approximated df set to N minus 2", "Returns, approximated df set to N - 2"), ("Approximated df, deduction doubled", "Returns, approximated df with twice the deduction"), ("Within-study correlation 0.3", "Returns, rho = 0.3"), ("Within-study correlation 0.8", "Returns, rho = 0.8")], "Returns", "a  Returns: always positive, close to zero when tone comes first", (-.11, .33))
spec(a[1], S.iloc[1], [("Adding Hsu et al. (2021) and Guo (2025)", "Volatility, adding Hsu et al. and Guo (N from calendar)"), ("Adding also Bai et al. (2025)", "Volatility, adding Hsu et al., Guo and Bai et al."), ("Regression estimates only", "Volatility, regression estimates only"), ("Within-study correlation 0.3", "Volatility, rho = 0.3"), ("Within-study correlation 0.8", "Volatility, rho = 0.8")], "Volatility", "b  Volatility: always negative, on the edge of significance", (-.14, .06))
a[1].set_xticks([-.12, -.08, -.04, 0, .04]); a[1].set_xlabel("Pooled partial correlation, 95% interval"); f.legend(handles=[Line2D([], [], marker="o", ls="", mfc=NAVY, mec=NAVY, ms=5, label="Interval excludes zero"), Line2D([], [], marker="o", ls="", mfc="white", mec=NAVY, ms=5, label="Interval includes zero"), Line2D([], [], marker="o", ls="", mfc=GREY, mec=GREY, ms=5, label="Fewer than 4 df"), Line2D([], [], marker="D", ls="", mfc=GOLD, mec=INK, ms=5, label="Baseline and its 95% interval")], loc="lower center", bbox_to_anchor=(.4, -.01), ncol=2, handletextpad=.3)
save(f, "fig7_specification_plot")

# Figure 8: timing of tone (one mark per published estimate)
X = E[(E.outcome_category == "Returns") & (~E.sensitivity_flag.isin(["N_not_reported", "interaction_only"]))]; rng = np.random.default_rng(2026)
f, ax = plt.subplots(figsize=(7.2, 3.2)); ax.axvline(0, color=INK, lw=.7)
gr = [(X[(X.horizon == "Contemporaneous")], "Returns, contemporaneous", "Tone and return in\nthe same period"), (X[(X.horizon == "Predictive") & (X.sensitivity_flag == "")], "Returns, predictive (tone precedes return)", "Tone precedes\nthe return"), (X[X.sensitivity_flag == "conditional_lag"], "Returns, predictive, adding conditional lags (Lee, Smales)", "Adding lags conditional\non same-day tone")]
for i_, (q, key, l) in enumerate(gr):
    y_ = 2-i_; v_ = RB.loc[key]; tf = q.study_id == "R206"; j_ = rng.uniform(.12, .36, len(q)); sz = 6+.9*np.sqrt(q.df)
    ax.scatter(q.pcc[~tf], (y_+j_)[~tf.values], s=sz[~tf], fc=NAVY, ec="white", lw=.3, alpha=.55, zorder=2)
    if tf.any(): ax.scatter(q.pcc[tf], (y_+j_)[tf.values], s=26, marker="^", fc="white", ec=NAVY, lw=.9, zorder=3)
    ax.hlines(y_-.08, v_.pi_lb, v_.pi_ub, color=INK, lw=.9, ls=(0, (2, 1.5))); ax.hlines(y_-.08, v_.ci_lb, v_.ci_ub, color=INK, lw=3.4, zorder=3); ax.scatter(v_.pooled_r, y_-.08, s=46, marker="D", fc=GOLD, ec=INK, lw=.8, zorder=5)
    ax.text(1.27, y_+.02, f"{ci(v_.pooled_r, v_.ci_lb, v_.ci_ub)}\n{int(v_.n_studies)} studies, {int(v_.k_estimates)} estimates", ha="right", va="center", fontsize=7, linespacing=1.4)
ax.set_yticks([2, 1, 0], [q[2] for q in gr]); ax.set_ylim(-.42, 2.55); ax.set_xlim(-.36, 1.29); ax.set_xticks(np.arange(-.2, 1.01, .2)); ax.set_xlabel("Partial correlation between more positive tone and returns")
ax.set_title("The association is far weaker once tone is measured before the return")
f.legend(handles=[Line2D([], [], marker="o", ls="", mfc=NAVY, mec="white", ms=6, alpha=.6, label="Published estimate (area grows with df)"), Line2D([], [], marker="^", ls="", mfc="white", mec=NAVY, ms=5.5, label="Taffler et al. (2024), quarterly"), Line2D([], [], marker="D", ls="", mfc=GOLD, mec=INK, ms=6, label="Pooled effect, 95% interval (bar) and prediction interval (dashed)")], loc="upper center", bbox_to_anchor=(.45, -.01), ncol=3, handletextpad=.3, columnspacing=1.2)
save(f, "fig8_timing_of_tone")

# Figure 9: funnel plots on Fisher's z
f, a = plt.subplots(1, 2, figsize=(7.2, 3.2), gridspec_kw=dict(wspace=.28))
for x, q, s, t, k, top, lim in [(a[0], r, S.iloc[0], "a  Returns", 0, .48, (-.9, 2.1)), (a[1], v, S.iloc[1], "b  Volatility", 3, .165, (-.45, .5))]:
    g_ = np.linspace(0, top, 50); x.fill_betweenx(g_, s.pooled_z-1.96*g_, s.pooled_z+1.96*g_, color=PAPER, lw=0, zorder=0)
    for reg in ("Mixed", "Crisis", "Tranquil"):
        mk, fc = MARK[reg]
        w = q[q.regime_state == reg]; x.scatter(w.yi, w.sei, s=17, marker=mk, fc=fc, ec="white", lw=.4, alpha=.9, label={"Mixed": "Mixed sample"}.get(reg, reg+" regime"), zorder=3)
    x.axvline(0, color=INK, lw=.7); x.axvline(s.pooled_z, color=GOLD, lw=1.6, label="Pooled effect"); x.set_ylim(top, -.004*top/.165); x.set_xlim(*lim); x.set_xlabel("Effect of more positive tone (Fisher's z)"); x.set_title(f"{t}: slope {num(B.FAT_slope[k], 2)}, {B.FAT_df[k]:.1f} df")
a[0].text(1.02, .37, "Taffler et al. (2024)", fontsize=7)
a[0].set_ylabel("Standard error"); f.legend(*a[1].get_legend_handles_labels(), loc="lower center", bbox_to_anchor=(.5, -.09), ncol=4, handletextpad=.3); save(f, "fig9_funnel_plot")

# Figure 10: crisis against tranquil within the same study
def regimes(x, q, lim, big=1.):
    for i_, d_ in enumerate(q.itertuples()):
        y_ = len(q)-1-i_
        for z_, s_, reg, off in [(d_.z_tranquil, d_.se_tranquil, "Tranquil", .13), (d_.z_crisis, d_.se_crisis, "Crisis", -.13)]:
            mk, c_ = MARK[reg]; x.hlines(y_+off, z_-1.96*s_, z_+1.96*s_, color=c_, lw=1.5*big, zorder=2); x.scatter(z_, y_+off, s=38*big**2, marker=mk, color=c_, zorder=3)
    x.axvline(0, color=INK, lw=.7); x.set_ylim(-.55, len(q)-.45); x.set_xlim(*lim)
f, a = plt.subplots(3, 1, figsize=(6.75, 3.9), gridspec_kw=dict(height_ratios=[2, 1, 1], hspace=.95))
for x, q, t, lim in [(a[0], C[C.study.str.contains("Garc|Xu")], "a  Returns, large samples: stronger in crises", (-.1, .15)), (a[1], C[C.study.str.contains("Dong")], "b  Returns, new listings: too imprecise to read", (-.1, .52)), (a[2], C[C.outcome == "Volatility"], "c  Volatility, sustainability news: present in calm periods only", (-.14, .07))]:
    regimes(x, q, lim); x.set_yticks(range(len(q))[::-1], q.study); x.set_title(t)
    for i_, d_ in enumerate(q.itertuples()): x.text(1.02, len(q)-1-i_, f"difference {num(d_.diff, 3)}\n{pval(d_.p)}", transform=x.get_yaxis_transform(), va="center", fontsize=7, linespacing=1.4)
a[2].set_xticks([-.1, -.05, 0, .05]); a[2].set_xlabel("Mean effect of more positive tone (Fisher's z), 95% interval; scales differ between panels")
f.legend(handles=[Line2D([], [], marker=MARK[k][0], color=MARK[k][1], lw=1.5, ms=5.5, label=k+" period") for k in ("Tranquil", "Crisis")], loc="lower center", bbox_to_anchor=(.45, -.09), ncol=2); save(f, "fig10_regime_contrast")

# Graphical abstract (Elsevier: at least 1328 x 531 pixels, readable at 13 x 5 cm)
f = plt.figure(figsize=(13.28, 5.31)); bg = f.add_axes([0, 0, 1, 1]); bg.axis("off"); bg.set_xlim(0, 100); bg.set_ylim(0, 100)
bg.add_patch(Rectangle((0, 86), 100, 14, color=NAVY)); bg.text(2.2, 92.6, "Does the tone of financial news move markets more in crises?", color="white", fontsize=25, fontweight="bold", va="center")
for x_, t in [(2.2, "1  The evidence"), (31.5, "2  Timing decides the size"), (66.5, "3  Stronger in crises: 2 of 3")]: bg.text(x_, 77.5, t, fontsize=19, fontweight="bold", color=NAVY, va="center")
for x_ in (29.3, 64.3): bg.plot([x_, x_], [8, 80], color=PALE, lw=2)
ba = b.study_id.nunique()
for n_, t, y_, wd in [(F["screened"], "records screened\nfrom 3 databases", 60, 25), (F["included"], "studies of crises", 39, 21), (ba, "studies pooled", 18, 13)]:
    bg.add_patch(FancyBboxPatch((2.2, y_-7.5), wd, 15, boxstyle="round,pad=0,rounding_size=1", fc=PALE if n_ != ba else GOLD, ec="none")); bg.text(3.4, y_, str(n_), fontsize=29, fontweight="bold", va="center"); bg.text(10.2 if n_ > 99 else 8.2, y_, t if n_ != ba else "pooled", fontsize=14.5, va="center", linespacing=1.15)
ax = f.add_axes([.435, .2, .185, .5])
for y_, key, l in [(1, "Returns, contemporaneous, without Taffler et al.", ""), (0, "Returns, predictive (tone precedes return)", "")]:
    s = RB.loc[key]; ax.hlines(y_, s.ci_lb, s.ci_ub, color=INK, lw=5); ax.scatter(s.pooled_r, y_, s=330, marker="D", fc=GOLD, ec=INK, lw=1.8, zorder=4); ax.text(max(s.pooled_r, .045), y_+.2, num(s.pooled_r), fontsize=21, fontweight="bold", ha="center")
ax.axvline(0, color=INK, lw=1.2); ax.set_xlim(-.03, .24); ax.set_ylim(-.45, 1.5); ax.set_yticks([1, 0], ["Same period", "Tone first"], fontsize=16.5); ax.tick_params(axis="x", labelsize=14); ax.tick_params(axis="y", length=0); ax.set_xticks([0, .1, .2]); ax.set_xlabel("Correlation with returns", fontsize=14.5)
ax = f.add_axes([.785, .2, .195, .46]); regimes(ax, C[C.study.str.contains("Garc|Xu")], (-.08, .115), 2.1); ax.set_yticks([1, 0], ["García\n(2013), US", "Xu et al.\n(2025), China"], fontsize=16.5); ax.tick_params(axis="x", labelsize=14); ax.tick_params(axis="y", length=0); ax.set_xticks([-.05, 0, .05, .1]); ax.set_xlabel("Effect of positive tone (z)", fontsize=14.5)
for reg, x_ in (("Tranquil", 79.5), ("Crisis", 90)): bg.scatter(x_, 70.5, s=150, marker=MARK[reg][0], color=MARK[reg][1]); bg.text(x_+1.4, 70.3, {"Tranquil": "Calm", "Crisis": "Crisis"}[reg], fontsize=16, color=MARK[reg][1], fontweight="bold", va="center")
bg.text(2.2, 3.2, "Bars are 95% intervals. Panel 2 leaves out one quarterly study with at most 14 observations. Panel 3: a third study is too imprecise to show.", fontsize=11.5, color="#5A6270")
with plt.rc_context({"savefig.bbox": "standard"}): f.savefig(O/"graphical_abstract.png", dpi=200, metadata={"Software": None})
plt.close(f)
print("figures written to", O)
