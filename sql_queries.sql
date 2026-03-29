-- ============================================================
-- FOOD ORDERING BEHAVIOR ANALYSIS — SQL QUERIES
-- Dataset: 50,000 orders | 6 Cities | 19 Variables
-- Tools: PostgreSQL / MySQL
-- ============================================================

-- TABLE SCHEMA REFERENCE
-- orders (
--   order_id, user_id, age, city, order_time, day_type,
--   cuisine, meal_type, restaurant_type, order_value,
--   discount_applied, delivery_fee, time_taken_to_order,
--   rating_given, is_repeat_order, mood, hunger_level,
--   company, rainy_weather
-- )

-- ============================================================
-- QUERY 1: Customer Retention Rate by Age Group
-- Finding: Age 36-45 has highest repeat rate (50.8%)
-- ============================================================

SELECT
  CASE
    WHEN age BETWEEN 18 AND 25 THEN '18-25'
    WHEN age BETWEEN 26 AND 35 THEN '26-35'
    ELSE '36-45'
  END AS age_group,
  COUNT(*) AS total_orders,
  SUM(CASE WHEN is_repeat_order = 'Yes' THEN 1 ELSE 0 END) AS repeat_orders,
  ROUND(AVG(CASE WHEN is_repeat_order = 'Yes'
    THEN 1.0 ELSE 0 END) * 100, 1) AS repeat_rate_pct
FROM orders
GROUP BY age_group
ORDER BY repeat_rate_pct DESC;

-- ============================================================
-- QUERY 2: City-Cuisine Revenue Ranking (Window Function)
-- Finding: Pune & Mumbai lead in average order value
-- ============================================================

SELECT
  city,
  cuisine,
  COUNT(*) AS total_orders,
  ROUND(AVG(order_value), 0) AS avg_order_val,
  ROUND(SUM(order_value), 0) AS total_revenue,
  RANK() OVER (
    PARTITION BY city
    ORDER BY AVG(order_value) DESC
  ) AS revenue_rank
FROM orders
GROUP BY city, cuisine
ORDER BY city, revenue_rank;

-- ============================================================
-- QUERY 3: High-Value Order Segmentation (>₹800)
-- Finding: 10,895 orders (21.8%) exceed ₹800 in value
-- ============================================================

SELECT
  restaurant_type,
  mood,
  hunger_level,
  COUNT(*) AS high_val_orders,
  ROUND(AVG(order_value), 0) AS avg_value,
  ROUND(COUNT(*) * 100.0 /
    SUM(COUNT(*)) OVER (), 1) AS pct_of_total
FROM orders
WHERE order_value > 800
GROUP BY restaurant_type, mood, hunger_level
ORDER BY high_val_orders DESC
LIMIT 10;

-- ============================================================
-- QUERY 4: Discount Impact on Ratings & Repeat Orders
-- Finding: Discounts marginally improve ratings (3.00 vs 2.99)
-- ============================================================

SELECT
  discount_applied,
  COUNT(*) AS total_orders,
  ROUND(AVG(rating_given), 3) AS avg_rating,
  ROUND(AVG(order_value), 1) AS avg_order_val,
  ROUND(AVG(CASE WHEN is_repeat_order = 'Yes'
    THEN 1.0 ELSE 0 END) * 100, 1) AS repeat_rate_pct,
  ROUND(STDDEV(rating_given), 3) AS rating_stddev
FROM orders
GROUP BY discount_applied;

-- ============================================================
-- QUERY 5: Mood-Based Ordering Behavior
-- Finding: Happy customers show highest repeat rate (50.5%)
-- ============================================================

SELECT
  mood,
  COUNT(*) AS total_orders,
  ROUND(AVG(order_value), 1) AS avg_order_value,
  ROUND(AVG(CASE WHEN is_repeat_order = 'Yes'
    THEN 1.0 ELSE 0 END) * 100, 1) AS repeat_rate_pct,
  ROUND(AVG(rating_given), 2) AS avg_rating
FROM orders
GROUP BY mood
ORDER BY repeat_rate_pct DESC;

-- ============================================================
-- QUERY 6: Cuisine Preference by Meal Time
-- Finding: Fast Food for Breakfast, Chinese for Dinner
-- ============================================================

SELECT
  meal_type,
  cuisine,
  COUNT(*) AS order_count,
  ROUND(AVG(order_value), 0) AS avg_value,
  RANK() OVER (
    PARTITION BY meal_type
    ORDER BY COUNT(*) DESC
  ) AS popularity_rank
FROM orders
GROUP BY meal_type, cuisine
ORDER BY meal_type, popularity_rank;

-- ============================================================
-- QUERY 7: Peak Order Time Analysis
-- Finding: Evening leads with 12,550 orders
-- ============================================================

SELECT
  order_time,
  day_type,
  COUNT(*) AS total_orders,
  ROUND(AVG(order_value), 1) AS avg_order_val,
  ROUND(AVG(rating_given), 2) AS avg_rating,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders
FROM orders
GROUP BY order_time, day_type
ORDER BY total_orders DESC;

-- ============================================================
-- QUERY 8: Full KPI Summary Dashboard
-- ============================================================

SELECT
  COUNT(*)                                                          AS total_orders,
  COUNT(DISTINCT user_id)                                          AS unique_users,
  ROUND(AVG(order_value), 2)                                       AS avg_order_value,
  ROUND(AVG(CASE WHEN is_repeat_order = 'Yes'
    THEN 1.0 ELSE 0 END) * 100, 1)                                AS overall_repeat_rate_pct,
  SUM(CASE WHEN order_value > 800 THEN 1 ELSE 0 END)              AS high_value_orders,
  ROUND(SUM(CASE WHEN order_value > 800 THEN 1 ELSE 0 END)
    * 100.0 / COUNT(*), 1)                                         AS high_value_pct,
  ROUND(AVG(rating_given), 2)                                      AS avg_rating,
  ROUND(AVG(delivery_fee), 1)                                      AS avg_delivery_fee,
  ROUND(AVG(time_taken_to_order), 1)                               AS avg_order_time_min
FROM orders;
