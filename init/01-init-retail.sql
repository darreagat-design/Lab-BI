\set ON_ERROR_STOP on

SELECT 'CREATE DATABASE metabaseappdb'
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_database
    WHERE datname = 'metabaseappdb'
)\gexec

SELECT 'CREATE DATABASE retail_bi'
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_database
    WHERE datname = 'retail_bi'
)\gexec

\connect retail_bi

CREATE SCHEMA IF NOT EXISTS retail;

DROP VIEW IF EXISTS retail.v_sales_clean;
DROP TABLE IF EXISTS retail.online_retail;
DROP TABLE IF EXISTS retail.online_retail_raw;
DROP TABLE IF EXISTS retail.online_retail_lines;

CREATE TABLE retail.online_retail_lines (
    line text
);

COPY retail.online_retail_lines (line)
FROM '/data/online-retail.csv'
WITH (
    FORMAT text,
    ENCODING 'UTF8'
);

CREATE TABLE retail.online_retail_raw (
    invoice_no   text,
    stock_code   text,
    description  text,
    quantity     text,
    invoice_date text,
    unit_price   text,
    customer_id  text,
    country      text
);

INSERT INTO retail.online_retail_raw (
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country
)
WITH src AS (
    SELECT trim(trailing E'\r' FROM line) AS line
    FROM retail.online_retail_lines
)
SELECT
    split_part(line, ';', 1) AS invoice_no,
    split_part(line, ';', 2) AS stock_code,
    split_part(line, ';', 3) AS description,
    split_part(line, ';', 4) AS quantity,
    split_part(line, ';', 5) AS invoice_date,
    split_part(line, ';', 6) AS unit_price,
    split_part(line, ';', 7) AS customer_id,
    split_part(line, ';', 8) AS country
FROM src
WHERE line <> 'InvoiceNo;StockCode;Description;Quantity;InvoiceDate;UnitPrice;CustomerID;Country';

CREATE TABLE retail.online_retail AS
SELECT
    trim(invoice_no) AS invoice_no,
    trim(stock_code) AS stock_code,
    NULLIF(trim(description), '') AS description,
    CASE
        WHEN trim(quantity) ~ '^-?[0-9]+$' THEN trim(quantity)::integer
        ELSE NULL
    END AS quantity,
    CASE
        WHEN trim(invoice_date) ~ '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4} [0-9]{1,2}:[0-9]{2}$'
            THEN to_timestamp(trim(invoice_date), 'DD/MM/YYYY HH24:MI')
        ELSE NULL
    END AS invoice_date,
    CASE
        WHEN trim(unit_price) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN trim(unit_price)::numeric(12,2)
        ELSE NULL
    END AS unit_price,
    CASE
        WHEN trim(customer_id) ~ '^[0-9]+$' THEN trim(customer_id)::bigint
        ELSE NULL
    END AS customer_id,
    trim(country) AS country,
    CASE
        WHEN upper(left(trim(invoice_no), 1)) = 'C' THEN true
        ELSE false
    END AS is_cancellation,
    CASE
        WHEN trim(quantity) ~ '^-?[0-9]+$'
         AND trim(unit_price) ~ '^-?[0-9]+(\.[0-9]+)?$'
            THEN trim(quantity)::numeric * trim(unit_price)::numeric(12,2)
        ELSE NULL
    END AS line_total
FROM retail.online_retail_raw;

CREATE INDEX idx_online_retail_invoice_date
    ON retail.online_retail (invoice_date);

CREATE INDEX idx_online_retail_country
    ON retail.online_retail (country);

CREATE INDEX idx_online_retail_stock_code
    ON retail.online_retail (stock_code);

CREATE INDEX idx_online_retail_customer_id
    ON retail.online_retail (customer_id);

CREATE VIEW retail.v_sales_clean AS
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country,
    line_total
FROM retail.online_retail
WHERE is_cancellation = false
  AND quantity > 0
  AND unit_price >= 0
  AND invoice_date IS NOT NULL;
