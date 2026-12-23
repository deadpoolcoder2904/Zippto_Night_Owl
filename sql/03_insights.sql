-- Run after 01_clean.sql
-- weekly_experiment
WITH u AS (SELECT experiment_group, count(*) AS users FROM experiment GROUP BY 1),
n AS (SELECT date_diff('day', DATE '2026-09-28', ts_ist::DATE)//7+1 AS week, experiment_group, count(*) AS orders
      FROM f JOIN experiment USING(customer_id) WHERE since_launch AND daypart='night' GROUP BY 1,2)
SELECT week, experiment_group, round(orders*1.0/users,4) AS night_orders_per_user
FROM n JOIN u USING(experiment_group) ORDER BY 1,2;
-- weekly_orders
SELECT date_trunc('week', ts_ist)::DATE AS week_start, daypart, count(*) AS orders FROM f GROUP BY ALL ORDER BY ALL;
-- group_economics (before night store cost)
SELECT experiment_group, daypart, count(*) AS orders,
  round(avg(0.22*(gmv-discount)+delivery_fee-c.rider_cost_per_order-7),2) AS margin_per_order,
  round(sum(0.22*(gmv-discount)+delivery_fee-c.rider_cost_per_order-7)
        /any_value(u.users),2) AS margin_per_user
FROM f JOIN experiment e USING(customer_id) JOIN rider_cost c ON c.hour=f.hr
JOIN (SELECT experiment_group, count(*) users FROM experiment GROUP BY 1) u USING(experiment_group)
WHERE since_launch GROUP BY ALL ORDER BY ALL;
-- paid_delivery_scenario everyone behaves like the control group (estimate)
WITH k AS (SELECT (SELECT count(*) FROM experiment)*1.0/
   (SELECT count(*) FROM experiment WHERE experiment_group='control') AS scale),
x AS (SELECT city, count(*)*(SELECT scale FROM k) AS orders,
   sum(0.22*(gmv-discount)+delivery_fee-c.rider_cost_per_order-7)*(SELECT scale FROM k) AS margin
   FROM f JOIN experiment e USING(customer_id) JOIN rider_cost c ON c.hour=f.hr
   WHERE since_launch AND daypart='night' AND experiment_group='control' GROUP BY city)
SELECT city, round(orders/56/4,1) AS orders_per_store_night,
  round(2300/(margin/orders),1) AS breakeven_orders,
  round((margin-2300*4*56)/orders,2) AS margin_4_stores,
  round((margin-2300*2*56)/orders,2) AS margin_2_stores
FROM x ORDER BY city;
