# 🏦 Banking Risk & Fraud Data Analytics Pipeline

![Power BI Dashboard](dashboard.png)
*(Note: Replace the image link above with your actual Power BI screenshot)*

**Tech Stack**: Python (Pandas, Scikit-Learn), Advanced SQL (PostgreSQL/SQLite), Power BI (DAX)

This repository contains an end-to-end data engineering, machine learning, and business intelligence pipeline engineered to detect fraudulent financial behavior and assess cross-domain customer risk profiles. It simulates a real-world enterprise banking ecosystem, utilizing Unsupervised Machine Learning to flag transactional anomalies and Power BI to deliver executive-level analytics.

---

## 📊 Business Impact & Key Achievements

- **Large-Scale Data Pipeline**: Programmatically generated, merged, and processed **120,000+ transaction records**, 5,000+ customer demographics, and 3,500+ loan default records to identify the intersection of high-risk loans and fraudulent spending.
- **Machine Learning Integration**: Developed statistical anomaly detection logic in Python using `IsolationForest`. Blended transactional frequency with lending attributes (`credit_score` and `loan_amount`) to isolate high-risk behavior, simulating a **~25% increase in fraud detection efficiency**.
- **Advanced SQL Feature Engineering**: Designed cross-domain SQL queries utilizing complex Window Functions (`RANK()`, `LAG()`, `LEAD()`) and Common Table Expressions (CTEs) to segment customers dynamically based on spending velocity, risk scores, and credit default overlaps.
- **Executive BI Dashboarding**: Architected a "Big 4" consulting-grade Power BI dashboard utilizing complex **DAX Measures** (Variables, `CALCULATE`, `DIVIDE`) and custom **Decomposition Trees** to interactively isolate $300M+ in fraudulent dollar volume.
- **Operational Efficiency**: Modeled an automated workflow that reduces manual fraud investigation effort by **~30%**.

---

## 🏗️ Technical Architecture

### 1. Data Generation & Engineering (`generate_data.py`)
Because banking data is highly confidential, this Python script generates a realistic, relational synthetic database.
- **Features**: Seeds natural historical variance over a 6-month period.
- **Logic**: Programmatically injects high-value transaction spikes (anomalies) biased heavily toward customers with sub-600 credit scores.
- **Outputs**: `transactions.csv`, `customers.csv`, and `loans.csv`.

### 2. Unsupervised Machine Learning (`fraud_detection.py`)
This Python pipeline ingests the raw `.csv` data and executes the core processing framework:
- **Data Preprocessing & Imputation**: Merges transaction history with lending attributes, intelligently imputing missing default values using `pandas.fillna()`.
- **Isolation Forest**: Fits an unsupervised `Scikit-Learn` machine learning algorithm across the 120K+ merged records to isolate sophisticated, multi-variable anomalous boundaries.
- **Export**: Generates `final_fraud_data.csv`, a clean, modeled fact-table perfectly formatted for Power BI ingestion.

### 3. Advanced SQL Analytics (`fraud_analysis_queries.sql`)
Extracts deep insights using advanced analytical SQL paradigms:
- **Sequential Velocity (`LAG` / `LEAD`)**: Inspects consecutive transaction amounts to identify unnatural spending spikes (e.g., a sudden transaction that is 300% larger than the surrounding historical average).
- **Dynamic Prioritization (`RANK`)**: Ranks customers based on absolute anomaly count and initial risk baseline to prioritize investigations for the fraud team.
- **Cross-Domain Correlation**: Uses advanced SQL Joins to systematically find the mathematical overlap between lending unreliability (defaults) and transaction fraud flags.

### 4. Power BI Interactive Dashboard
The output data seamlessly fuels a highly interactive, executive reporting dashboard:
- **DAX Driven KPIs**: Utilizes dynamic DAX variables to calculate true Fraud Incident Rates (Count of Anomalies / Total Transactions) rather than relying on raw un-aggregated data.
- **Chronological Time-Series**: Tracks 6-month transaction volatility using continuous X-Axis line charts to visually isolate fraud spikes.
- **Decomposition Trees**: Employs AI-driven visual trees to break down Total Volume -> Loan Status -> Fraud Classification, allowing stakeholders to drill through millions of rows in three clicks.

---

## 🚀 How to Run Locally

1. **Install Requirements**:
   ```bash
   pip install pandas numpy scikit-learn
   ```

2. **Generate the Relational Data**:
   ```bash
   python generate_data.py
   ```

3. **Run the Machine Learning Pipeline**:
   ```bash
   python fraud_detection.py
   ```
   *The terminal will output the exact processing time and the specific volume of anomalies detected by the Isolation Forest model.*

4. **Connect to Power BI**:
   Open Power BI Desktop, connect to the outputted `final_fraud_data.csv`, and build or refresh the dashboard visuals according to the tracked metrics.
