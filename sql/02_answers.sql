-- Q1
SELECT count(*) AS delivered_orders FROM orders_clean;
-- Q2
SELECT city, round(sum(gmv-refund),2) net_gmv FROM f WHERE since_launch GROUP BY 1 ORDER BY 2 DESC;
-- Q3
SELECT round(100.0*count(*) FILTER (daypart='night')/count(*),2) night_share_pct FROM f WHERE since_launch;
-- Q4
SELECT daypart, count(*) orders, round(avg(gmv),2) aov FROM f WHERE since_launch GROUP BY 1;
-- Q5
SELECT daypart, round(100*avg((delivered_minutes<=promised_minutes)::INT),2) on_time_pct FROM f WHERE since_launch GROUP BY 1;
-- Q6 (net revenue as defined in cost_sheet.json)
WITH store_cost AS (
  SELECT 2300.0 * (SELECT count(*) FROM stores WHERE night_enabled)
         * (date_diff('day', DATE '2026-09-28', (SELECT max(ts_ist)::DATE FROM f))+1) AS total),
x AS (
  SELECT daypart, count(*) n, sum(0.22*(gmv-discount)+delivery_fee) rev,
         sum(c.rider_cost_per_order+7) var_cost, sum(refund) refund
  FROM f JOIN rider_cost c ON c.hour=f.hr WHERE since_launch GROUP BY 1)
SELECT daypart,
  round((rev-var_cost-CASE WHEN daypart='night' THEN total ELSE 0 END)/n,2) cm_per_order,
  round((rev-var_cost-refund-CASE WHEN daypart='night' THEN total ELSE 0 END)/n,2) cm_if_refunds_deducted
FROM x, store_cost;
-- Q7
WITH nights AS (SELECT date_diff('day', DATE '2026-09-28', max(ts_ist)::DATE)+1 d FROM f),
sc AS (SELECT city, 2300.0*count(*)*(SELECT d FROM nights) cost FROM stores WHERE night_enabled GROUP BY 1),
x AS (SELECT city, count(*) n, sum(0.22*(gmv-discount)+delivery_fee-c.rider_cost_per_order-7) m
      FROM f JOIN rider_cost c ON c.hour=f.hr WHERE since_launch AND daypart='night' GROUP BY 1)
SELECT city, n night_orders, round((m-cost)/n,2) cm_per_night_order FROM x JOIN sc USING(city) ORDER BY 3;
-- Q8
WITH c AS (SELECT customer_id, count(*) n FROM f WHERE since_launch AND daypart='night' GROUP BY 1)
SELECT count(*) night_customers, round(100.0*count(*) FILTER (n>=2)/count(*),2) repeat_pct FROM c;
-- Q9
SELECT daypart, round(100*sum(refund)/sum(gmv),3) refund_rate_pct FROM f WHERE since_launch GROUP BY 1;
-- Q10
SELECT (SELECT count(*) FROM typed)-(SELECT count(*) FROM dedup) AS duplicates_removed;
-- Q11
SELECT count(*) AS utc_rows FROM raw WHERE created_at LIKE '%Z';
-- Q12
WITH n AS (SELECT customer_id, count(*) n FROM f WHERE since_launch AND daypart='night' GROUP BY 1),
g AS (SELECT experiment_group, sum(coalesce(n,0))*1.0/count(*) per_user, count(*) users, sum(coalesce(n,0)) night_orders
      FROM experiment e LEFT JOIN n USING(customer_id) GROUP BY 1)
SELECT *, round(100*(per_user/(SELECT per_user FROM g WHERE experiment_group='control')-1),2) lift_pct FROM g;
