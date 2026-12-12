-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
SET PAGESIZE 100
SET LINESIZE 200

-- Business question: which lots lead daily revenue? Use the result to review capacity and rates.
SELECT revenue_day, lot_name, total_revenue,
       RANK() OVER (PARTITION BY revenue_day ORDER BY total_revenue DESC) AS lot_revenue_rank
FROM vw_daily_revenue
ORDER BY revenue_day DESC, lot_revenue_rank;

-- Business question: how did revenue change from the previous day at each lot?
WITH daily AS (
  SELECT TRUNC(pay.pay_date) AS revenue_day, ps.lot_id, SUM(pay.amount) AS revenue
  FROM payments pay
  JOIN parking_sessions ps ON ps.session_id = pay.session_id
  GROUP BY TRUNC(pay.pay_date), ps.lot_id
)
SELECT revenue_day, lot_id, revenue,
       LAG(revenue) OVER (PARTITION BY lot_id ORDER BY revenue_day) AS previous_day_revenue,
       revenue - LAG(revenue) OVER (PARTITION BY lot_id ORDER BY revenue_day) AS change_from_previous_day
FROM daily
ORDER BY lot_id, revenue_day;

-- Business question: what is the cumulative revenue by lot over time?
WITH daily AS (
  SELECT TRUNC(pay.pay_date) AS revenue_day, ps.lot_id, SUM(pay.amount) AS revenue
  FROM payments pay
  JOIN parking_sessions ps ON ps.session_id = pay.session_id
  GROUP BY TRUNC(pay.pay_date), ps.lot_id
)
SELECT revenue_day, lot_id, revenue,
       SUM(revenue) OVER (
         PARTITION BY lot_id ORDER BY revenue_day
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_revenue
FROM daily
ORDER BY lot_id, revenue_day;

-- Business question: which entry hours are busiest? Use the ranking to plan staffing.
SELECT lot_id, entry_hour, session_count,
       DENSE_RANK() OVER (PARTITION BY lot_id ORDER BY session_count DESC) AS busy_hour_rank
FROM (
  SELECT lot_id, EXTRACT(HOUR FROM entry_time) AS entry_hour, COUNT(*) AS session_count
  FROM parking_sessions
  GROUP BY lot_id, EXTRACT(HOUR FROM entry_time)
)
ORDER BY lot_id, busy_hour_rank, entry_hour;

