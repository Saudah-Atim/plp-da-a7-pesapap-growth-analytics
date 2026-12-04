
 --VALIDATION: Check table sizes, duplicate IDs, missing values and unmatched user IDs.
SELECT
    (SELECT COUNT(*) FROM users) AS total_users,
    (SELECT COUNT(*) FROM transactions) AS total_transactions,
    (SELECT COUNT(*) FROM experiment) AS total_experiment_records,
    (SELECT COUNT(*) - COUNT(DISTINCT user_id) FROM users) AS duplicate_user_ids,
    (SELECT COUNT(*) - COUNT(DISTINCT txn_id) FROM transactions) AS duplicate_transaction_ids,
    (SELECT COUNT(*) FROM transactions t
     LEFT JOIN users u ON t.user_id = u.user_id
     WHERE u.user_id IS NULL) AS transactions_without_users,
    (SELECT COUNT(*) FROM experiment e
     LEFT JOIN users u ON e.user_id = u.user_id
     WHERE u.user_id IS NULL) AS experiment_users_without_users;

--a) Which counties have the most registered users?
SELECT
    county,
    COUNT(*) AS registered_users
FROM users
GROUP BY county
ORDER BY registered_users DESC;

 --b) Which acquisition channels bring in the most registered users?
SELECT
    acquisition_channel,
    COUNT(*) AS registered_users
FROM users
GROUP BY acquisition_channel
ORDER BY registered_users DESC;

 --c) Which products have the most transactions and generate the most money?
SELECT
    product,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_value_kes,
    ROUND(AVG(amount), 2) AS average_value_kes
FROM transactions
GROUP BY product
ORDER BY total_value_kes DESC;

--d) How many transactions and how much money does PesaPap make each month?
SELECT
    strftime('%Y-%m', txn_date) AS month,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_value_kes
FROM transactions
GROUP BY month
ORDER BY month;

--e) Which counties generate the highest transaction value?
SELECT
    u.county,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS total_value_kes
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY total_value_kes DESC;

--f) How many registered users have actually made a transaction?
SELECT
    (SELECT COUNT(*) FROM users) AS registered_users,
    COUNT(DISTINCT user_id) AS transacting_users,
    ROUND(
        100.0 * COUNT(DISTINCT user_id) /
        (SELECT COUNT(*) FROM users), 2
    ) AS transacting_user_percentage
FROM transactions;

 --g) Is monthly transaction value increasing or decreasing?
WITH RECURSIVE months(month) AS (
    SELECT MIN(strftime('%Y-%m', txn_date))
    FROM transactions

    UNION ALL

    SELECT strftime('%Y-%m', date(month || '-01', '+1 month'))
    FROM months
    WHERE month < (SELECT MAX(strftime('%Y-%m', txn_date)) FROM transactions)
),
monthly_values AS (
    SELECT
        months.month,
        COALESCE(SUM(transactions.amount), 0) AS monthly_value
    FROM months
    LEFT JOIN transactions
        ON strftime('%Y-%m', transactions.txn_date) = months.month
    GROUP BY months.month
),
compared AS (
    SELECT
        month,
        monthly_value,
        LAG(monthly_value) OVER (ORDER BY month) AS previous_month_value
    FROM monthly_values
)
SELECT
    month,
    ROUND(monthly_value, 2) AS monthly_value_kes,
    ROUND(previous_month_value, 2) AS previous_month_value_kes,
    CASE
        WHEN previous_month_value IS NULL THEN 'No previous month'
        WHEN monthly_value > previous_month_value THEN 'Growth'
        WHEN monthly_value < previous_month_value THEN 'Decline'
        ELSE 'No change'
    END AS movement
FROM compared
ORDER BY month;

 --h) Which acquisition channels are gaining or losing users each month?
WITH RECURSIVE months(month) AS (
    SELECT MIN(strftime('%Y-%m', signup_date))
    FROM users

    UNION ALL

    SELECT strftime('%Y-%m', date(month || '-01', '+1 month'))
    FROM months
    WHERE month < (SELECT MAX(strftime('%Y-%m', signup_date)) FROM users)
),
channels AS (
    SELECT DISTINCT acquisition_channel
    FROM users
),
monthly_signups AS (
    SELECT
        months.month,
        channels.acquisition_channel,
        COUNT(users.user_id) AS signups
    FROM months
    CROSS JOIN channels
    LEFT JOIN users
        ON strftime('%Y-%m', users.signup_date) = months.month
        AND users.acquisition_channel = channels.acquisition_channel
    GROUP BY months.month, channels.acquisition_channel
),
compared AS (
    SELECT
        month,
        acquisition_channel,
        signups,
        LAG(signups) OVER (
            PARTITION BY acquisition_channel
            ORDER BY month
        ) AS previous_month_signups
    FROM monthly_signups
)
SELECT
    month,
    acquisition_channel,
    signups,
    previous_month_signups,
    CASE
        WHEN previous_month_signups IS NULL THEN 'No previous month'
        WHEN signups > previous_month_signups THEN 'Growth'
        WHEN signups < previous_month_signups THEN 'Decline'
        ELSE 'No change'
    END AS movement
FROM compared
ORDER BY acquisition_channel, month;
