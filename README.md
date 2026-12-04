
# PesaPap Growth Analytics

## Project Summary
This project analyses PesaPap customer registrations, transactions and customer activity. The aim is to understand how customers use the platform and find ways to improve business growth.

## Database Tables

### 1. Users Table
- Stores customer information.
- **Primary Key (PK):** `user_id`
- Contains signup date, county and acquisition channel.

### 2. Transactions Table
- Stores customer transaction details.
- **Primary Key (PK):** `txn_id`
- **Foreign Key (FK):** `user_id`
- Links to the Users table.
- Contains transaction date, product and amount.

### 3. Experiment Table
- Stores customer experiment results.
- **Primary Key (PK):** `user_id`
- **Foreign Key (FK):** `user_id`
- Links to the Users table.
- Contains experiment group and conversion result.

## How to Run
1. Open `pesapap_analysis.ipynb` in Google Colab.
2. Run the notebook cells from top to bottom.
3. Generate the sample data and create the database.
4. Run the SQL queries and review the results.
5. Read the final report in `reports/growth_memo.md`.

## Headline Recommendation
PesaPap should encourage more customers to make transactions, focus on popular products and improve the channels that bring in active customers.
