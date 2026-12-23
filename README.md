# Media tone and financial markets in crises (2008-2026): coded effect sizes, screening log and code for a systematic review and meta-analysis

Data and code of a PRISMA 2020 review of 108 studies on media tone, investor behaviour and financial markets in crisis regimes, and of a three-level meta-analysis of 149 published estimates from 17 of them.

![Graphical abstract](output/figures/graphical_abstract.png)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25561311.svg)](https://doi.org/10.5281/zenodo.25561311)

## Status

Version 1.1.0, 23 December 2026. The review is not registered. Screening and coding were done once, with the assistance of a large language model, under the written criteria. Double screening and double coding are planned, and a later version may correct individual decisions or values. Please cite the version you use.

Changes since version 1.0.0: Karoubi and Seeballack (2026), whose only model interacts tone with geopolitical risk, moved from the baseline to the sensitivity checks; degrees of freedom reported for every specification; selection model, joint exclusions and contrasts inside single studies added; sheet for recoding the effect sizes added. No coded value changed. The protocol lists the changes as amendments A16 to A21.

## Main numbers

| Step | Count |
| :--- | :---: |
| Records from Scopus, Web of Science and OpenAlex | 444 |
| Unique records screened | 251 |
| Studies included | 108 |
| Published estimates coded | 193, from 22 studies |
| Baseline meta-analysis | 149 estimates, 17 studies |

| Pooled partial correlation with more positive tone | r | 95% interval | Studies |
| :--- | :---: | :---: | :---: |
| Returns | 0.100 | 0.021 to 0.177 | 14 |
| Returns, without Taffler et al. (2024) | 0.078 | 0.017 to 0.139 | 13 |
| Returns, tone measured before the return | 0.029 | 0.007 to 0.050 | 5 |
| Volatility | -0.042 | -0.089 to 0.004 | 7 |

Taffler et al. (2024) is a quarterly study with at most 14 observations per episode. Report the pooled return effect with and without it. Adding Karoubi and Seeballack (2026) gives 0.122, or 0.081 with an interval that includes zero if its tone scale runs opposite to the authors' wording. The estimate for tone measured before the return has fewer than four Satterthwaite degrees of freedom.

## Files

| Path | Content |
| :--- | :--- |
| `data/processed/meta_analysis_coding_template.csv` | The 193 coded estimates, each with its source table, statistic, degrees of freedom and flags |
| `data/processed/screened_included_corpus.csv` | The 108 included studies, their classification and their status in the meta-analysis |
| `data/processed/excluded_records_log.csv` | The 143 excluded records and the reason for each |
| `data/processed/merged_multidatabase_records.csv` | All 251 screened records with the decision |
| `data/processed/second_coder_blind_sheet.csv` | Sheet for a second screener, without decisions |
| `data/processed/second_coder_effects_sheet.csv` | Sheet for recoding the effect sizes, with the place of each estimate but no value |
| `data/processed/prisma_flow_counts.json` | Counts of the PRISMA flow |
| `data/raw/openalex_raw_records.csv` | OpenAlex records (CC0) |
| `data/raw/scopus_export.csv`, `data/raw/wos_export.csv` | Record identifiers, DOIs and titles only (see Licence) |
| `output/tables`, `output/figures` | All tables and figures |
| `protocol/review_protocol.md` | Search strings, criteria and the log of amendments |
| `protocol/coding_codebook.md` | Definition of every variable and the coding rules |
| `scripts/` | Code, numbered in order of use |

## Run

```
python3 scripts/05_merge_databases.py
Rscript scripts/03_meta_analysis_pipeline.R
python3 scripts/04_meta_analysis_pipeline.py
python3 scripts/07_figures.py
```

Tested with R 4.3.3 (metafor 4.4.0, clubSandwich 0.5.10) and Python 3 (pandas, numpy, scipy, matplotlib). Script 01 is the OpenAlex search. Script 04 checks the R results independently. Script 06 computes agreement once the two sheets of the second coder are filled in.

Colours keep one meaning in every figure: navy for the corpus and single studies, rust for crises, teal for tranquil periods, gold for pooled results.

## Licence

Code: MIT. Coded data, tables, figures and documentation: CC BY 4.0. OpenAlex data are CC0. Citation counts, author fields and abstracts from Scopus and Web of Science are not redistributed; the identifiers and the search strings in the protocol let subscribers rebuild the exports. No full text is included.

## Cite

Bousbia Laiche, R. (2026). *Media tone and financial markets in crises (2008-2026): coded effect sizes, screening log and code for a systematic review and meta-analysis* (Version 1.1.0) [Data set]. Zenodo. https://doi.org/10.5281/zenodo.25561311

The DOI 10.5281/zenodo.25561311 always leads to the latest version.

Author: Rabia Bousbia Laiche, University of El Oued, Algeria. ORCID [0000-0002-0150-4310](https://orcid.org/0000-0002-0150-4310). Contact: rabia-bousbia.laiche@univ-eloued.dz
