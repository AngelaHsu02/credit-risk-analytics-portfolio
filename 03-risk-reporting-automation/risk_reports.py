"""Daily / monthly / quarterly credit-risk reporting pipeline.

Re-implements in Python what was originally built with Excel pivot tables and VBA:

* Monthly KRIs (FPD, 31+ and 91+ delinquency, net write-off) with RAG status.
  Tolerances: Amber = mean + 1 sd, Red = mean + 2 sd of the KRI's own history.
  Two calibration methods are compared:
    - rolling   : recomputed every month on the trailing 24 months (old method)
    - annual    : recomputed every January on all history up to 5 years (new method);
                  a single bad month no longer inflates the next month's sd
* Roll rates between delinquency buckets (balance-weighted Markov chain).
* Daily approval-rate report (month-to-date by branch x score grade, by credit officer,
  auto-review share).
* Quarterly roll-up of the monthly KRIs.

Output: one formatted Excel workbook + PNG charts in ./outputs. All data is synthetic.
Run:  python risk_reports.py --month 2022-04
"""
from __future__ import annotations

import argparse
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
from openpyxl.styles import Font, PatternFill  # noqa: E402
from openpyxl.utils import get_column_letter  # noqa: E402

OUT = Path(__file__).parent / "outputs"
KRIS = {"fpd": "First payment default", "dpd31": "31+ delinquency",
        "dpd91": "91+ delinquency", "net_write_off": "Net write-off (annualised)"}
BUCKETS = ["current", "1-30", "31-60", "61-90", "91+", "write_off"]
RAG_FILL = {"Green": "C6EFCE", "Amber": "FFEB9C", "Red": "FFC7CE", "n/a": "EDEDED"}


# ---------------------------------------------------------------- synthetic data
def simulate_kris(start="2017-01", end="2022-04", seed=0) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    months = pd.period_range(start, end, freq="M")
    t = np.arange(len(months))
    season = 1 + 0.08 * np.sin(2 * np.pi * (months.month.to_numpy() - 2) / 12)  # post-holiday peak
    shock = np.where((months >= "2021-06") & (months <= "2021-08"), 1.45, 1.0)  # pandemic alert level
    level = {"fpd": 0.0030, "dpd31": 0.0120, "dpd91": 0.0045, "net_write_off": 0.0150}
    trend = {"fpd": -0.002, "dpd31": -0.003, "dpd91": -0.002, "net_write_off": -0.002}
    data = {k: lvl * (1 + trend[k] * t) * season * shock * rng.lognormal(0, 0.07, len(t))
            for k, lvl in level.items()}
    return pd.DataFrame(data, index=months)


def simulate_roll_balances(months: pd.PeriodIndex, seed=1) -> pd.DataFrame:
    """Month-end balance per delinquency bucket from a Markov chain with noisy cure/roll rates."""
    rng = np.random.default_rng(seed)
    base = np.array([  # rows: from bucket, cols: to bucket (monthly)
        [0.955, 0.035, 0.000, 0.000, 0.000, 0.000],
        [0.550, 0.250, 0.200, 0.000, 0.000, 0.000],
        [0.250, 0.100, 0.200, 0.450, 0.000, 0.000],
        [0.100, 0.020, 0.050, 0.180, 0.650, 0.000],
        [0.030, 0.000, 0.000, 0.010, 0.760, 0.200],
        [0.000, 0.000, 0.000, 0.000, 0.000, 1.000],
    ])
    bal = np.array([30_000.0, 1_000, 300, 120, 400, 0])  # TWD million
    rows = []
    for _ in months:
        m = base * rng.lognormal(0, 0.05, base.shape)
        m /= m.sum(axis=1, keepdims=True)
        bal = bal @ m
        bal[0] += 1_100 * rng.lognormal(0, 0.05)       # new originations
        bal[0] -= bal[0] * 0.025                        # scheduled repayment
        rows.append(bal.copy())
        bal[5] = 0                                      # write-offs leave the book each month
    return pd.DataFrame(rows, index=months, columns=BUCKETS)


def simulate_daily_apps(month: pd.Period, n=6_000, seed=2) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    days = pd.date_range(month.start_time, month.end_time, freq="B")
    grade = rng.choice(list("ABCDE"), n, p=[0.30, 0.28, 0.22, 0.13, 0.07])
    auto = (grade == "A") & (rng.random(n) < 0.80)
    approve_p = pd.Series(grade).map({"A": 0.97, "B": 0.92, "C": 0.84, "D": 0.70, "E": 0.45}).to_numpy()
    return pd.DataFrame({
        "date": rng.choice(days, n),
        "branch": rng.choice(["North", "Central", "South", "Telemarketing"], n, p=[0.35, 0.25, 0.25, 0.15]),
        "officer": rng.choice([f"CO-{i:02d}" for i in range(1, 13)], n),
        "grade": grade,
        "auto_review": auto,
        "approved": auto | (rng.random(n) < approve_p),
    })


# ---------------------------------------------------------------- analytics
def thresholds_rolling(s: pd.Series, window=24) -> pd.DataFrame:
    mu, sd = s.rolling(window, min_periods=12).mean(), s.rolling(window, min_periods=12).std()
    return pd.DataFrame({"amber": mu + sd, "red": mu + 2 * sd})


def thresholds_annual(s: pd.Series, max_years=5) -> pd.DataFrame:
    rows = {}
    for year in sorted(set(s.index.year)):
        hist = s[(s.index.year < year) & (s.index.year >= year - max_years)]
        mu, sd = (hist.mean(), hist.std()) if len(hist) >= 12 else (np.nan, np.nan)
        for p in s.index[s.index.year == year]:
            rows[p] = {"amber": mu + sd, "red": mu + 2 * sd}
    return pd.DataFrame.from_dict(rows, orient="index")


def rag(value: float, amber: float, red: float) -> str:
    if np.isnan(amber):
        return "n/a"
    return "Red" if value > red else "Amber" if value > amber else "Green"


def kri_report(kris: pd.DataFrame, month: pd.Period) -> pd.DataFrame:
    rows = []
    for key, label in KRIS.items():
        th = thresholds_annual(kris[key]).loc[month]
        v = kris.loc[month, key]
        rows.append({"KRI": label, "value": v, "prior_month": kris[key].shift(1).loc[month],
                     "amber": th["amber"], "red": th["red"], "status": rag(v, th["amber"], th["red"])})
    return pd.DataFrame(rows)


def status_counts(kris: pd.DataFrame) -> pd.DataFrame:
    """How often each calibration method flags a month (excluding warm-up)."""
    out = {}
    for name, fn in {"rolling 24m (monthly)": thresholds_rolling, "annual, up to 5y": thresholds_annual}.items():
        statuses = []
        for key in KRIS:
            th = fn(kris[key])
            statuses += [rag(v, a, r) for v, a, r in zip(kris[key], th["amber"], th["red"])]
        out[name] = pd.Series(statuses).value_counts()
    return pd.DataFrame(out).fillna(0).astype(int)


def roll_rates(bal: pd.DataFrame) -> pd.DataFrame:
    prev = bal.shift(1)
    return pd.DataFrame({f"{a} -> {b}": bal[b] / prev[a] for a, b in zip(BUCKETS[:-1], BUCKETS[1:])}).dropna()


def daily_report(apps: pd.DataFrame) -> dict[str, pd.DataFrame]:
    by_grade = apps.pivot_table(index="branch", columns="grade", values="approved", aggfunc="mean")
    by_grade["All"] = apps.groupby("branch")["approved"].mean()
    officer = (apps[~apps["auto_review"]].groupby("officer")
               .agg(cases=("approved", "size"), approval_rate=("approved", "mean"))
               .sort_values("approval_rate"))
    daily = apps.groupby(apps["date"].dt.date).agg(
        applications=("approved", "size"), approval_rate=("approved", "mean"),
        auto_review_share=("auto_review", "mean"))
    return {"Daily_by_branch_grade": by_grade, "Daily_officer": officer, "Daily_trend": daily}


# ---------------------------------------------------------------- outputs
def plot_threshold_methods(kris: pd.DataFrame, key: str, path: Path) -> None:
    s = kris[key]
    roll, annual = thresholds_rolling(s), thresholds_annual(s)
    x = s.index.to_timestamp()
    fig, ax = plt.subplots(figsize=(10, 4))
    ax.plot(x, s, color="black", lw=1.5, label=KRIS[key])
    ax.plot(x, roll["red"], color="crimson", ls="--", lw=1, label="Red - rolling 24m (old)")
    ax.plot(x, annual["red"], color="crimson", lw=1.5, drawstyle="steps-post", label="Red - annual, up to 5y (new)")
    ax.plot(x, annual["amber"], color="orange", lw=1.5, drawstyle="steps-post", label="Amber - annual (new)")
    ax.axvspan(pd.Timestamp("2021-06-01"), pd.Timestamp("2021-09-01"), color="grey", alpha=0.15)
    ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda v, _: f"{v:.2%}"))
    ax.set_title(f"{KRIS[key]}: rolling thresholds chase the shock, annual thresholds hold")
    ax.legend(fontsize=8, loc="upper left")
    fig.tight_layout()
    fig.savefig(path, dpi=130)
    plt.close(fig)


def write_workbook(sheets: dict[str, pd.DataFrame], path: Path, pct_sheets: set[str]) -> None:
    with pd.ExcelWriter(path, engine="openpyxl") as xl:
        for name, df in sheets.items():
            df.to_excel(xl, sheet_name=name)
            ws = xl.sheets[name]
            for cell in ws[1]:
                cell.font = Font(bold=True)
            for col in range(1, ws.max_column + 1):
                ws.column_dimensions[get_column_letter(col)].width = 18
            for row in ws.iter_rows(min_row=2, min_col=2):
                for cell in row:
                    if name in pct_sheets and isinstance(cell.value, float):
                        cell.number_format = "0.00%"
                    if cell.value in RAG_FILL:
                        cell.fill = PatternFill("solid", fgColor=RAG_FILL[cell.value])


def main(month: str) -> dict[str, pd.DataFrame]:
    OUT.mkdir(exist_ok=True)
    period = pd.Period(month, freq="M")
    kris = simulate_kris(end=month)
    balances = simulate_roll_balances(kris.index)
    apps = simulate_daily_apps(period)

    def str_index(df: pd.DataFrame) -> pd.DataFrame:
        return df.set_axis(df.index.astype(str))

    sheets = {
        "KRI_monthly": kri_report(kris, period).set_index("KRI"),
        "KRI_history": str_index(kris),
        "KRI_quarterly": str_index(kris.groupby(kris.index.asfreq("Q")).mean()),
        "Roll_rates": str_index(roll_rates(balances).tail(12)),
        **daily_report(apps),
    }
    pct = {"KRI_monthly", "KRI_history", "KRI_quarterly", "Roll_rates",
           "Daily_by_branch_grade", "Daily_officer", "Daily_trend"}
    write_workbook(sheets, OUT / f"risk_report_{month}.xlsx", pct)
    plot_threshold_methods(kris, "dpd31", OUT / "kri_threshold_methods.png")
    counts = status_counts(kris)
    counts.to_csv(OUT / "threshold_method_status_counts.csv")

    print(sheets["KRI_monthly"].to_string(float_format=lambda x: f"{x:.4%}"))
    print("\nRAG flags over full history by calibration method:\n", counts.to_string())
    return sheets


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--month", default="2022-04", help="reporting month, YYYY-MM")
    main(ap.parse_args().month)
