<div align="center">

[English](README.md) | **繁體中文**

# 信用風險分析作品集

**我在車貸信用風險部門擔任資料分析師時的四個消費金融風險專案，用合成資料完整重建。**

![Python](https://img.shields.io/badge/python-3.14-3776AB?logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-3.1-150458?logo=pandas&logoColor=white)
![statsmodels](https://img.shields.io/badge/statsmodels-0.15-4B8BBE)
![SPSS](https://img.shields.io/badge/original-SPSS%20%7C%20Excel%20VBA-052FAD)
[![CI](https://github.com/AngelaHsu02/credit-risk-analytics-portfolio/actions/workflows/ci.yml/badge.svg)](https://github.com/AngelaHsu02/credit-risk-analytics-portfolio/actions/workflows/ci.yml)

[專案](#專案) · [快速開始](#快速開始) · [資料與保密](#資料與保密) · [技能](#技能)

</div>

---

## 背景

**和潤企業 風險管理部 資料分析師**（台灣，汽機車分期付款）· 2020 年 11 月 – 2022 年 5 月

工作內容：
- 授信政策分析
- 無收入證明申請人的月收入推估
- 例行風險報表
- 中古車鑑價模型的原型開發

原始專案使用 SPSS 和 Excel（樞紐分析表、VBA）。這個 repo 用 Python 搭配**合成資料**重新實作其中的**分析方法**，每個步驟都可以執行、檢視和測試。

## 專案

| # | 專案 | 業務問題 | 方法 | 原始成果 |
|---|---|---|---|---|
| 01 | [自動審核](01-automated-credit-review/README.zh-TW.md) | 評分卡 cutoff 可以下調多少，讓更多案件免人工徵審，又不超過風險胃納？ | 分數區間分析、預估與最大壞件率、以 Vintage 訂定風險胃納、風險規則集 | 自動審核覆蓋率 **+20%**、審核時間 **每件 −79 分鐘**、審核效率 **+35%** |
| 02 | [月收入推估](02-monthly-income-estimation/README.zh-TW.md) | 申請人沒有收入證明時，如何推估月收入？ | 以公開薪資統計建立規則式模型、配對 t 檢定、Cohen's d、單因子 ANOVA；延伸 OLS 迴歸 | 推估偏誤（Cohen's d）**0.47 → 0.34（−28%）**，已上線至徵審系統 |
| 03 | [風險報表自動化](03-risk-reporting-automation/README.zh-TW.md) | 如何更快產出日報、月報、季報，並讓 KRI 警示可信？ | KRI 容忍值（μ±1σ / μ±2σ）、年度與滾動校準比較、滾動率、核准率報表 | 報表製作時間 **−75%**；10 項以上進件品質 KPI |
| 04 | [中古車價模型](04-used-car-price-model/README.zh-TW.md) | 能否用統計模型取代鑑價雜誌，估算擔保品車價？ | 特徵價格（hedonic）OLS 迴歸、虛擬變數、VIF 診斷、中心化、Excel VBA 資料整理 | **探索性原型，未上線**，見經驗與教訓 |

「原始成果」是真實專案達成的結果。合成資料的重建只用來展示方法，不會重現這些數字。

## 重點圖表

<table>
<tr>
<td width="50%"><img src="01-automated-credit-review/outputs/cutoff_tradeoff.png" alt="Cutoff 取捨"><br><sub><b>01</b> 覆蓋率與壞件率：cutoff 取「最差情況仍在風險胃納內」的最大覆蓋率。</sub></td>
<td width="50%"><img src="03-risk-reporting-automation/outputs/kri_threshold_methods.png" alt="KRI 門檻"><br><sub><b>03</b> 滾動門檻會追著衝擊跑，之後失去敏感度；年度門檻維持穩定。</sub></td>
</tr>
<tr>
<td><img src="02-monthly-income-estimation/outputs/industry_bias.png" alt="各行業收入推估偏誤"><br><sub><b>02</b> 校正前後各行業的推估偏誤。</sub></td>
<td><img src="04-used-car-price-model/outputs/holdout_pred_vs_actual.png" alt="車價 hold-out"><br><sub><b>04</b> 最終特徵價格模型在 hold-out 的表現（合成鑑價資料）。</sub></td>
</tr>
</table>

## 快速開始

```bash
git clone https://github.com/AngelaHsu02/credit-risk-analytics-portfolio.git
cd credit-risk-analytics-portfolio
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt

python 01-automated-credit-review/credit_review.py
python 02-monthly-income-estimation/income_model.py
python 03-risk-reporting-automation/risk_reports.py --month 2022-04
python 04-used-car-price-model/car_price_model.py
pytest -q                                              # 11 個測試，驗證分析邏輯
```

每支程式都會用固定的亂數種子產生合成資料，幾秒內把表格和圖表輸出到各自的 `outputs/` 資料夾。

## Repo 結構

```text
.
├── 01-automated-credit-review/     credit_review.py  · outputs/
├── 02-monthly-income-estimation/   income_model.py   · outputs/ · spss/   （原始語法）
├── 03-risk-reporting-automation/   risk_reports.py   · outputs/           （Excel 報表與圖表）
├── 04-used-car-price-model/        car_price_model.py · outputs/ · spss/ · vba/  （原始程式）
├── tests/                          pytest 測試
└── .github/workflows/ci.yml        每次 push 都會執行測試和所有分析
```

## 資料與保密

- **不包含任何公司資料**。所有資料都在執行時以固定種子模擬產生。
- Python 重建版裡的門檻、評分卡 cutoff、薪資表和係數都是**示意值**，不是公司實際的授信政策或模型參數。
- 不重製任何內部文件（政策簽呈、SOP、管理報表），只描述分析方法。
- `spss/` 和 `vba/` 是我的原始程式碼，已移除本機路徑，不含任何資料。收入推估語法裡的薪資數字來自政府公開的薪資統計。

## 技能

`Python` · `pandas` · `statsmodels` · `SciPy` · `matplotlib` · `openpyxl` · `pytest` · `SPSS` · `Excel VBA` ·
信用評分卡 · cutoff 策略 · Vintage 與滾動率分析 · KRI 架構 · 假設檢定 · 迴歸診斷
