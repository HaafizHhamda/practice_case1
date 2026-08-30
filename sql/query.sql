WITH set_order_date AS (
    SELECT DATE_TRUNC('day', MAX(order_date)) AS days_target_date
    FROM core.fact_purchases
), summary AS (
    SELECT
        ps.user_id,
        COUNT(DISTINCT ps.order_id) AS jumlah_order,
        SUM(ps.total_amount) AS total_belanja,
        DATE_TRUNC('day', MAX(ps.order_date)) AS terakhir_belanja,
        od.days_target_date
    FROM core.fact_purchases ps
    CROSS JOIN set_order_date od
    GROUP BY ps.user_id, od.days_target_date
)
SELECT
    du.user_id,
	age,
	gender,
	country,
	signup_date,
	income_level,
	preferred_category,
    Coalesce(s.jumlah_order,0) AS jumlah_order,
    Coalesce(s.total_belanja,0) AS total_belanja,
    (SELECT days_target_date FROM set_order_date) - s.terakhir_belanja AS recency,
    du.loyalty_tier
FROM core.dim_users du
LEFT JOIN summary s
    ON du.user_id = s.user_id