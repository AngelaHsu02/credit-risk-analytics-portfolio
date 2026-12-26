"""Automated credit review: choose a scorecard cutoff under a risk appetite.

The scorecard score is a calibrated probability of good repayment (score / 1000).
For every candidate cutoff we estimate the bad rate of the auto-approved segment two ways:
  * expected bad rate = 1 - mean(score) / 1000   (average applicant in the segment)
  * max bad rate      = 1 - min(score) / 1000    (worst case: everyone sits at the cutoff)
The cutoff is the widest coverage whose *max* bad rate stays within the product's risk
appetite (its historical vintage bad rate). A risk-rule set and eligibility conditions
then remove cases the score cannot see.

All data is synthetic. Run:  python credit_review.py
"""
from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402

OUT = Path(__file__).parent / "outputs"
COVERAGES = np.round(np.arange(0.05, 1.0001, 0.05), 2)


@dataclass(frozen=True)
class Product:
    name: str
    n: int
    logit_mean: float      # location of the latent good/bad log-odds
    logit_sd: float
    risk_appetite: float   # historical vintage bad rate used as the ceiling
    principal_cap: float   # max principal eligible for auto review (TWD)
    min_paid_terms: int    # min installments already paid on the previous loan (0 = n/a)


PRODUCTS = (
    Product("new_car", 60_000, logit_mean=5.6, logit_sd=1.2, risk_appetite=0.005,
            principal_cap=1_500_000, min_paid_terms=0),
    Product("refinance", 40_000, logit_mean=3.6, logit_sd=0.9, risk_appetite=0.04,
            principal_cap=1_200_000, min_paid_terms=7),
)


def simulate(product: Product, seed: int = 0) -> pd.DataFrame:
    """Synthetic applications: calibrated score plus signals the score does not capture."""
    rng = np.random.default_rng(seed)
    p_good = 1 / (1 + np.exp(-rng.normal(product.logit_mean, product.logit_sd, product.n)))
    rule_hit = rng.random(product.n) < 0.08                     # e.g. blacklist, liens, unpaid fines
    principal = np.round(rng.lognormal(np.log(600_000), 0.45, product.n), -3)
    paid_terms = rng.integers(1, 37, product.n) if product.min_paid_terms else np.full(product.n, 99)

    # Risk multipliers average ~1 so the score stays calibrated on the whole population.
    multiplier = np.where(rule_hit, 3.0, 0.83)
    multiplier = multiplier * np.where(principal > product.principal_cap, 1.4, 1.0)
    multiplier = multiplier * np.where(paid_terms < product.min_paid_terms, 1.5, 1.0)
    p_bad = np.clip((1 - p_good) * multiplier, 0, 1)
    return pd.DataFrame({
        "product": product.name,
        "score": np.floor(p_good * 10_000) / 10,                # 0.1-point resolution, like the scorecard
        "rule_hit": rule_hit,
        "principal": principal,
        "paid_terms": paid_terms,
        "bad": rng.random(product.n) < p_bad,
    })


def cutoff_table(df: pd.DataFrame, coverages=COVERAGES) -> pd.DataFrame:
    """Expected / max / observed bad rate for the top-`coverage` share of applications."""
    scores = np.sort(df["score"].to_numpy())[::-1]
    rows = []
    for cov in coverages:
        cutoff = scores[max(int(round(cov * len(scores))) - 1, 0)]
        seg = df[df["score"] >= cutoff]
        rows.append({
            "coverage": cov,
            "cutoff": cutoff,
            "share": len(seg) / len(df),
            "expected_bad": 1 - seg["score"].mean() / 1000,
            "max_bad": 1 - cutoff / 1000,
            "observed_bad": seg["bad"].mean(),
        })
    return pd.DataFrame(rows)


def choose_cutoff(table: pd.DataFrame, appetite: float) -> pd.Series:
    """Widest coverage whose worst-case bad rate stays within the risk appetite."""
    ok = table[table["max_bad"] <= appetite]
    if ok.empty:
        raise ValueError(f"no cutoff satisfies risk appetite {appetite:.2%}")
    return ok.loc[ok["share"].idxmax()]


def eligible(df: pd.DataFrame, product: Product, cutoff: float, with_rules: bool) -> pd.Series:
    mask = df["score"] >= cutoff
    if with_rules:
        mask &= ~df["rule_hit"]
        mask &= df["principal"] <= product.principal_cap
        mask &= df["paid_terms"] >= product.min_paid_terms
    return mask


def evaluate(df: pd.DataFrame, product: Product) -> dict:
    table = cutoff_table(df)
    chosen = choose_cutoff(table, product.risk_appetite)
    score_only = eligible(df, product, chosen["cutoff"], with_rules=False)
    with_rules = eligible(df, product, chosen["cutoff"], with_rules=True)
    return {
        "product": product.name,
        "risk_appetite": product.risk_appetite,
        "cutoff": chosen["cutoff"],
        "score_only_share": score_only.mean(),
        "score_only_bad": df.loc[score_only, "bad"].mean(),
        "auto_review_share": with_rules.mean(),
        "auto_review_bad": df.loc[with_rules, "bad"].mean(),
        "manual_bad": df.loc[~with_rules, "bad"].mean(),
        "portfolio_bad": df["bad"].mean(),
        "table": table,
    }


def plot(results: list[dict], path: Path) -> None:
    fig, axes = plt.subplots(1, len(results), figsize=(6 * len(results), 4.2))
    for ax, r in zip(np.atleast_1d(axes), results):
        t = r["table"]
        ax.plot(t["share"], t["expected_bad"], marker="o", label="Expected bad rate (mean score)")
        ax.plot(t["share"], t["max_bad"], marker="s", label="Max bad rate (cutoff score)")
        ax.plot(t["share"], t["observed_bad"], ls="--", color="grey", label="Observed (synthetic outcome)")
        ax.axhline(r["risk_appetite"], color="crimson", lw=1, label="Risk appetite (vintage)")
        ax.axvline(r["score_only_share"], color="black", lw=0.8, ls=":")
        ax.set_yscale("log")
        ax.set_title(f"{r['product']}: cutoff {r['cutoff']:.1f} -> {r['score_only_share']:.0%} coverage")
        ax.set_xlabel("Share of applications above cutoff")
        ax.set_ylabel("Bad rate (log scale)")
        ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(path, dpi=130)
    plt.close(fig)


def main() -> list[dict]:
    OUT.mkdir(exist_ok=True)
    results = []
    for i, product in enumerate(PRODUCTS):
        df = simulate(product, seed=i)
        r = evaluate(df, product)
        r["table"].to_csv(OUT / f"cutoff_table_{product.name}.csv", index=False, float_format="%.5f")
        results.append(r)

    plot(results, OUT / "cutoff_tradeoff.png")
    summary = pd.DataFrame([{k: v for k, v in r.items() if k != "table"} for r in results])
    summary.to_csv(OUT / "summary.csv", index=False, float_format="%.5f")
    print(summary.to_string(index=False, float_format=lambda x: f"{x:.4f}"))
    return results


if __name__ == "__main__":
    main()
