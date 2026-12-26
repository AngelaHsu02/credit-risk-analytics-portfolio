**English** | [繁體中文](README.zh-TW.md)

# 02 · Monthly income estimation for applicants without proof of income

> **Question:** Many auto-loan applicants (self-employed workers, cash earners) cannot document their
> income. How can the lender estimate monthly income consistently, so repayment capacity can be assessed?

## Model

A transparent rule-based model that underwriters can explain and IT can implement as a lookup:

```text
estimated income = base_wage[industry, gender] × (1 + age_effect[age band] + education_effect[level]) × 1.15
```

| Component | Source | Note |
|---|---|---|
| `base_wage` | Government earnings survey: average regular monthly earnings by industry and gender | Updated every year when the survey is published |
| `age_effect`, `education_effect` | Government survey of earnings by education level and age | Relative effects around the average |
| `1.15` | Ratio of total to regular earnings | Adds bonuses and overtime |

**Recalibration project (v1 → v2)**
- **Industry taxonomy.** Industry definitions differed across loan products, so they were unified (48 → 35 categories), aligned with the national industry classification, and every industry got its own gender split.
- **Age and education effects** were refreshed.
- **Validation** against applicant-declared income, segment by segment:
  - **Paired t-test**: is the estimate systematically different from declared income?
  - **Cohen's d** (mean difference / sd of differences): how large is the bias? This was the headline metric.
  - **One-way ANOVA of the error by industry**: which industries are over- or under-estimated?
- **Roll-out.** Shipped with an underwriter training guide and monthly monitoring of the "industry not provided" rate.

## Reproduction (synthetic)

`income_model.py` simulates 30k applicants whose true income follows the model structure plus individual
noise. Declared income is reported in brackets and top-coded at 80,000 TWD, like on the application form.
v1 reproduces the old taxonomy: some industries pooled, some without a gender split, and outdated age/education effects.

```bash
python income_model.py      # writes outputs/model_comparison.csv, industry_bias.png
```

| Model | Mean bias (TWD) | Cohen's d | RMSE (TWD) | MAE (TWD) | Paired t p-value | ANOVA F by industry |
|---|---|---|---|---|---|---|
| v1 rule-based (outdated) | 5,062 | 0.336 | 15,905 | 12,845 | < 0.001 | 655.5 |
| v2 rule-based (recalibrated) | 2,536 | 0.183 | 14,102 | 11,165 | < 0.001 | 175.2 |
| v1 on hold-out | 4,998 | 0.332 | 15,872 | 12,851 | < 0.001 | 209.9 |
| v2 on hold-out | 2,516 | 0.182 | 14,063 | 11,161 | < 0.001 | 57.5 |
| OLS log-income *(extension, hold-out)* | 135 | 0.010 | 13,077 | 10,504 | 0.325 | 3.4 |

![Bias by industry](outputs/industry_bias.png)

**Reading the results**
- Recalibration roughly halves the bias effect size (d 0.34 → 0.18) and reduces RMSE by 11%. Most of the gain comes from industries that had no gender split or were pooled under the old taxonomy.
- v2 is still significantly biased upwards, mainly in high-wage industries (Finance, IT). The cause is the 80,000 TWD top-code: declared income cannot exceed it, but the estimate can. The real project reached the same conclusion: the bias got smaller but stayed significant.
- **Extension (not part of the original model):** an OLS regression on log declared income removes the bias and makes industry differences non-significant. Its coefficients could replace the survey-based effects, at the cost of transparency and of depending on declared income, which applicants may overstate.

## Original outcome

- Estimation bias effect size (Cohen's d) **0.474 → 0.339, a 28% reduction**, validated by paired t-test and ANOVA on applicant data.
- Unified industry taxonomy and updated income estimates went live in the loan-origination system. They supported repayment-capacity assessment for applicants without proof of income.

## Original code

[`spss/`](spss) contains the original SPSS syntax (local paths removed):
- [`income_adjustment_2021.sps`](spss/income_adjustment_2021.sps): data cleaning, industry × gender base wages, age and education effects, v1 and v2 estimates, paired t-tests, ANOVA by industry and by channel
- [`paired_ttest_excluding_outliers.sps`](spss/paired_ttest_excluding_outliers.sps): robustness check with outlier industries removed
