<div align="center">

**English** | [繁體中文](README.zh-TW.md)

# Credit Risk Analytics Portfolio

**Four consumer-lending risk projects from my time as a Data Analyst in auto-finance credit risk, rebuilt end to end with synthetic data.**

![Python](https://img.shields.io/badge/python-3.14-3776AB?logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-3.1-150458?logo=pandas&logoColor=white)
![statsmodels](https://img.shields.io/badge/statsmodels-0.15-4B8BBE)
![SPSS](https://img.shields.io/badge/original-SPSS%20%7C%20Excel%20VBA-052FAD)
[![CI](https://github.com/AngelaHsu02/credit-risk-analytics-portfolio/actions/workflows/ci.yml/badge.svg)](https://github.com/AngelaHsu02/credit-risk-analytics-portfolio/actions/workflows/ci.yml)

[Projects](#projects) · [Quick start](#quick-start) · [Data & confidentiality](#data--confidentiality) · [Skills](#skills)

</div>

---

## Context

**Data Analyst, Risk Management Dept., Hotai Finance Corp.** (Taiwan, auto & motorcycle instalment lending) · Nov 2020 – May 2022

The work covered credit policy analysis, income estimation for applicants without proof of income,
recurring risk reporting, and a used-car valuation prototype. The original projects used SPSS and Excel
(pivot tables, VBA). This repository re-implements the **methods** in Python on
**synthetic data**, so every step can be run, inspected and tested.

## Projects

| # | Project | Business question | Methods | Original outcome |
|---|---|---|---|---|
| 01 | [Automated credit review](01-automated-credit-review) | How far can the scorecard cutoff be lowered so more applications skip manual review without exceeding risk appetite? | Score-band analysis, expected vs worst-case bad rate, vintage-based risk appetite, risk-rule overlay | Auto-review coverage **+20%**, review time **−79 min/case**, review efficiency **+35%** |
| 02 | [Monthly income estimation](02-monthly-income-estimation) | How can an applicant's monthly income be estimated when no proof of income is provided? | Rule-based model on public wage statistics, paired t-test, Cohen's d, one-way ANOVA; OLS extension | Estimation bias (Cohen's d) **0.47 → 0.34 (−28%)**; rolled out to the loan-origination system |
| 03 | [Risk reporting automation](03-risk-reporting-automation) | How can daily, monthly and quarterly risk reporting run faster with consistent KRI alerts? | KRI tolerance bands (μ±1σ / μ±2σ), annual vs rolling calibration, roll rates, approval-rate reports | Report preparation time **−75%**; 10+ application-quality KPIs |
| 04 | [Used-car price model](04-used-car-price-model) | Can a statistical model replace printed used-car price guides for collateral valuation? | Hedonic OLS regression, dummy coding, VIF diagnostics, mean-centering, Excel VBA data prep | **Exploratory prototype, not deployed**; see lessons learned |

"Original outcome" is what the real projects achieved. The synthetic reproductions show the method, not those exact numbers.

## Highlights

<table>
<tr>
<td width="50%"><img src="01-automated-credit-review/outputs/cutoff_tradeoff.png" alt="Cutoff trade-off"><br><sub><b>01</b> Coverage vs bad rate: the cutoff is the widest coverage whose worst case stays within risk appetite.</sub></td>
<td width="50%"><img src="03-risk-reporting-automation/outputs/kri_threshold_methods.png" alt="KRI thresholds"><br><sub><b>03</b> Rolling thresholds chase a shock and go blind afterwards; annual thresholds hold.</sub></td>
</tr>
<tr>
<td><img src="02-monthly-income-estimation/outputs/industry_bias.png" alt="Income bias by industry"><br><sub><b>02</b> Estimation bias by industry before and after recalibration.</sub></td>
<td><img src="04-used-car-price-model/outputs/holdout_pred_vs_actual.png" alt="Car price hold-out"><br><sub><b>04</b> Hold-out fit of the final hedonic model (synthetic guide-book data).</sub></td>
</tr>
</table>

## Quick start

```bash
git clone https://github.com/AngelaHsu02/credit-risk-analytics-portfolio.git
cd credit-risk-analytics-portfolio
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt

python 01-automated-credit-review/credit_review.py
python 02-monthly-income-estimation/income_model.py
python 03-risk-reporting-automation/risk_reports.py --month 2022-04
python 04-used-car-price-model/car_price_model.py
pytest -q                                              # 11 tests on the analytical logic
```

Each script generates its own seeded synthetic data and writes tables and charts to its `outputs/` folder in a few seconds.

## Repository layout

```text
.
├── 01-automated-credit-review/     credit_review.py  · outputs/
├── 02-monthly-income-estimation/   income_model.py   · outputs/ · spss/   (original syntax)
├── 03-risk-reporting-automation/   risk_reports.py   · outputs/           (Excel report + charts)
├── 04-used-car-price-model/        car_price_model.py · outputs/ · spss/ · vba/  (original code)
├── tests/                          pytest suite
└── .github/workflows/ci.yml        runs tests and every analysis on each push
```

## Data & confidentiality

- **No company data is included.** Every dataset is simulated at runtime with a fixed seed.
- In the Python reproductions, thresholds, scorecard cutoffs, wage tables and coefficients are **illustrative**. They are not the company's credit policy or model parameters.
- Internal documents (policy memos, SOPs, management reports) are not reproduced. Only the analytical approach is described.
- The `spss/` and `vba/` folders contain my original code with local file paths removed and no data. The wage figures in the income syntax come from public government earnings statistics.

## Skills

`Python` · `pandas` · `statsmodels` · `SciPy` · `matplotlib` · `openpyxl` · `pytest` · `SPSS` · `Excel VBA` ·
credit scorecards · cutoff strategy · vintage & roll-rate analysis · KRI frameworks · hypothesis testing · regression diagnostics
