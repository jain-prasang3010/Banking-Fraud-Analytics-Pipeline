/* PROJECT: Comprehensive Banking Risk & Fraud Analytics
   PURPOSE: Feature Engineering & Customer Segmentation using SQL Window Functions
   AUTHOR: Prasang Jain
*/

-- -----------------------------------------------------------------------------
-- 1. IDENTIFYING SPENDING VELOCITY (using LAG & LEAD)
-- -----------------------------------------------------------------------------
WITH TransactionSequence AS (
    SELECT 
        customer_id, 
        transaction_date, 
        amount,
        LAG(amount) OVER(PARTITION BY customer_id ORDER BY transaction_date) as prev_amount,
        LEAD(amount) OVER(PARTITION BY customer_id ORDER BY transaction_date) as next_amount
    FROM final_fraud_data
)
SELECT 
    customer_id, 
    transaction_date, 
    amount, 
    prev_amount, 
    next_amount,
    (amount - prev_amount) AS spike_vs_prev
FROM TransactionSequence 
WHERE amount > (prev_amount * 3) -- Transaction spike > 300%
  AND amount > (next_amount * 3)
ORDER BY spike_vs_prev DESC;


-- -----------------------------------------------------------------------------
-- 2. CUSTOMER SEGMENTATION BASED ON SPENDING BEHAVIOR & RISK SCORE (using RANK)
-- -----------------------------------------------------------------------------
WITH CustomerRiskBase AS (
    SELECT 
        customer_id,
        MAX(risk_score) as risk_score,
        COUNT(CASE WHEN is_fraud = -1 THEN 1 END) as anomaly_count,
        SUM(amount) as total_transaction_volume,
        MAX(amount) as max_single_transaction
    FROM final_fraud_data
    GROUP BY customer_id
),
RiskSegmentation AS (
    SELECT 
        customer_id,
        risk_score,
        anomaly_count,
        CASE 
            WHEN risk_score > 80 AND anomaly_count >= 3 THEN 'Critical High-Risk'
            WHEN risk_score > 50 AND anomaly_count > 0 THEN 'Moderate Risk - Monitor'
            WHEN anomaly_count = 0 THEN 'Low Risk - Typical'
            ELSE 'Unclassified'
        END AS risk_segment,
        -- Ranking customers by anomaly count and risk severity
        RANK() OVER(ORDER BY anomaly_count DESC, risk_score DESC) as investigation_priority_rank
    FROM CustomerRiskBase
)
SELECT 
    customer_id, 
    risk_score, 
    anomaly_count, 
    risk_segment, 
    investigation_priority_rank
FROM RiskSegmentation
WHERE risk_segment != 'Low Risk - Typical'
ORDER BY investigation_priority_rank ASC;


-- -----------------------------------------------------------------------------
-- 3. ASSESSING RAPID SUCCESSIVE TRANSACTIONS (using LEAD for Time Differences)
-- -----------------------------------------------------------------------------
WITH TimeElapsed AS (
    SELECT 
        customer_id,
        transaction_date,
        amount,
        LEAD(transaction_date) OVER(PARTITION BY customer_id ORDER BY transaction_date) as next_transaction_date
    FROM final_fraud_data
    WHERE is_fraud = -1 -- Focused strictly on flagged transactions
)
SELECT 
    customer_id,
    transaction_date,
    next_transaction_date,
    amount,
    -- Simulating DATEDIFF logic in standard SQL for duration between events
    CAST((JULIANDAY(next_transaction_date) - JULIANDAY(transaction_date)) * 24 * 60 AS INTEGER) as minutes_until_next_tx
FROM TimeElapsed
WHERE minutes_until_next_tx < 5 -- Flagging back-to-back anomalies within 5 minutes
ORDER BY minutes_until_next_tx ASC;


-- -----------------------------------------------------------------------------
-- 4. CROSS-DOMAIN ANALYSIS: LOAN DEFAULTS VS TRANSACTION FRAUD
-- -----------------------------------------------------------------------------
-- This query identifies the intersection between poor lending outcomes (low credit, defaults)
-- and high-velocity transaction anomalies, providing a holistic "True Risk" view.

WITH CustomerLoanRisk AS (
    SELECT 
        customer_id,
        MAX(loan_status) as last_loan_status,
        MIN(credit_score) as worst_credit_score, -- Lowest score during period
        MAX(loan_amount) as peak_loan_exposure
    FROM final_fraud_data
    WHERE loan_status != 'none'
    GROUP BY customer_id
),
TransactionRisk AS (
    SELECT
        customer_id,
        COUNT(CASE WHEN is_fraud = -1 THEN 1 END) as total_fraud_flags
    FROM final_fraud_data
    GROUP BY customer_id
)
SELECT 
    c.customer_id,
    c.last_loan_status,
    c.worst_credit_score,
    c.peak_loan_exposure,
    t.total_fraud_flags,
    CASE
        WHEN c.last_loan_status = 'default' AND t.total_fraud_flags > 2 THEN 'Extreme Priority (Defaulted + Transacting Anomalously)'
        WHEN c.last_loan_status = 'default' THEN 'Credit Risk Only'
        WHEN t.total_fraud_flags > 2 THEN 'Transaction Risk Only'
        ELSE 'Stable'
    END AS holistic_risk_assessment
FROM CustomerLoanRisk c
JOIN TransactionRisk t ON c.customer_id = t.customer_id
WHERE c.last_loan_status = 'default' OR t.total_fraud_flags > 0
ORDER BY t.total_fraud_flags DESC, c.worst_credit_score ASC;