# RFM-Based Customer Segmentation & Churn Risk Analysis

**Tools:** PostgreSQL · pgAdmin · Power BI  
**Dataset:** UCI Online Retail Dataset — UK Based Online Retailer (2010–2011)  
**Domain:** E-Commerce · Retail Analytics

---

## Project Overview

Analyzed 541,909 transactions from a UK based online retailer to segment customers using the RFM (Recency, Frequency, Monetary) framework. Covers the full analytics workflow — data cleaning, EDA, RFM scoring, segmentation, business query analysis, and a three page interactive Power BI dashboard.

---

## Business Context

Online retailers often treat all customers the same regardless of purchase behavior. This project segments customers based on transaction history to identify revenue drivers, churn risk, and growth opportunities.

---

## Dataset

| Field | Detail |
|---|---|
| Source | UCI Machine Learning Repository — Online Retail Dataset |
| Time Period | December 2010 to December 2011 |
| Raw Records | 541,909 transactions |
| Key Columns | InvoiceNo, StockCode, Description, Quantity, InvoiceDate, UnitPrice, CustomerID, Country |

**Dataset Link:** [UCI Online Retail Dataset](https://archive.ics.uci.edu/dataset/352/online+retail)  
**License:** CC BY 4.0 — Creative Commons Attribution 4.0 International

---

## Tools & Technologies

**PostgreSQL & pgAdmin**
- Database creation, data cleaning, RFM scoring, business query analysis
- SQL: CTEs, window functions (NTILE, ROW_NUMBER, PERCENTILE_CONT), CASE WHEN, aggregations, subqueries, JOIN operations

**Power BI Desktop**
- DAX measures and calculated columns, data modeling, conditional formatting, slicers, map visual, pie and donut charts.

---

## Project Workflow

### Step 1 — Database Setup
Created `retail_db` in pgAdmin. Defined schema and imported the UCI Online Retail dataset. Successfully loaded 541,909 rows.

### Step 2 — Data Profiling
Profiled all columns before cleaning to understand data quality issues:

| Issue | Count |
|---|---|
| NULL CustomerIDs | 135,080 rows (24.9%) |
| Negative quantities | Returns and cancellations |
| Zero unit prices | Data quality issues |
| NULL descriptions | 1,454 rows |

### Step 3 — Data Cleaning & Feature Engineering
Created `clean_transactions` excluding NULL CustomerIDs, zero or negative quantities, and zero or negative unit prices. Original raw table preserved untouched. Engineered revenue column — Quantity × UnitPrice.

**Final clean dataset: 397,884 rows — 73% of original, 4,338 unique customers.**

### Step 4 — EDA on RFM Metrics
Ran distribution analysis using MIN, MAX, AVG, MEDIAN and PERCENTILE to determine the right scoring method per metric:

| Metric | Min | Max | Average | Median | NTILE Safe? |
|---|---|---|---|---|---|
| Recency | 0 days | 373 days | 91.54 | 50 | Yes |
| Frequency | 1 order | 209 orders | 4.27 | 2 | No |
| Monetary | $3.75 | $280,206 | $2,054 | $674 | No |

Frequency and monetary were heavily skewed — NTILE would produce meaningless segments. Fixed thresholds applied instead.

### Step 5 — RFM Scoring

**Recency** — NTILE(5) DESC. Lower days = more recent = higher score.

**Frequency** — Fixed thresholds:
| Score | Orders |
|---|---|
| 5 | 13+ |
| 4 | 7–12 |
| 3 | 4–6 |
| 2 | 2–3 |
| 1 | 1 |

**Monetary** — Fixed thresholds:
| Score | Spend |
|---|---|
| 5 | $10,000+ |
| 4 | $3,000–$9,999 |
| 3 | $1,000–$2,999 |
| 2 | $674–$999 |
| 1 | Below $674 |

### Step 6 — Customer Segmentation
4,338 customers classified into 7 segments using CASE WHEN on r_score and f_score. m_score used for prioritization within segments, not classification.

Note: added `r_score >= 3` to Loyal Customers after finding high-frequency customers with 370+ days inactivity were incorrectly classified as Loyal.

| Segment | Customers | Condition |
|---|---|---|
| Need Attention | 1,471 | r IN(2,3), f IN(1,2,3) |
| Lost | 832 | r=1, f<=2 |
| Promising Customers | 714 | r>=4, f<=2 |
| Loyal Customers | 483 | f>=4, r>=3 |
| Potential Loyalists | 446 | r IN(4,5), f=3 |
| At Risk | 212 | r<=2, f>=3 |
| Champions | 180 | r=5, f=5 |

### Step 7 — Business Query Analysis

| # | Question | Finding |
|---|---|---|
| 1 | Which segment drives the most revenue? | Champions drive 36.37% of revenue from just 180 customers |
| 2 | How much revenue is at stake from At Risk customers? | 212 customers — $393K historical revenue at stake |
| 3 | Which country has the highest transaction value? | Netherlands — $121 avg per order |
| 4 | How do Champions behave compared to other segments? | Champions average 27 orders and $18,004 per customer |
| 5 | What products do Champions buy most? | JUMBO BAG RED RETRO (558), WHITE HANGING HEART (479), REGENCY CAKESTAND (448) |
| 6 | What is the average order value by segment? | Champions AOV $18,004 — 4x higher than Loyal Customers at $4,401 |
| 7 | How many customers bought only once? | 1,493 customers — 34% of total base |
| 8 | Where are At Risk customers located? | 92% UK based — 196 out of 212 |
| 9 | Do top customers follow the Pareto Principle? | Top 10% (434 customers) drive 61.38% of revenue — 47 already At Risk |
| 10 | When is revenue highest? | November 2011 — $1,161,817, Black Friday peak |

---

## Power BI Dashboard

### Data Model
`rfm_final` and `clean_transactions` connected on customerid — one to many. `customer_country_view` — PostgreSQL view assigning each customer their most frequent transaction country using ROW_NUMBER() to avoid inflating customer counts.

---

### Page 1 — Executive Overview

- 180 Champions generate 36.37% of total revenue — smallest segment, highest impact
- 34% of customers made only one purchase — significant retention gap
- Revenue peaks in November — Black Friday drives the Q4 spike
- UK accounts for 3,920 out of 4,338 total customers

---

### Page 2 — Segment Behaviour

- Champions score 5, 5, 4.28 across RFM — strongest across all three metrics
- At Risk shows low r_score but high f_score — frequent buyers who have gone quiet
- Loyal Customers — UK contributes $1.69M with 428 customers
- Need Attention peaks in October — window to re-engage before holiday season

---

### Page 3 — Action & Risk

- 108 out of 212 At Risk customers in 91–180 day bucket — most recoverable, first priority for win-back
- EIRE highest average revenue per customer at $86K — highest value international market
- 42.73% of single-purchase customers are in Need Attention — largest one-time buyer segment
- Converting 20% of Promising Customers to Loyal behavior = $628K revenue opportunity

---

## DAX Measures

| Measure | Description |
|---|---|
| Champion Revenue % | % of total revenue from Champions |
| At Risk Revenue % | % of total revenue from At Risk segment |
| Loyalty Opportunity | Revenue if 20% of Promising convert to Loyal avg spend ($628,480) |
| Is Top 10% | Flags top 434 customers by monetary value using RANKX |
| Recency Bucket | Classifies At Risk customers by inactivity period (0–90, 91–180, 181–270, 271+ days) |

---

## Key Business Insights

### Revenue & Segmentation
- **Champions** — 180 customers (4% of base) drive 36.37% of revenue. Losing one Champion = losing 4 Loyal Customers worth of revenue
- **Pareto confirmed** — top 10% (434 customers) drive 61.38% of revenue. 47 already At Risk or Need Attention
- **Need Attention** — 1,471 customers, $1.18M revenue, third highest across all segments
- **Loyalty Opportunity** — 20% conversion of Promising Customers = $628K additional revenue

### Priority Segments
- **At Risk** — 212 customers, $393K at stake. Higher f_score than Need Attention — stronger purchase history, better re-engagement probability. Being lost quietly
- **Need Attention** — 42.73% of all single-purchase customers sit here. Higher r_score than At Risk but low frequency — visited recently but never converted to repeat buyers
- **Champion products as cross-sell lever** — top Champion products should be promoted to Promising and Need Attention segments with targeted offers

### Geographic
- **UK dominates** — 3,920 out of 4,338 customers. 196 out of 212 At Risk are UK based — win-back focus should be domestic
- **EIRE** — small customer count, highest average lifetime spend at $86K per customer, followed by Netherlands

### At Risk Urgency
- **108 customers** in 91–180 day bucket — last purchased 3 to 6 months ago, most recoverable
- **69 customers** in 0–90 day bucket — most recent, highest re-engagement probability

### Seasonality
- November 2011 — $1,161,817, highest revenue month driven by Black Friday
- Need Attention peaks in October — optimal re-engagement window before holiday season

---

## Data Limitations

- **Incomplete December 2011** — only 9 days recorded. Not suitable for seasonal benchmarking or year-over-year comparison
- **Multi-country customers** — 8 customers (0.18%) transacted across multiple countries. `customer_country_view` assigns highest revenue country per customer
- **Descriptive not predictive** — RFM is based on historical behavior. Logistic regression or churn model would be a natural next step


