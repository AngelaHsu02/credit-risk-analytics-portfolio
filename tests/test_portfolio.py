"""Sanity tests for the analytical logic of each project (synthetic data, no network)."""
import importlib.util
import sys
from pathlib import Path

import numpy as np
import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parents[1]


def load(folder: str, module: str):
    spec = importlib.util.spec_from_file_location(module, ROOT / folder / f"{module}.py")
    mod = importlib.util.module_from_spec(spec)
    sys.modules[module] = mod
    spec.loader.exec_module(mod)
    return mod


cr = load("01-automated-credit-review", "credit_review")
im = load("02-monthly-income-estimation", "income_model")
rr = load("03-risk-reporting-automation", "risk_reports")
cp = load("04-used-car-price-model", "car_price_model")


# ---------------------------------------------------------------- 01 automated credit review
def test_cutoff_respects_risk_appetite():
    product = cr.PRODUCTS[1]
    table = cr.cutoff_table(cr.simulate(product, seed=0))
    chosen = cr.choose_cutoff(table, product.risk_appetite)
    assert chosen["max_bad"] <= product.risk_appetite
    assert table["max_bad"].is_monotonic_increasing          # wider coverage -> riskier worst case
    assert (table["expected_bad"] <= table["max_bad"]).all()


def test_cutoff_raises_when_appetite_unreachable():
    table = cr.cutoff_table(cr.simulate(cr.PRODUCTS[1], seed=0))
    with pytest.raises(ValueError):
        cr.choose_cutoff(table, appetite=0.0)


def test_risk_rules_lower_auto_review_bad_rate():
    product = cr.PRODUCTS[1]
    result = cr.evaluate(cr.simulate(product, seed=0), product)
    assert result["auto_review_bad"] < result["score_only_bad"] < result["portfolio_bad"]


# ---------------------------------------------------------------- 02 income estimation
def test_declared_brackets_are_top_coded():
    s = pd.Series([15_000, 20_000, 20_001, 79_999, 250_000])
    assert im.declare(s).tolist() == [20_000, 20_000, 25_000, 75_000, 80_000]


def test_recalibrated_model_reduces_bias():
    df = im.simulate(n=8_000, seed=3)
    v1 = im.evaluate(im.predict(df, im.base_v1(), im.AGE_V1, im.EDU_V1), df["declared_income"], df["industry"])
    v2 = im.evaluate(im.predict(df, im.BASE_V2, im.AGE_V2, im.EDU_V2), df["declared_income"], df["industry"])
    assert abs(v2["cohens_d"]) < abs(v1["cohens_d"])
    assert v2["rmse"] < v1["rmse"]


# ---------------------------------------------------------------- 03 risk reporting
def test_annual_thresholds_use_prior_years_only():
    s = pd.Series(np.arange(60, dtype=float), index=pd.period_range("2017-01", periods=60, freq="M"))
    th = rr.thresholds_annual(s)
    prior = s[s.index.year < 2020]
    assert th.loc[pd.Period("2020-06", "M"), "amber"] == pytest.approx(prior.mean() + prior.std())
    assert np.isnan(th.loc[pd.Period("2017-03", "M"), "red"])  # no history yet


@pytest.mark.parametrize("value,expected", [(1.0, "Green"), (2.5, "Amber"), (3.5, "Red")])
def test_rag(value, expected):
    assert rr.rag(value, amber=2.0, red=3.0) == expected


def test_roll_rates_are_ratios_of_consecutive_buckets():
    months = pd.period_range("2021-01", periods=3, freq="M")
    bal = pd.DataFrame([[100, 10, 4, 2, 1, 0], [100, 20, 5, 2, 1, 0], [100, 10, 10, 2, 1, 0]],
                       index=months, columns=rr.BUCKETS, dtype=float)
    rates = rr.roll_rates(bal)
    assert rates.loc[months[2], "1-30 -> 31-60"] == pytest.approx(10 / 20)


# ---------------------------------------------------------------- 04 used-car price model
def test_centering_reduces_polynomial_vif_but_not_dummy_vif():
    df = cp.simulate(n_per_cell=6, seed=0)
    raw = cp.vif(cp.design(df, trims="trim", center=False, poly=True))
    centered = cp.vif(cp.design(df, trims="trim", center=True, poly=True))
    centered_dummies = cp.vif(cp.design(df, trims="trim", center=True, poly=True, center_dummies=True))
    assert centered["age_sq"] < raw["age_sq"] / 5
    trims = [c for c in raw.index if c.startswith("trim_")]
    assert np.allclose(centered[trims], centered_dummies[trims])
