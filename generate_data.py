import pandas as pd
import numpy as np
import datetime

def generate_data():
    print("Generating synthetic banking data...")
    np.random.seed(42)
    
    # 1. Customers
    num_customers = 5000
    customer_ids = np.arange(1, num_customers + 1)
    customers = pd.DataFrame({'customer_id': customer_ids})
    customers.to_csv('customers.csv', index=False)
    print(f"Generated {num_customers} customers.")
    
    # 2. Loans
    num_loans = 3500
    loan_cust_ids = np.random.choice(customer_ids, num_loans, replace=False)
    loans = pd.DataFrame({
        'customer_id': loan_cust_ids,
        'loan_amount': np.random.uniform(5000, 50000, num_loans).round(2),
        'credit_score': np.random.randint(300, 850, num_loans),
        'loan_status': np.random.choice(['active', 'defaulted', 'paid_off'], num_loans, p=[0.7, 0.1, 0.2])
    })
    loans.to_csv('loans.csv', index=False)
    print(f"Generated {num_loans} loans.")
    
    # 3. Transactions
    num_transactions = 120000
    trans_cust_ids = np.random.choice(customer_ids, num_transactions)
    
    start_date = datetime.datetime.now() - datetime.timedelta(days=180)
    dates = [start_date + datetime.timedelta(
                 days=int(np.random.randint(0, 180)), 
                 hours=int(np.random.randint(0, 24)), 
                 minutes=int(np.random.randint(0, 60))
             ) for _ in range(num_transactions)]
             
    amounts = np.random.exponential(scale=100, size=num_transactions).round(2)
    risk_scores = np.random.uniform(0, 100, num_transactions).round(2)
    
    transactions = pd.DataFrame({
        'transaction_id': np.arange(1, num_transactions + 1),
        'customer_id': trans_cust_ids,
        'transaction_date': dates,
        'amount': amounts,
        'risk_score': risk_scores
    })
    
    # Inject anomalies (simulating fraud, especially for sub-600 credit scoring overlap)
    anomaly_indices = np.random.choice(transactions.index, size=int(num_transactions * 0.05), replace=False)
    transactions.loc[anomaly_indices, 'amount'] = transactions.loc[anomaly_indices, 'amount'] * np.random.uniform(10, 50, len(anomaly_indices))
    transactions.loc[anomaly_indices, 'risk_score'] = np.random.uniform(80, 100, len(anomaly_indices))
    
    transactions.to_csv('transactions.csv', index=False)
    print(f"Generated {num_transactions} transactions with synthetic anomalies.")
    print("Data generation complete.")

if __name__ == "__main__":
    generate_data()
