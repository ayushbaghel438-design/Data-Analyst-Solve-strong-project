# Data-Analyst-Solve-strong-project
# Sales Performance Analysis: Excel, Python, SQL & Power BI

End-to-end sales analysis on a synthetic e-commerce dataset (1,702 raw rows, Jan 2025 – Jun 2026). The same business questions are solved in **four tools**, and every result is reconciled across all of them to prove the cleaning and logic are correct.

> **Dataset:** synthetic, for practice only. All amounts are in INR.

---

## Business Problem
Revenue is not growing the way management expects. The goal is to find **what is driving sales, where they are falling, which products are weak, and what actions to take.**

## Headline Results (Delivered orders only)
| Metric | Value |
|---|---|
| Net revenue | **₹12,483,242.5** |
| Delivered orders | **1,042** |
| Units sold | **2,083** |
| Average order value | **₹11,980** |
| Cancellation rate / Return rate | **8.0% / 3.7%** |

These numbers match exactly in Excel, Python, SQL Server and Power BI.

## Key Insights
1. **Revenue is down 9.3%** (Jan–May 2026 vs 2025) because **fewer customers are buying**: orders fell 18.6% while average order value rose 11.5%. 107 customers who bought in 2025 have not ordered in 2026; they generated 41% of 2025 revenue.
2. **Smartphone growth (+160%) hides a Laptop decline (−47%).** 64% of revenue comes from just 4 products, so results swing with a few high-value orders.
3. **Weakest products:** Notebook Set, Water Bottle, Fiction Book, Biography and Exam Guide together give only 1.5% of revenue. Fashion fell 37% in 2026.
4. **East region has only 26 customers** (other regions have 86–99) but the **highest spend per customer**, so the gap is customer acquisition, not spending.
5. **Cancelled and returned orders lock up ₹18.4L** (14.8% of delivered revenue); 47% of it is Electronics.

Full write-up: [`report/case_study.md`](report/case_study.md)

---

## Tools and Skills Used
| Tool | What was done |
|---|---|
| **Excel** | Data cleaning, formulas (`INDEX/MATCH`, `SUMIFS`, `COUNTIF`), PivotTables, slicers, dashboard |
| **Python** (pandas, matplotlib) | Profiling, cleaning, outlier check (IQR), EDA, visualizations |
| **SQL Server** (T-SQL) | Joins across 4 tables, view, CTEs, window functions (`RANK`, `LAG`, running totals) |
| **Power BI** | Data model, relationships, date table, DAX measures, interactive dashboard |

## Data Cleaning (what was fixed and why)
| Issue | Count | Fix |
|---|---|---|
| Exact duplicate rows | 12 | Removed (first copy kept). Keeping them would overstate revenue by ₹38,465 |
| Missing `Customer_Name` | 11 | Filled from `customers` table using `customer_id` (100% match verified first) |
| Missing `Region` | 13 | Same lookup as above |
| Missing `Discount` | 11 | Calculated as `discount_amount / gross_sales` (not assumed 0) |
| `Order_Date` stored as text | all | Converted to a real date |
| Net sales formula | 0 mismatches | `Quantity × Unit_Price × (1 − Discount)` verified on every row |

**Rules used:** only `Delivered` orders count as completed sales; orders are counted as unique `Order_ID` (one order can have many item rows).

## Repository Structure
```
├── data/        # raw CSV files (sales_data_raw, customers, products, orders, order_items)
├── excel/       # cleaned workbook, PivotTables and dashboard
├── python/      # Jupyter notebooks (cleaning and EDA)
├── sql/         # T-SQL queries for SQL Server
├── powerbi/     # .pbix dashboard file
├── report/      # case study and assumptions
└── images/      # dashboard screenshots
```

## Dashboard Preview
| Excel Dashboard | Power BI Dashboard |
|---|---|
| ![Excel dashboard](images/excel_dashboard.png) | ![Power BI dashboard](images/powerbi_dashboard.png) |


| ![Excel dashboard]


<img width="1850" height="641" alt="image" src="https://github.com/user-attachments/assets/6544f655-2479-47c3-ba48-c57c3a2e2aa0" />



 ![Power BI dashboard]



 
<img width="1359" height="750" alt="image" src="https://github.com/user-attachments/assets/20537e83-ac03-401b-9e33-14e4824a0a72" />



## How to Run
**Python**
```bash
pip install pandas matplotlib jupyter
cd python
jupyter notebook
```
Put `sales_data_raw.csv` and `customers.csv` in `data/`, then run the notebook top to bottom. The last cells print a reconciliation check.

**SQL Server**
1. Create a database and import the 4 CSV files (`customers`, `products`, `orders`, `order_items`) using *Import Flat File*.
2. Open `sql/sales_queries.sql` and run it section by section.

**Power BI**
Open `powerbi/*.pbix`. Model: `customers → orders → order_items ← products`, plus a date table linked to `orders[order_date]`.

## Reconciliation (same answer in every tool)
| Check | Excel | Python | SQL | Power BI |
|---|---|---|---|---|
| Rows after de-duplication | 1,690 | 1,690 | 1,690 | 1,690 |
| Delivered revenue | 12,483,242.5 | 12,483,242.5 | 12,483,242.5 | 12,483,243 |
| Delivered orders | 1,042 | 1,042 | 1,042 | 1,042 |
| Units sold | 2,083 | 2,083 | 2,083 | 2,083 |

## Recommendations
1. Win back the 107 lapsed customers with a targeted offer (biggest opportunity).
2. Investigate the Laptop decline (price, stock, cancellations).
3. Add confirmation for high-value orders to reduce Electronics cancellations.
4. Grow customer acquisition in East through referrals and local campaigns.
5. Bundle low-price Books and Fashion items with high-value products.

## Limitations
June 2026 is incomplete (data ends 23 June). The data has no price, stock or campaign information, so the causes are indicators that need validation.

## Author
**Ayush Baghel** · Aspiring Data Analyst
[GitHub](https://github.com/ayushbaghel438-design) · [LinkedIn](https://linkedin.com/in/ayush-baghel-91b64a396)
