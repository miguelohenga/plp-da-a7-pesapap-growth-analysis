-- VALIDATION QUERY: Check for transactions without a valid user (Data Quality)
-- Business Question: Are there any orphaned transactions (transactions with a user_id that doesn't exist in the users table)?
SELECT COUNT(*) AS orphaned_transactions
FROM transactions t
LEFT JOIN users u ON t.user_id = u.user_id
WHERE u.user_id IS NULL;

-- QUESTION A: What is the total number of users and total transaction volume?
SELECT 
    (SELECT COUNT(*) FROM users) AS total_users,
    (SELECT COUNT(*) FROM transactions) AS total_transactions;

-- QUESTION B: What is the Monthly Active User (MAU) trend?
SELECT 
    strftime('%Y-%m', txn_date) AS month,
    COUNT(DISTINCT user_id) AS active_users
FROM transactions
GROUP BY month
ORDER BY month;

-- QUESTION C: Which product generates the highest total revenue?
SELECT 
    product,
    SUM(amount) AS total_revenue
FROM transactions
GROUP BY product
ORDER BY total_revenue DESC;

-- QUESTION D: What is the average transaction value per user?
SELECT 
    ROUND(AVG(user_total), 2) AS avg_transaction_value_per_user
FROM (
    SELECT user_id, SUM(amount) AS user_total
    FROM transactions
    GROUP BY user_id
);

-- QUESTION E: Which acquisition channel brings in the most revenue?
SELECT 
    u.acquisition_channel,
    SUM(t.amount) AS total_revenue
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY total_revenue DESC;

-- QUESTION F: Rank counties by average user spend.
SELECT 
    u.county,
    ROUND(AVG(user_spend), 2) AS avg_spend
FROM users u
JOIN (
    SELECT user_id, SUM(amount) AS user_spend 
    FROM transactions 
    GROUP BY user_id
) t ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY avg_spend DESC;

-- QUESTION G: (USES CTE AND LAG) Calculate the month-over-month growth rate in transaction volume.
WITH MonthlyVolume AS (
    SELECT 
        strftime('%Y-%m', txn_date) AS month,
        COUNT(*) AS txn_count
    FROM transactions
    GROUP BY month
)
SELECT 
    month,
    txn_count,
    LAG(txn_count) OVER (ORDER BY month) AS previous_month_count,
    ROUND(((txn_count - LAG(txn_count) OVER (ORDER BY month)) * 100.0) / LAG(txn_count) OVER (ORDER BY month), 2) AS mom_growth_percentage
FROM MonthlyVolume;

-- QUESTION H: (USES CTE AND CASE WHEN) Segment users into High, Medium, and Low spenders based on total transaction amount.
WITH UserSpend AS (
    SELECT 
        user_id, 
        SUM(amount) AS total_spend
    FROM transactions
    GROUP BY user_id
)
SELECT 
    CASE 
        WHEN total_spend >= 5000 THEN 'High Spender'
        WHEN total_spend >= 2000 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS spender_segment,
    COUNT(user_id) AS number_of_users
FROM UserSpend
GROUP BY spender_segment
ORDER BY number_of_users DESC;
