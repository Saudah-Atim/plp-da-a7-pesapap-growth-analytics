PesaPap Growth Analytics

Project Summary

This project looks at PesaPap customer registrations, transactions and customer activity. It uses data analysis and SQL to understand how the business is performing and find ways to improve growth.

Database Tables

1. Users Table

Stores customer information.

Primary Key (PK): user_id

Contains signup date, county and acquisition channel.

2. Transactions Table

Stores customer transaction details.

Primary Key (PK): txn_id

Foreign Key (FK): user_id links to the Users table.

Contains transaction date, product and amount.

3. Experiment Table

Stores the results of the customer experiment.

Primary Key (PK): user_id

Foreign Key (FK): user_id links to the Users table.

Contains experiment group and conversion result.

How to Run

Open pesapap_analysis.ipynb in Google Colab.

Run the notebook cells from top to bottom.

The notebook generates the data and creates the database.

Run the SQL queries and review the results.

Check the growth memo in the reports folder.

Headline Recommendation

PesaPap should encourage more customers to make transactions, focus on popular products and improve the channels that bring in active customers. The experiment results can also help the business make better decisions.
