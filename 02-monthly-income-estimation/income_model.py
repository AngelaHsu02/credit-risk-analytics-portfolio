"""Monthly income estimation for auto-loan applicants without proof of income.

Production model (rule-based, parameters calibrated on public wage statistics):

    estimate = base_wage[industry, gender] * (1 + age_effect[age_band] + edu_effect[education]) * 1.15

* base_wage  - average *regular* monthly earnings by industry and gender (government wage survey)
* age / edu  - relative earnings effects by age band and education level (government survey)
* 1.15       - converts regular earnings to total earnings (bonuses, overtime)

v1 uses the old industry taxonomy (some industries pooled, some without a gender split) and
old age/education effects. v2 refreshes both. Both are validated against the applicant-declared income bracket:
paired t-test, Cohen's d (effect size of the estimation bias), RMSE/MAE and a one-way
ANOVA of the error by industry. An OLS log-income regression is added as an extension.

All data is synthetic. Run:  python income_model.py
"""
from __future__ import annotations

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
import statsmodels.formula.api as smf  # noqa: E402
from scipy import stats  # noqa: E402

OUT = Path(__file__).parent / "outputs"
UPLIFT = 1.15

# industry: (male, female) regular monthly earnings, current survey year (illustrative)
BASE_V2 = {
    "Manufacturing": (45_000, 34_000), "Construction": (42_000, 36_000),
    "Wholesale & retail": (42_000, 34_000), "Transport": (48_000, 40_000),
    "Food service": (32_000, 29_000), "IT services": (70_000, 58_000),
    "Finance": (75_000, 60_000), "Real estate": (46_000, 40_000),
    "Professional services": (58_000, 48_000), "Education": (52_000, 45_000),
    "Healthcare": (60_000, 50_000), "Other services": (36_000, 31_000),
}
# v1 (old taxonomy): some industries pooled together, some without a gender split
POOLED_V1 = {"IT services": "Professional services", "Real estate": "Wholesale & retail",
             "Healthcare": "Other services"}
NO_GENDER_SPLIT_V1 = ("Construction", "Transport", "Finance", "Education", "Food service")
AGE_V2 = {"<25": -0.30, "25-34": -0.08, "35-44": 0.05, "45-54": 0.10, "55+": 0.02}
AGE_V1 = {"<25": -0.25, "25-34": -0.10, "35-44": 0.08, "45-54": 0.12, "55+": 0.10}
EDU_V2 = {"High school": -0.15, "Associate": 0.00, "Bachelor": 0.06, "Graduate": 0.30}
EDU_V1 = {"High school": -0.12, "Associate": 0.02, "Bachelor": 0.05, "Graduate": 0.15}
# declared income brackets (upper bound -> reported value), top-coded like the application form
BRACKETS = [(20_000, 20_000), (30_000, 25_000), (40_000, 35_000), (50_000, 45_000),
            (60_000, 55_000), (70_000, 65_000), (80_000, 75_000), (np.inf, 80_000)]


def base_v1() -> dict:
    old = dict(BASE_V2)
    for industry in NO_GENDER_SPLIT_V1:                 # one wage for everyone -> women over-estimated
        old[industry] = (old[industry][0], old[industry][0])
    for industry, pooled_with in POOLED_V1.items():     # coarse categories -> industry-level bias
        a, b = old[industry], old[pooled_with]
        old[industry] = old[pooled_with] = (round((a[0] + b[0]) / 2), round((a[1] + b[1]) / 2))
    return old


def simulate(n: int = 30_000, seed: int = 0) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    df = pd.DataFrame({
        "industry": rng.choice(list(BASE_V2), n),
        "gender": rng.choice(["M", "F"], n, p=[0.62, 0.38]),
        "age_band": rng.choice(list(AGE_V2), n, p=[0.08, 0.30, 0.32, 0.20, 0.10]),
        "education": rng.choice(list(EDU_V2), n, p=[0.35, 0.25, 0.32, 0.08]),
    })
    base = predict(df, BASE_V2, AGE_V2, EDU_V2)
    df["true_income"] = base * rng.lognormal(-0.045, 0.30, n)   # unit-mean individual noise
    df["declared_income"] = declare(df["true_income"])
    return df


def declare(income: pd.Series) -> pd.Series:
    uppers = np.array([u for u, _ in BRACKETS])
    values = np.array([v for _, v in BRACKETS])
    return pd.Series(values[np.searchsorted(uppers, income.to_numpy())], index=income.index)


def predict(df: pd.DataFrame, base: dict, age: dict, edu: dict) -> pd.Series:
    wage = [base[i][0 if g == "M" else 1] for i, g in zip(df["industry"], df["gender"])]
    return pd.Series(wage, index=df.index) * (1 + df["age_band"].map(age) + df["education"].map(edu)) * UPLIFT


def evaluate(estimate: pd.Series, actual: pd.Series, industry: pd.Series) -> dict:
    diff = estimate - actual
    t, p = stats.ttest_rel(estimate, actual)
    groups = [diff[industry == k] for k in sorted(industry.unique())]
    f, p_anova = stats.f_oneway(*groups)
    return {
        "mean_bias": diff.mean(),
        "cohens_d": diff.mean() / diff.std(ddof=1),
        "t_stat": t, "p_value": p,
        "rmse": float(np.sqrt((diff ** 2).mean())),
        "mae": diff.abs().mean(),
        "anova_F_by_industry": f, "anova_p": p_anova,
    }


def regression_extension(df: pd.DataFrame, seed: int = 1) -> dict:
    """OLS on log(declared income) - a data-driven alternative to the rule-based model."""
    test = np.random.default_rng(seed).random(len(df)) < 0.3
    train, hold = df[~test], df[test]
    model = smf.ols("np.log(declared_income) ~ C(industry) * C(gender) + C(age_band) + C(education)",
                    data=train).fit()
    resid_var = model.mse_resid
    pred = np.exp(model.predict(hold) + resid_var / 2)           # smearing-style retransformation
    out = evaluate(pred, hold["declared_income"], hold["industry"])
    out["r2_log"] = model.rsquared
    return out, hold.index


def plot_industry_bias(df: pd.DataFrame, path: Path) -> None:
    bias = pd.DataFrame({
        "v1": (df["est_v1"] - df["declared_income"]).groupby(df["industry"]).mean(),
        "v2": (df["est_v2"] - df["declared_income"]).groupby(df["industry"]).mean(),
    }).sort_values("v1")
    ax = bias.plot.barh(figsize=(8, 5), color=["#c9a227", "#2a6f97"])
    ax.axvline(0, color="black", lw=0.8)
    ax.set_xlabel("Mean (estimate - declared income), TWD   [>0 over-estimate]")
    ax.set_title("Estimation bias by industry: v1 vs v2")
    ax.figure.tight_layout()
    ax.figure.savefig(path, dpi=130)
    plt.close(ax.figure)


def main() -> pd.DataFrame:
    OUT.mkdir(exist_ok=True)
    df = simulate()
    df["est_v1"] = predict(df, base_v1(), AGE_V1, EDU_V1)
    df["est_v2"] = predict(df, BASE_V2, AGE_V2, EDU_V2)

    reg, hold_idx = regression_extension(df)
    rows = {
        "v1 rule-based (outdated)": evaluate(df["est_v1"], df["declared_income"], df["industry"]),
        "v2 rule-based (recalibrated)": evaluate(df["est_v2"], df["declared_income"], df["industry"]),
        "v1 on hold-out": evaluate(df.loc[hold_idx, "est_v1"], df.loc[hold_idx, "declared_income"],
                                   df.loc[hold_idx, "industry"]),
        "v2 on hold-out": evaluate(df.loc[hold_idx, "est_v2"], df.loc[hold_idx, "declared_income"],
                                   df.loc[hold_idx, "industry"]),
        "OLS log-income (extension, hold-out)": reg,
    }
    summary = pd.DataFrame(rows).T
    summary.to_csv(OUT / "model_comparison.csv", float_format="%.4f")
    plot_industry_bias(df, OUT / "industry_bias.png")

    d1, d2 = rows["v1 rule-based (outdated)"]["cohens_d"], rows["v2 rule-based (recalibrated)"]["cohens_d"]
    r1, r2 = rows["v1 rule-based (outdated)"]["rmse"], rows["v2 rule-based (recalibrated)"]["rmse"]
    print(summary[["mean_bias", "cohens_d", "rmse", "mae", "anova_F_by_industry", "p_value"]]
          .to_string(float_format=lambda x: f"{x:,.3f}"))
    print(f"\n|Cohen's d| reduction v1 -> v2: {1 - abs(d2) / abs(d1):.1%}   RMSE reduction: {1 - r2 / r1:.1%}")
    return summary


if __name__ == "__main__":
    main()
