# Data Extraction & Meta-Analysis Codebook

This codebook defines every field required in `data/processed/meta_analysis_coding_template.csv` when extracting empirical estimates from full-text PDFs of included studies.

| Column Name | Type | Allowed Values / Description |
| :--- | :--- | :--- |
| `study_id` | String | Unique identifier (`R001` to `R251`) matching `data/processed/screened_included_corpus.csv` |
| `effect_id` | String | Unique estimate ID within study (e.g., `R001_E01`) for multilevel clustering |
| `authors` | String | First author et al. (e.g., `Garcia, 2013`) |
| `year` | Integer | Publication year (`2008`–`2026`) |
| `journal` | String | Full journal title |
| `doi` | String | Digital Object Identifier |
| `journal_tier` | Categorical | `Q1_TopFinance`, `Q1_Finance`, `Q1_MediaComm`, `Q2_Other` |
| `crisis_regime` | Categorical | `GFC_2008`, `Eurozone_Debt`, `COVID_19`, `Inflation_Monetary_2022_2026`, `Banking_2023`, `Geopolitical_Energy`, `Multi_Crisis` |
| `market_type` | Categorical | `Developed`, `Emerging`, `Global_Mixed` |
| `asset_class` | Categorical | `Equities`, `Bonds_Sovereign`, `Energy_Commodities`, `FX`, `Crypto`, `Multi_Asset` |
| `media_channel` | Categorical | `Legacy_Financial_Press`, `General_News`, `Social_Media`, `News_Wire_Algorithmic`, `Hybrid_MultiChannel` |
| `sentiment_method` | Categorical | `Lexicon_Dictionary`, `Classical_ML`, `DeepLearning_Transformer_LLM`, `Commercial_Index_RavenPack`, `Human_Content_Analysis` |
| `outcome_category` | Categorical | `Returns`, `Volatility`, `Crash_Risk`, `Liquidity_Volume`, `Herding_Behavior`, `Spillover_Connectedness`, `Inflation_Expectations` |
| `frequency` | Categorical | `Intraday`, `Daily`, `Weekly`, `Monthly`, `Quarterly` |
| `endogeneity_control` | Binary (`0`/`1`) | `1` if study employs IV/2SLS, DiD, high-frequency event identification, or structural VAR/exogenous shock; `0` otherwise |
| `sample_n` | Integer | Number of observations ($N$) in the regression/test |
| `df` | Integer | Degrees of freedom ($N - k - 1$); if unreported, approximate as $N - 10$, or subtract the parameters that the model description lists, and flag |
| `stat_type` | Categorical | `t_stat`, `z_stat`, `r_corr`, `beta_se`, `F_stat`, `p_value` (exact two-sided p with the sign of the coefficient) |
| `stat_value` | Float | Raw reported test statistic (signed so positive = expected directional effect, or raw sign documented in `effect_direction`) |
| `beta_coef` | Float | Raw regression coefficient (optional if `t_stat` is reported) |
| `beta_se` | Float | Standard error of regression coefficient (optional if `t_stat` is reported) |
| `effect_sign_standardized` | Integer (`+1`/`-1`) | Orients the **tone** variable only: `+1` if larger values mean more positive tone, `-1` if larger values mean more negative tone. The outcome is never reversed, so a calming effect of positive tone on volatility stays negative |
| `quality_score_10` | Integer (`0`–`10`) | Sum of the 5-dimension methodological quality rubric in `review_protocol.md` |
| `notes` | String | Table number, model specification, and any coder remarks |
| `regime_state` | Categorical | `Crisis`, `Tranquil`, `Mixed` (sample covers both without separating them) |
| `horizon` | Categorical | `Predictive` (tone measured before the outcome), `Contemporaneous` |
| `tone_polarity` | Categorical | `net`, `negative`, `positive` |
| `df_basis` | Categorical | `exact` (from reported N and parameters), `approx` (reconstructed; the note says how) |
| `sensitivity_flag` | Categorical | empty (baseline), `N_not_reported`, `common_regressor` or `interaction_only` (sensitivity only), `supervised_tone` (baseline, dropped in one check), `conditional_lag` (lagged tone from a model that also holds same-day tone, used in one check) |
| `sample_id` | String | Estimates with the same value share observations and are treated as correlated; different values mark disjoint samples |

## Rules

1. Never infer a value from significance stars. An estimate without a standard error, t, z, exact p or r is not coded.
2. Do not code a cell whose coefficient, standard error and p-value contradict each other. Record it in the notes.
3. Record the table, column and row of every estimate in `notes`.
4. If N is not reported, derive it from the sample dates and set `sensitivity_flag` to `N_not_reported`. If r and t are both reported, the degrees of freedom follow from them (`df_basis` = `approx`).
5. A second coder repeats the coding from the source tables without seeing the first coder's values.
6. If the only model interacts tone with a continuous variable, set `sensitivity_flag` to `interaction_only`. Models with separate tone coefficients per regime are not affected.
