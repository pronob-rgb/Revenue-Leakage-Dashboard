# Revenue Leakage by Logistics: Olist E-Commerce Dashboard

An end-to-end analysis (PostgreSQL, Excel, Power BI) that quantifies how much revenue and freight value is put at risk by late deliveries on a Brazilian e-commerce marketplace, pinpoints where in the delivery chain delays originate, ranks sellers by delivery performance, and estimates how much could be recovered by reducing the SLA breach rate.

![Dashboard preview](Images/Front_page.png)

## Business Problem

Late deliveries hurt a marketplace twice: customers leave bad reviews or cancel, and the revenue and freight tied to those orders is put at risk. This project answers four questions:

1. How much revenue and freight is tied to late-delivered orders, and when does it spike?
2. Where does the delay originate: the seller (shipping stage) or the carrier (transit stage)?
3. Which sellers drive the most delays, and which perform best?
4. If the SLA breach rate were reduced, how much revenue and freight could be recovered?

## Dataset

| | |
|---|---|
| **Name** | Brazilian E-Commerce Public Dataset by Olist |
| **Publisher** | Olist (Brazilian marketplace), shared publicly on Kaggle |
| **Content** | Real, anonymised orders placed on Olist, spanning Sep 2016 to Aug 2018 |
| **Format** | Multiple relational CSV files |
| **Licence** | CC BY-NC-SA 4.0 (non-commercial use, attribution required) |

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Six CSV files were loaded into PostgreSQL: orders, order items, order payments, order reviews, products and the category-name translation. The analysis itself uses **orders**, **order_items** (price, freight, seller, shipping limit date) and **order_reviews** (review score).

## Tools Used

- **PostgreSQL**: data loading, cleaning and aggregation
- **Excel**: executive summary and What-If scenario model
- **Power BI**: data model, DAX measures and all visualisation

## Approach

### 1. Load the raw data (`data_load.sql`)
Created the tables in PostgreSQL and loaded the six Olist CSVs with `COPY`.

### 2. Filter and clean orders (`Filter_Clean_Orders.sql`)
Kept only orders with status `delivered` and removed rows where the delivered date or the estimated delivery date was NULL, since lateness cannot be measured without both. Dates were cast to `DATE` so lateness is compared at day level.

### 3. Define a late order
An order is **late** when `order_delivered_customer_date > order_estimated_delivery_date`. This definition drives every metric in the project.

### 4. Monthly shipping leakage (`monthly_shipping_leakage.sql`)
Joined clean orders to order items and aggregated by purchase date: total orders, late orders, late-order percentage, **freight value** on late orders and **order value** (item price) on late orders. This is the base of the Revenue Dashboard page.

### 5. Delay categories (`Delay_Categories.sql`)
Split each late order into the stage where the delay started:
- **Shipping delay**: the seller handed the parcel to the carrier after the shipping limit date.
- **Carrier delay**: the seller handed over on time, but the order still arrived after the estimated date.

For each stage it computes order counts, average delay in days and each stage's share of all late orders.

### 6. Seller performance ranking (`Seller_Perf_Ranking.sql`)
Built a per-seller table with total revenue (price plus freight), total orders, on-time and late hand-overs to the carrier, late-delivery percentage, average review score (averaged per order first), and a dense rank by number of late deliveries. The top 10 best and worst sellers feed the last dashboard page.

### 7. Cancelled orders (`Cancelled_orders.sql`)
Counted cancelled orders and their value per seller to add cancellation context to seller performance.

### 8. Excel executive summary and What-If model (`olist_executive-What_IF.xlsx`)
Loaded the SQL outputs into Excel and built a scenario selector for SLA improvement: **Conservative (10%)**, **Moderate (25%)** and **Aggressive (50%)**. The selected scenario scales total late-order freight and revenue to give projected freight cost recovered and projected revenue saved.

### 9. Power BI dashboard (`Revenue_Leakage_Dashboard.pbix`)
Imported the result tables, created a `_Measures` table (SLA Breach Rate, Seller Late Rate, Total Late Orders, Dynamic Freight Recovery, Dynamic Revenue Recovery), a Value vs. Count field parameter, and an SLA Reduction Target what-if parameter, then built four report pages.


## Dashboard Preview

| Overall leakage and stats | Revenue recovery model | Seller analysis | Top 10 sellers |
|---|---|---|---|
| ![Page 1](Images/Front_page.png) | ![Page 2](Images/Revenue_recovery_model.png) | ![Page 3](Images/Seller_analysis.png) | ![Page 4](Images/Top10_stats.png) |

## Dashboard Pages

1. **Revenue Dashboard**: KPI cards (late-order value, freight on late orders, SLA breach rate), Monthly Late Deliveries Trend (line chart), Delay Stage Breakdown (pie chart), date slicer and Value vs. Count toggle.
2. **What If**: SLA reduction target slicer with cards for Dynamic Revenue Recovery and Dynamic Freight Recovery.
3. **Seller Analysis**: gauges for cancelled orders, delayed deliveries and on-time deliveries; cards for average review rating, seller late rate and SLA ranking with revenue; seller and date slicers.
4. **Best and Worst Rated Sellers**: top 10 best and worst performing seller IDs.


> Dashboard is available under Power BI folder.

## Key Insights

*Period: Jan 2017 to Aug 2018, delivered orders only. Values are in Brazilian reais (R$). Late rates are counted per order; value and freight are summed from order items.*
 
- **Scale of leakage:** 6,531 of 96,203 orders (6.8%) arrived late, putting **R$986K** of product value and **R$165K** of freight at risk. Late orders missed the estimated date by about 10.6 days on average.
- **Concentrated in three months:** November 2017, February 2018 and March 2018 account for 48% of all late orders.
- **Q1 2018 was the worst quarter:** 2,657 late orders (12.9% breach rate), worth R$383K, or 39% of all late-order value.
- **March 2018 was the peak:** 1,328 late orders worth R$187K, a 19.0% breach rate.
- **November 2017 spike:** the breach rate jumped from 4.2% in October to 12.4% (904 late orders, R$126K).
- **June 2018 performed best:** a 1.2% breach rate (71 late orders).
- **Carrier stage dominates:** in 77.7% of late orders the seller handed over on time; in 22.3% the hand-over was late.
- **Seller hand-overs are concentrated:** 10% of sellers (297 of 2,970) account for 78% of late hand-overs, while handling 53% of seller orders.
- **Recovery potential:** assuming value scales in proportion with late deliveries, a 25% reduction would protect about **R$246K** of product value and **R$41K** of freight; a 50% reduction about **R$493K** and **R$82K**.

## Recommendations

1. Add carrier capacity and delivery-estimate buffers ahead of November and Q1.
2. Prioritise carrier performance reviews, since they account for most late orders, while keeping seller hand-over SLAs in place.
3. Put the worst-performing sellers on SLA improvement plans and use the best performers as benchmarks.
4. Use the What If page to set a realistic SLA reduction target and size the recovery opportunity.

## How to Open

1. Download `Revenue_Leakage_Dashboard.pbix`.
2. Open it in **Power BI Desktop** (free) and navigate with the page buttons.

## Repository Structure

```
├── Cleaned data
├── Excel/
├── Images/
├── Power BI/
├── Sql/
├── README.md
```

## Author

**Pronob**: aspiring data analyst

  Email: pronobbhatt@gmail.com


  Other project: [E-Commerce funnel analysis dashboard: https://github.com/pronob-rgb/E-commerce-funnel-analysis]

---
*Data: Olist, Brazilian E-Commerce Public Dataset (CC BY-NC-SA 4.0).*
