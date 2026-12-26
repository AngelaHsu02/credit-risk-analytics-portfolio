"""Used-car price model (exploratory prototype): hedonic regression on guide-book prices.

Goal: replace manual look-ups in printed used-car price guides with a statistical model
    used_price ~ new_price + age + age^2 + equipment + platform
The prototype ran on two compact models and was not deployed (see README for why).

This script reproduces the modelling steps on synthetic guide-book data and shows how the
multicollinearity problem was handled:
  1. Full model with all 9 trim codes as dummies -> extreme VIFs (equipment and new price are
     largely determined by trim).
  2. Mean-centering: it lowers VIF only for polynomial / interaction terms (age vs age^2);
     for main-effect dummies the VIFs are unchanged.
  3. Grouping the 9 trim codes into 3 platforms (as in the original SPSS work) gives a stable,
     interpretable model; evaluated on a hold-out set.

All data is synthetic. Run:  python car_price_model.py
"""
from __future__ import annotations

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
import statsmodels.api as sm  # noqa: E402
from statsmodels.stats.outliers_influence import variance_inflation_factor  # noqa: E402

OUT = Path(__file__).parent / "outputs"
VALUATION_YEAR = 2020
PLATFORMS = {"A": range(2011, 2014), "B": range(2014, 2018), "C": range(2018, 2021)}
NEW_PRICE = {"A": 56.0, "B": 59.0, "C": 63.0}                   # base trim, 10k TWD
GRADE_PREMIUM = {"G": 0.0, "R": 3.5, "V": 7.0}
EQUIPMENT = ["abs", "keyless", "cruise", "alloy_wheels", "led_lights", "side_airbags"]
PREMIUM = {"abs": 0.6, "keyless": 0.8, "cruise": 0.7, "alloy_wheels": 0.9,
           "led_lights": 0.6, "side_airbags": 0.9}             # 10k TWD, at valuation


def standard_kit(platform: str, grade: str) -> dict:
    top, mid, newer = grade == "V", grade in "RV", platform in "BC"
    return {"abs": grade != "G" or newer, "keyless": mid or platform == "C",
            "cruise": top or (platform == "C" and mid), "alloy_wheels": mid,
            "led_lights": top and newer, "side_airbags": top or platform == "C"}


def simulate(n_per_cell: int = 18, seed: int = 0) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    rows = []
    for platform, years in PLATFORMS.items():
        for year in years:
            for grade in GRADE_PREMIUM:
                kit = standard_kit(platform, grade)
                for _ in range(n_per_cell):
                    # dealer-fitted options make equipment vary a little within a trim code
                    eq = {k: bool(v) ^ (rng.random() < 0.08) for k, v in kit.items()}
                    age = (VALUATION_YEAR - year) * 12 + int(rng.integers(3, 15))
                    new_price = NEW_PRICE[platform] + GRADE_PREMIUM[grade] + rng.normal(0, 0.4)
                    residual = np.exp(-0.0125 * age + 0.000025 * age ** 2)   # convex depreciation
                    price = new_price * residual + sum(PREMIUM[k] for k in EQUIPMENT if eq[k])
                    rows.append({"trim": f"{platform}-{grade}", "platform": platform, "grade": grade,
                                 "model_year": year, "age_months": age, "new_price": new_price,
                                 **eq, "used_price": price * rng.lognormal(0, 0.035)})
    df = pd.DataFrame(rows)
    df[EQUIPMENT] = df[EQUIPMENT].astype(int)
    return df


def vif(X: pd.DataFrame) -> pd.Series:
    Xc = sm.add_constant(X.astype(float), has_constant="add")
    with np.errstate(divide="ignore"):
        return pd.Series([variance_inflation_factor(Xc.values, i) for i in range(1, Xc.shape[1])],
                         index=X.columns)


def design(df: pd.DataFrame, trims: str, center: bool, poly: bool, center_dummies: bool = False) -> pd.DataFrame:
    age = df["age_months"] - (df["age_months"].mean() if center else 0)
    X = pd.DataFrame({"new_price": df["new_price"], "age": age}, index=df.index)
    if poly:
        X["age_sq"] = age ** 2
    X[EQUIPMENT] = df[EQUIPMENT]
    dummies = pd.get_dummies(df[trims], prefix=trims, drop_first=True, dtype=float)
    if center_dummies:
        dummies = dummies - dummies.mean()
    return pd.concat([X, dummies], axis=1)


def fit(X: pd.DataFrame, y: pd.Series):
    return sm.OLS(y, sm.add_constant(X.astype(float))).fit()


def main() -> dict:
    OUT.mkdir(exist_ok=True)
    df = simulate()
    y = df["used_price"]

    specs = {
        "1 full: 9 trim dummies, age^2 raw": dict(trims="trim", center=False, poly=True),
        "2 + age centered": dict(trims="trim", center=True, poly=True),
        "2b + trim dummies centered": dict(trims="trim", center=True, poly=True, center_dummies=True),
        "3 final: 3 platforms, age centered": dict(trims="platform", center=True, poly=True),
    }
    vifs, fits = {}, {}
    for name, spec in specs.items():
        X = design(df, **spec)
        vifs[name], fits[name] = vif(X), fit(X, y)
    vif_table = pd.DataFrame(vifs).round(1)
    vif_table.to_csv(OUT / "vif_comparison.csv")

    # hold-out evaluation of the final specification
    test = np.random.default_rng(1).random(len(df)) < 0.25
    X = design(df, **specs["3 final: 3 platforms, age centered"])
    model = fit(X[~test], y[~test])
    pred = model.predict(sm.add_constant(X[test].astype(float), has_constant="add"))
    err = pred - y[test]
    holdout = {"rmse_10k_twd": float(np.sqrt((err ** 2).mean())),
               "mape": float((err.abs() / y[test]).mean()), "n_test": int(test.sum())}

    fit_table = pd.DataFrame({name: {"r2_adj": f.rsquared_adj, "max_vif": vifs[name].replace(np.inf, np.nan).max(),
                                     "n_vif_gt_10": int((vifs[name] > 10).sum())}
                              for name, f in fits.items()}).T
    fit_table.to_csv(OUT / "model_comparison.csv", float_format="%.4f")
    model.params.to_frame("coef").join(model.bse.rename("std_err")).to_csv(
        OUT / "final_model_coefficients.csv", float_format="%.4f")

    fig, ax = plt.subplots(figsize=(5.5, 5))
    ax.scatter(y[test], pred, s=12, alpha=0.6)
    lim = [y.min() * 0.95, y.max() * 1.05]
    ax.plot(lim, lim, color="crimson", lw=1)
    ax.set(xlim=lim, ylim=lim, xlabel="Guide-book price (10k TWD)", ylabel="Predicted (10k TWD)",
           title=f"Hold-out: RMSE {holdout['rmse_10k_twd']:.2f}, MAPE {holdout['mape']:.1%}")
    fig.tight_layout()
    fig.savefig(OUT / "holdout_pred_vs_actual.png", dpi=130)
    plt.close(fig)

    print(fit_table.to_string(float_format=lambda x: f"{x:.3f}"))
    print("\nVIF (selected terms):\n", vif_table.loc[["new_price", "age", "age_sq", "keyless", "cruise"]].to_string())
    print("\nHold-out:", {k: round(v, 4) for k, v in holdout.items()})
    return {"vif": vif_table, "fit": fit_table, "holdout": holdout}


if __name__ == "__main__":
    main()
