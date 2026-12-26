**English** | [繁體中文](README.zh-TW.md)

# 01 · Automated credit review: cutoff strategy

> **Question:** How far can the application-scorecard cutoff be lowered so that more loan applications
> skip manual underwriting, without the auto-approved segment exceeding the product's risk appetite?

## Background

Every auto-loan application was scored by an application scorecard (0–1000, where `score / 1000` is the
calibrated probability of good repayment). Applications above a cutoff that also passed a set of risk
rules could be approved without full manual review: no underwriting, no verification call, no sign-off chain.
Application volume was growing faster than underwriting headcount, so the question was how far the cutoff
could safely go, product by product.

## Approach

1. **Score-band table.** For each candidate coverage (top 5%, 10%, … of applications by score):
   - **Expected bad rate** = `1 − mean(score) / 1000`, for the average case in the segment
   - **Max bad rate** = `1 − cutoff / 1000`, the worst case where every case sits at the cutoff
2. **Risk appetite.** The ceiling is the product's historical **vintage bad rate**. The cutoff is the
   widest coverage whose **max** bad rate stays within that ceiling. Using the worst case keeps the
   decision conservative when the score distribution shifts.
3. **Risk-rule overlay.** The scorecard cannot see some risk signals, so they are applied as hard exclusions:
   - blacklist hits, liens or seizures on the vehicle, large unpaid traffic fines
   - for refinancing: number of vehicles already pledged
   - eligibility conditions: a principal cap and a minimum number of instalments already paid on the previous loan
4. **Decline-reason review.** Look at why manually reviewed cases inside the target group were still
   declined (customer withdrew, could not be reached, collateral value issues) before widening the cutoff further.
5. **Roll-out and monitoring.** Roll out product by product (new cars first, then refinancing channels)
   and monitor auto-review share and approval rate in the daily report ([03](../03-risk-reporting-automation)).

## Reproduction (synthetic)

`credit_review.py` simulates 100k applications for two products. Scores are calibrated, and risk-rule hits,
large principals and short repayment history raise the true bad rate in ways the score does not capture.

```bash
python credit_review.py      # writes outputs/cutoff_table_*.csv, summary.csv, cutoff_tradeoff.png
```

![Cutoff trade-off](outputs/cutoff_tradeoff.png)

Score-band table for `refinance` (excerpt):

| Coverage | Cutoff | Expected bad | Max bad | Observed bad |
|---|---|---|---|---|
| 20% | 987.1 | 0.85% | 1.29% | 0.93% |
| 40% | 978.5 | 1.28% | 2.15% | 1.44% |
| 60% | 966.4 | 1.76% | 3.36% | 1.93% |
| **65%** | **962.3** | **1.90%** | **3.77%** | **2.10%** |
| 70% | 957.6 | 2.04% | 4.24% | 2.29% |
| 80% | 944.6 | 2.39% | 5.54% | 2.61% |

Chosen cutoff and the effect of the risk-rule overlay:

| Product | Risk appetite | Cutoff | Score only: coverage / bad | + rules: coverage / bad | Left for manual review: bad | Portfolio bad |
|---|---|---|---|---|---|---|
| `new_car` | 0.50% | 995.7 | 55.1% / 0.18% | 49.5% / 0.16% | 1.25% | 0.71% |
| `refinance` | 4.00% | 962.3 | 65.1% / 2.10% | 46.9% / 1.57% | 6.65% | 4.27% |

**Reading the results**
- For `refinance`, the observed bad rate runs **above** the score-implied expected bad rate. The gap comes from risk the scorecard does not see, which is why the rule overlay exists. After the rules, the auto-approved segment's bad rate falls from 2.10% to 1.57%.
- The rules cost coverage (65% → 47%). In practice this trade-off was set with the business units, one rule at a time, using the decline-reason review.
- Manual underwriting now concentrates on the riskier remainder (6.65% bad vs 4.27% overall). Underwriters spend their time on complex cases: high amounts, long tenors, thin credit files.

## Original outcome

- Analysed 1M+ historical applications to set product-specific cutoffs and risk rules.
- Automated-review coverage **+20%**, average review time **−79 minutes per case**, review efficiency **+35%**.

## Limitations

- Expected and max bad rates assume the score is calibrated. In production, calibration was checked against vintages before every cutoff change.
- Newer cohorts had not matured to the bad definition (61+ days past due within 24 months) yet, so early monitoring relied on leading indicators such as FPD and roll rates ([03](../03-risk-reporting-automation)).
