-- Run from the folder that holds the CSV files (DuckDB)
CREATE OR REPLACE TABLE raw AS SELECT * FROM read_csv('orders.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE typed AS
SELECT order_id, customer_id, store_id, rider_id,
  CASE lower(trim(city)) WHEN 'mumbai' THEN 'Mumbai' WHEN 'bombay' THEN 'Mumbai'
    WHEN 'bengaluru' THEN 'Bengaluru' WHEN 'bangalore' THEN 'Bengaluru' WHEN 'blr' THEN 'Bengaluru'
    WHEN 'gurugram' THEN 'Gurugram' WHEN 'gurgaon' THEN 'Gurugram'
    WHEN 'hyderabad' THEN 'Hyderabad' WHEN 'hyd' THEN 'Hyderabad' END AS city,
  CASE WHEN created_at LIKE '%Z'
       THEN strptime(created_at,'%Y-%m-%dT%H:%M:%SZ') + INTERVAL '330 minutes'
       ELSE strptime(created_at,'%Y-%m-%d %H:%M:%S') END AS ts_ist,
  status, CAST(gmv AS DOUBLE) gmv, CAST(discount AS DOUBLE) discount,
  CAST(delivery_fee AS DOUBLE) delivery_fee, promo_code,
  CAST(promised_minutes AS DOUBLE) promised_minutes, CAST(delivered_minutes AS DOUBLE) delivered_minutes,
  lower(is_test)='true' AS is_test
FROM raw;
CREATE OR REPLACE TABLE dedup AS
SELECT * FROM typed QUALIFY row_number() OVER (PARTITION BY order_id ORDER BY ts_ist)=1;
CREATE OR REPLACE VIEW orders_clean AS
SELECT *, hour(ts_ist) hr, CASE WHEN hour(ts_ist)<4 THEN 'night' ELSE 'day' END AS daypart,
  ts_ist >= TIMESTAMP '2026-09-28' AS since_launch
FROM dedup WHERE NOT is_test AND status='DELIVERED';
CREATE OR REPLACE VIEW refunds AS
SELECT regexp_replace(order_id,'-R$','') AS order_id, -sum(gmv) AS refund
FROM dedup WHERE status='REFUNDED' AND NOT is_test GROUP BY 1;
CREATE OR REPLACE VIEW f AS
SELECT o.*, coalesce(r.refund,0) refund FROM orders_clean o LEFT JOIN refunds r USING(order_id);
CREATE OR REPLACE TABLE stores AS SELECT * FROM read_csv('stores.csv', header=true);
CREATE OR REPLACE TABLE rider_cost AS SELECT * FROM read_csv('cost_rider_by_hour.csv', header=true);
CREATE OR REPLACE TABLE experiment AS SELECT * FROM read_csv('experiment_assignment.csv', header=true);
