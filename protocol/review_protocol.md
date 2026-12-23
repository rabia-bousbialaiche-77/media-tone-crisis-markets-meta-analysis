# Review Protocol (PRISMA 2020)

**Registration status:** not registered. The database search was run on the date of this protocol. This file is deposited after the search and the first analysis; the amendments are listed in Section 8.

**Title:** Media Sentiment, Investor Behavior, and Financial Market Efficiency in Crisis Regimes: A PRISMA Systematic Review and Meta-Analysis (2008–2026)  
**Protocol Standard:** PRISMA-P 2015 / PRISMA 2020 Statement (Page et al., 2021) & Meta-Analysis Reporting Standards (MARS / Havránek et al., 2020 economics meta-analysis guidelines)  
**Date of Protocol Design:** 2026-12-22  

---

## 1. Research Objectives & Questions

This systematic review and quantitative meta-analysis synthesizes global empirical research published between **2008 and 2026** investigating how financial and digital media sentiment shapes investor behavior and financial market efficiency during crisis regimes.

### Primary Research Questions
- **RQ1 (Evolution & Intellectual Structure):** How has scholarly research on media sentiment, investor behavior, and financial markets during crises evolved from 2008 to 2026 in terms of publication volume, leading journals, citation networks, crisis coverage, and methodological shifts (from lexicon-based counts to FinBERT/LLMs)?
- **RQ2 (Pooled Effect Size & Market Outcomes):** What is the direction and magnitude of the pooled empirical effect of media sentiment on (a) asset returns, (b) market volatility and crash risk, (c) trading volume and liquidity, and (d) investor herding and risk aversion during crisis regimes?
- **RQ3 (Sources of Heterogeneity: Meta-Regression):** To what extent do effect sizes vary across (a) **crisis typology** (2008 GFC, sovereign debt, COVID-19, banking/liquidity crises, geopolitical/energy & inflation shocks), (b) **media channel** (legacy financial press vs. social/digital media vs. automated/algorithmic news), (c) **sentiment extraction method** (lexicon/dictionary vs. classical ML vs. transformer/LLM models), and (d) **market development** (developed vs. emerging markets)?
- **RQ4 (Endogeneity, Efficiency & Future Agenda):** How rigorously do existing studies address reverse causality between market crashes and media tone, what are the implications for the Adaptive Markets Hypothesis (AMH) and Narrative Economics, and what critical gaps remain for 2026–2030?

---

## 2. Conceptual Framework (PECO)

| Element | Specification |
| :--- | :--- |
| **P (Population / Markets)** | Global financial markets (equities, sovereign/corporate bonds, commodities/energy, FX, crypto-assets) and market participants (institutional and retail investors) across developed and emerging economies. |
| **E (Exposure / Media Construct)** | Financial journalism, mainstream news media, digital/social media sentiment, news tone, media coverage intensity, news-based uncertainty/geopolitical risk narratives, and automated/algorithmic financial news. |
| **C (Context / Comparator)** | Crisis regimes (2008 Global Financial Crisis, Eurozone Sovereign Debt Crisis, COVID-19 pandemic shock, 2022–2026 inflation/monetary tightening shocks, 2023 regional banking stress, and geopolitical/energy chokepoint crises such as the Strait of Hormuz and Ukraine/Red Sea shocks), compared where available against non-crisis/normal market regimes. |
| **O (Outcomes)** | Asset returns, return predictability/reversals, realized/implied volatility, stock price crash risk, market liquidity/bid-ask spreads, trading volume, investor herding, investor trust/risk aversion, and cross-market spillover/connectedness. |

---

## 3. Database Search Strategy (Exact Reproducible Boolean Strings)

### 3.1 Primary Databases
1. **Scopus** (Elsevier): primary multidisciplinary & finance index
2. **Web of Science Core Collection** (SSCI & ESCI): high-impact finance & communication index
3. **OpenAlex** (Open scholarly graph: executed programmatically in this workspace for full open reproducibility and verification)
4. **ScienceDirect / EBSCO Business Source Complete** (supplementary verification & backward/forward snowballing)

### 3.2 Scopus Search String (`TITLE-ABS-KEY`)
```text
TITLE-ABS-KEY (
  ( "media sentiment" OR "news sentiment" OR "media tone" OR "news tone"
    OR "financial media" OR "financial news" OR "financial journalism"
    OR "business press" OR "newspaper sentiment" OR "social media sentiment" )
  AND
  ( "financial crisis" OR "market crisis" OR "banking crisis" OR "systemic crisis"
    OR "sovereign debt crisis" OR "recession" OR "COVID-19" OR "pandemic"
    OR "geopolitical risk" OR "energy crisis" OR "inflation shock" OR "market panic"
    OR "Strait of Hormuz" OR "oil shock" )
  AND
  ( "stock market" OR "financial markets" OR "stock returns" OR "market volatility"
    OR "market efficiency" OR "investor sentiment" OR "investor behavior"
    OR "investor trust" OR "herding" OR "crash risk" OR "market liquidity"
    OR "volatility spillover" OR "connectedness" )
)
AND PUBYEAR > 2007 AND PUBYEAR < 2027
AND ( LIMIT-TO ( DOCTYPE , "ar" ) OR LIMIT-TO ( DOCTYPE , "re" ) )
AND ( LIMIT-TO ( LANGUAGE , "English" ) )
AND ( LIMIT-TO ( SUBJAREA , "ECON" ) OR LIMIT-TO ( SUBJAREA , "BUSI" ) OR LIMIT-TO ( SUBJAREA , "SOCI" ) OR LIMIT-TO ( SUBJAREA , "DECI" ) )
```

### 3.3 Web of Science Core Collection Search String (`TS=`)
```text
TS=(
  ("media sentiment" OR "news sentiment" OR "media tone" OR "news tone"
   OR "financial media" OR "financial news" OR "financial journalism"
   OR "business press" OR "newspaper sentiment" OR "social media sentiment")
  AND
  ("financial crisis" OR "market crisis" OR "banking crisis" OR "systemic crisis"
   OR "sovereign debt crisis" OR "recession" OR "COVID-19" OR "pandemic"
   OR "geopolitical risk" OR "energy crisis" OR "inflation shock" OR "market panic"
   OR "Strait of Hormuz" OR "oil shock")
  AND
  ("stock market" OR "financial markets" OR "stock returns" OR "market volatility"
   OR "market efficiency" OR "investor sentiment" OR "investor behavior"
   OR "investor trust" OR "herding" OR "crash risk" OR "market liquidity"
   OR "volatility spillover" OR "connectedness")
)
```
*Filters:* Publication Years = `2008–2026`; Document Types = `Article` or `Review Article`; Language = `English`; Editions = `SSCI`, `ESCI`.

### 3.4 OpenAlex API Query (Programmatically Executed)
Implemented in `scripts/01_openalex_prisma_harvest.ps1` with `type:article`, `language:en`, `publication_year:2008-2026`, and exact concept/journal verification logged in `data/raw/` and `data/processed/`.

---

## 4. Eligibility Criteria (Inclusion & Exclusion)

### Inclusion Criteria
1. **IC1 (Substantive Relevance):** Examines an explicit empirical or theoretical link between media/news constructs (sentiment, tone, coverage intensity, framing, or digital/social media news) and financial market outcomes or investor behavior.
2. **IC2 (Crisis Context):** Explicitly investigates one or more financial, economic, banking, pandemic, inflationary, energy, or geopolitical crisis regimes (or compares crisis vs. non-crisis regimes).
3. **IC3 (Publication Type):** Peer-reviewed journal articles published (or in press/online first) between **January 1, 2008 and December 2026**.
4. **IC4 (Language):** Written in English (ensuring consistent indexing across global Q1 databases without regional coverage bias).
5. **IC5 (Meta-Analysis Sub-Sample Eligibility):** For inclusion in the quantitative meta-analysis module, primary studies must report extractable statistical estimates ($r$, $t$-statistic, $z$-statistic, $F$-statistic, standardized $\beta$, or partial correlation with degrees of freedom $df$ / sample size $N$).

### Exclusion Criteria
1. **EC1 (No Media Construct):** Studies analyzing investor sentiment exclusively via market-based proxies (e.g., Baker–Wurgler index, put-call ratio, VIX) without any textual/media variable.
2. **EC2 (No Financial Market/Investor Outcome):** Purely political, public-health, or general media-framing studies with no financial market or investor-behavior outcome.
3. **EC3 (Non-Crisis Focus Only):** Studies strictly analyzing tranquil/normal periods without crisis-regime analysis or crisis interaction terms.
4. **EC4 (Non-Peer-Reviewed / Grey Literature):** Conference abstracts without full papers, newspaper editorials, blog posts, book reviews, theses, or unrefereed preprints (tracked separately for publication-bias sensitivity checks only).
5. **EC5 (Insufficient Empirical Detail for Quantitative Synthesis):** Studies lacking verifiable sample sizes or regression standard errors are retained in the qualitative/bibliometric synthesis but excluded from pooled effect-size estimation.

---

## 5. Screening, Quality Appraisal & Inter-Coder Reliability

1. **Deduplication:** Automated DOI matching + fuzzy title/author/year matching.
2. **Two-Stage Screening:**
   - *Stage 1:* Title and abstract screening by two independent coders (or primary coder + verified rule-based/LLM pre-screen audited by human reviewers). Target inter-coder reliability: **Cohen's $\kappa \ge 0.80$**.
   - *Stage 2:* Full-text eligibility assessment with explicit exclusion reasons logged per PRISMA 2020.
3. **Quality & Endogeneity Appraisal Rubric (0–10 Scale adapted for Finance Empirical Studies):**
   - Clear definition and validation of media sentiment measure (0–2 pts)
   - Explicit crisis window identification / regime-switching specification (0–2 pts)
   - Endogeneity / reverse causality mitigation (IV, DiD, high-frequency timestamps, Granger/TVP-VAR, exogenous shocks) (0–2 pts)
   - Robustness checks (alternative sentiment proxies, subsamples, out-of-sample tests) (0–2 pts)
   - Transparent reporting of sample size, standard errors, and economic significance (0–2 pts)

---

## 6. Quantitative Meta-Analysis & Meta-Regression Specification

Following **Stanley & Doucouliagos (2012)** and **Havránek et al. (2020)** (*Journal of Economic Surveys* meta-analysis reporting guidelines):

1. **Effect Size Harmonization (Partial Correlation Coefficient, PCC):**
   $$r_{ij} = \frac{t_{ij}}{\sqrt{t_{ij}^2 + df_{ij}}}, \qquad SE(r_{ij}) = \sqrt{\frac{1 - r_{ij}^2}{df_{ij}}}$$
   Transformed via **Fisher's $z$** for variance stabilization:
   $$z_{ij} = \frac{1}{2}\ln\!\left(\frac{1 + r_{ij}}{1 - r_{ij}}\right), \qquad V(z_{ij}) = \frac{1}{N_{ij} - 3}$$
2. **Pooled Estimation:** Hierarchical / Multilevel **Random-Effects Model (REML)** accounting for multiple estimates nested within the same study (study-level clustering), reporting Cochran's $Q$, Higgin's $I^2$, and $\tau^2$.
3. **Publication Bias Diagnostics:**
   - Funnel Plot asymmetry inspection
   - **FAT–PET–PEESE** (*Funnel Asymmetry Test – Precision-Effect Test – Precision-Effect Estimate with Standard Error*) regression:
     $$r_{ij} = \beta_0 + \beta_1 \cdot SE(r_{ij}) + \varepsilon_{ij}$$
   - Trim-and-Fill sensitivity check & Egger's regression intercept test.
4. **Moderator Meta-Regression:**
   $$z_{ij} = \alpha + \gamma_1 \text{CrisisType}_{ij} + \gamma_2 \text{MediaChannel}_{ij} + \gamma_3 \text{NLPMethod}_{ij} + \gamma_4 \text{MarketType}_{ij} + \gamma_5 \text{EndogeneityControl}_{ij} + \gamma_6 \text{JournalTier}_{ij} + u_j + e_{ij}$$

---

## 8. Amendments made during the review (A1 to A15 on 22 December, A16 to A21 on 23 December 2026)

| No. | Change | Reason | Made after seeing results? |
| :--- | :--- | :--- | :--- |
| A1 | Second Scopus block added: ("media sentiment" OR "news sentiment" OR "media coverage" OR "financial media" OR "financial news" OR "news tone") AND ("geopolitical risk" OR "energy crisis" OR "oil shock" OR "inflation" OR "monetary policy" OR "Strait of Hormuz" OR "crude oil") AND ("stock market" OR "financial markets" OR "volatility" OR "investor sentiment" OR "inflation expectations" OR "spillover" OR "connectedness"), with the limits of Section 3.2 | OpenAlex had been searched with this block and Scopus had not | No |
| A2 | Web of Science Core Collection added after the first round of analysis, with the string of Section 3.3 and the block of A1, all editions. It returned 53 and 40 records, 26 of them new, and 9 studies were included | Access through the national subscription was found later the same day | Yes, a first set of pooled results on 12 return studies existed |
| A3 | All records screened again on title, abstract and keywords, replacing the keyword-rule screening of version 1 | The rule kept records outside the criteria and dropped some inside them | No |
| A4 | EC3 applied strictly: a crisis mentioned only as motivation does not qualify. Household inflation expectations do not count as a market or investor outcome | The criteria left both points open | No |
| A5 | Screening and coding done once, with the assistance of a large language model | No second coder was available. Two-coder screening remains required before submission | Not applicable |
| A6 | Only measures of tone enter the pooled analysis. Coverage volume, attention and uncertainty indices do not | They measure other constructs | No |
| A7 | Returns and volatility are never pooled together | The expected signs are opposite | No |
| A8 | Sampling variance of Fisher's z is 1/(df - 1), not 1/(N - 3) | The estimates are partial correlations | No |
| A9 | Correlated and hierarchical effects model with within-sample correlation 0.6 (0.3 and 0.8 as checks), CR2 errors and Satterthwaite degrees of freedom | Several estimates share one sample | The model, no. The treatment of disjoint sub-samples as independent was corrected after a first run |
| A10 | Funnel regressions run on Fisher's z. Trim-and-fill and the separate Egger intercept test dropped | Both assume independent estimates | No |
| A11 | Moderators entered one at a time. Joint meta-regression and journal tier dropped | Too few studies | Yes, the number of studies was known |
| A12 | Sensitivity analyses for Karoubi and Seeballack (2026) and Liebmann et al. (2016), and within-study crisis contrasts, added. Lagged tone from models that also hold same-day tone kept out of the baseline and used as a check | Undocumented tone scale, tone learned from returns, and few studies with both regimes | Yes, exploratory |
| A13 | The 41 studies left at full-text assessment were read. One entered the baseline (Taffler et al., 2024), two entered sensitivity checks (Chen et al., 2022; Guo, 2025), 29 held no codable tone estimate, one uses an event-study design and seven full texts could not be obtained | Completion of the full-text stage | Yes, the pooled results on 14 return studies existed. The coding rules were not changed, and the pooled results are given with and without Taffler et al. (2024) |
| A14 | One study (R194) excluded because its full text is in Hungarian (IC4). Titles and abstracts had been in English | Found at full-text reading | Yes. Its only codable estimate, for volatility, was seen before the exclusion |
| A15 | Studies that do not report N enter sensitivity checks only, with N derived from the sample dates. Quarterly added to the frequency codes | Three such studies | The rule was first used for Hsu et al. (2021), in the first round |
| A16 | Studies whose only model interacts tone with a continuous variable enter sensitivity checks only. Karoubi and Seeballack (2026) moved out of the baseline, which now holds 17 studies and 149 estimates | Comment on the manuscript: the coefficient is conditional and the direction of the scale is unconfirmed | Yes. The pooled return correlation falls from 0.122 to 0.100. Both are reported |
| A17 | p-values with fewer than four Satterthwaite degrees of freedom are not printed in any table; degrees of freedom added to the tables | The rule had been applied to the moderators only | Yes |
| A18 | Added: step-function selection model on one aggregate per study, funnel regressions without Taffler et al. (2024), joint removal of Taffler et al. (2024) and market-supervised tone, and two changes of the deduction behind approximated degrees of freedom | Comment on the manuscript | Yes, exploratory |
| A19 | Added: contrasts inside single studies for timing (Lee, 2020; Liebmann et al., 2016; Smales, 2014) and for polarity (García, 2013; Taffler et al., 2024; Smales, 2014) | The contrasts between studies are confounded by design | Yes, exploratory |
| A20 | Propositions reworded: P2 compares negative with positive tone, P3 has a direction, timing (P6) is separated from causal identification (P7) | Comment on the manuscript | Yes |
| A21 | The study excluded for its language (R194) is counted at the full-text stage of the flow diagram. A sheet for recoding the effect sizes added for the second coder | PRISMA 2020; two-coder extraction | Not applicable |
