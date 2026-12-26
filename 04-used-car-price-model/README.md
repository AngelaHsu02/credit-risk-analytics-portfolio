**English** | [繁體中文](README.zh-TW.md)

# 04 · Used-car price model: exploratory prototype

> **Question:** Underwriters valued vehicle collateral by looking prices up in printed used-car guides.
> Can a statistical model estimate the price from vehicle attributes instead?

**Status: exploratory prototype, not deployed.** It was built for two compact models. The lessons learned
below are the main result.

## Approach

1. **Data preparation (Excel VBA).** The price guides list one row per trim and one column per model year.
   VBA macros [`vba/`](vba) did the following:
   - cleaned the layout
   - split the regulatory type code into parts
   - created a sheet per model year and reshaped the table from wide to long (one row per trim × model year)
   - merged the years into one modelling table
2. **Hedonic regression (SPSS).** Used price was regressed on:
   - new-car price
   - vehicle age in months
   - equipment dummies (ABS, airbags, keyless entry, cruise control, wheels, lights)
   - trim or type-code dummies
3. **Multicollinearity.** Equipment and new price are largely determined by trim, so the full model had
   extreme VIFs. Two remedies were tested: mean-centering, and grouping the 9 type codes into 3 platforms.

## Reproduction (synthetic)

`car_price_model.py` simulates a guide-book table for one compact model: 3 platforms × 3 grades × 10 model
years, convex depreciation, and equipment premiums.

```bash
python car_price_model.py   # writes outputs/vif_comparison.csv, model_comparison.csv, holdout_pred_vs_actual.png
```

| Step | Adj. R² | Max VIF | Terms with VIF > 10 | VIF age | VIF age² | VIF new_price |
|---|---|---|---|---|---|---|
| 1 Full: 9 type-code dummies, raw age² | 0.987 | 121.2 | 11 | 49.2 | 43.4 | 97.1 |
| 2 Age mean-centered | 0.987 | 121.2 | 9 | 8.6 | 2.5 | 97.1 |
| 2b Type-code dummies also centered | 0.987 | 121.2 | 9 | 8.6 | 2.5 | 97.1 |
| 3 **Final**: 3 platform groups, age centered | 0.986 | 15.1 | 1 | 8.5 | 2.5 | 9.0 |

**What the steps show**
- **Centering fixes the right problem only.** It removes the collinearity between `age` and `age²` (VIF 49 → 9 and 43 → 2.5) without changing the fit. It does **nothing** for main-effect dummies (step 2b): their VIFs are unchanged, because centering cannot remove the overlap between type code, equipment and new price.
- **Reducing redundant categories does.** Grouping type codes into platforms cuts the max VIF from 121 to 15 at almost no cost in fit.
- The remaining VIF (`platform_C`, 15) reflects real confounding: the newest platform only exists in young vehicles. That is a limitation of the data, not of the model.

![Hold-out](outputs/holdout_pred_vs_actual.png)

Hold-out on 128 rows: RMSE 1.49 (10k TWD), MAPE 3.2%. Synthetic guide-book data is much cleaner than real listings, so this is an upper bound.

## Why it was not deployed: lessons learned

| Issue | Detail |
|---|---|
| **Data rights** | Price guides are copyrighted publications. Building a database from them needed a data agreement, not manual keying. |
| **History length** | Only about 13–17 months of guide editions were available at the start. That is too short to separate depreciation from market cycles. |
| **Missing attributes** | Mileage, condition, colour and facelift timing move prices but were not available. |
| **System fields** | The loan system stored only brand, model, year and month. Even a good model could not be fed at the point of application without new data capture. |

Next steps would have been: a dealer-transaction data source, attribute capture in the application
system, then a model across all makes with depreciation curves by segment.

## Original code

- [`spss/`](spss): hedonic regression syntax for the two prototype models (correlations, dummy coding, centering, VIF and tolerance diagnostics)
- [`vba/`](vba): recorded and edited Excel macros used for data preparation:

| File | Purpose |
|---|---|
| `clean_guide_table.bas` | Unhide, drop unused columns, split type code by `/`, rename headers |
| `create_year_sheets.bas` | Create one sheet per model year from a list |
| `wide_to_long_single_year.bas` / `wide_to_long_all_years.bas` | Filter each model-year column and stack into a long table with a `year` field |
| `merge_year_sheets.bas` | Append all year sheets into one modelling table |
