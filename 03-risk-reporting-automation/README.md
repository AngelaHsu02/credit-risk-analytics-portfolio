**English** | [繁體中文](README.zh-TW.md)

# 03 · Risk reporting automation: daily, monthly and quarterly

> **Question:** How can the risk team produce daily approval monitoring and monthly and quarterly KRI
> reports faster, with alert thresholds that management can trust?

## What the reports covered

| Cadence | Content | Audience |
|---|---|---|
| **Daily** | Month-to-date approval rate by branch × score grade and by credit officer; auto-review share ([01](../01-automated-credit-review)); risk-rule hit rates; champion–challenger tracking | Risk and underwriting managers |
| **Monthly** | KRI dashboard with RAG status (FPD, 31+ and 91+ delinquency, net write-off); roll rates; scorecard KRIs; new-business overview | Division head meeting |
| **Quarterly** | KRI roll-up, vintage curves, net asset growth by channel | Asset-quality management committee |

## KRI tolerance redesign

KRI tolerances flag a month as **Amber** at mean + 1 sd and **Red** at mean + 2 sd of the KRI's own history.
- **Old calibration:** recomputed every month on the trailing 24 months. A single bad month inflates the standard deviation, so the thresholds jump right after a shock and the dashboard stays green while the KRI is still elevated.
- **New calibration (my proposal):** recomputed once a year, in January, on all history up to five years. One shock can no longer move the bar.

## Reproduction (synthetic)

`risk_reports.py` simulates 64 months of KRIs, including a three-month shock in mid-2021, a delinquency-bucket
balance chain and a month of daily applications. It then builds the full report.

```bash
python risk_reports.py --month 2022-04
# outputs/risk_report_2022-04.xlsx   7 sheets, RAG-coloured, % formatted
# outputs/kri_threshold_methods.png
```

![Rolling vs annual thresholds](outputs/kri_threshold_methods.png)

The dashed rolling Red line jumps to the shock level and stays there for two years. Any later deterioration
below 1.53% would go unflagged. The annual thresholds stay stable within each year.

**Workbook sheets**

| Sheet | Content |
|---|---|
| `KRI_monthly` | Current value, prior month, Amber and Red thresholds, RAG status |
| `KRI_history` / `KRI_quarterly` | Monthly series and quarterly averages |
| `Roll_rates` | Current → 1–30 → 31–60 → 61–90 → 91+ → write-off, balance-weighted, last 12 months |
| `Daily_by_branch_grade` | Month-to-date approval rate pivot |
| `Daily_officer` | Manual-review approval rate by credit officer |
| `Daily_trend` | Daily volume, approval rate, auto-review share |

## Original outcome

- Automated the daily, monthly and quarterly risk reports. Report preparation time **−75%**.
- Developed **10+ application-quality KPIs** using statistical tolerance bands, and proposed the redesigned KRI tolerance calibration.

## Implementation note

The original reports were built with Excel pivot tables and VBA macros. That code stayed with the company,
so this folder is a Python re-implementation of the same report logic. Examples of my original VBA style
(data reshaping macros) are in [`04-used-car-price-model/vba`](../04-used-car-price-model/vba).
