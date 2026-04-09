# Retail BI Lab with PostgreSQL and Metabase

## Project Objective

This project is a simple academic Business Intelligence lab based on the Online Retail dataset. The objective is to load transactional data into PostgreSQL, clean it into a usable analytical structure, and visualize key sales indicators in Metabase.

The final result is a small BI environment that includes:

- PostgreSQL as the analytical database
- Metabase as the dashboard tool
- A cleaned sales view for reporting
- Documentation for queries, dashboard creation, and presentation

## Architecture Overview

The project uses a simple two-container architecture with Docker Compose:

- `postgres`: stores the raw dataset, cleaned table, and reporting view
- `metabase`: connects to PostgreSQL and provides dashboards

Data flow:

1. The CSV file is mounted into the PostgreSQL container.
2. The init SQL script creates databases and schema.
3. The script loads the CSV into a raw table.
4. A cleaned table is created from the raw data.
5. A clean view is exposed for dashboard creation in Metabase.

## Tech Stack

- Docker Compose
- PostgreSQL 16
- Metabase
- SQL
- Linux VPS

## Folder Structure

```text
Lab-BI/
├── compose.yml
├── .env
├── .gitignore
├── README.md
├── data/
│   └── online-retail.csv
├── docs/
│   ├── dashboard-guide.md
│   ├── deliverable-template.md
│   ├── queries.sql
│   └── video-script.md
└── init/
    └── 01-init-retail.sql
```

## How to Run the Project

From the project directory:

```bash
cd /srv/cursos/administracion_ti/Lab-BI
docker-compose down -v
docker-compose up -d
```

This starts PostgreSQL and Metabase. The PostgreSQL initialization script loads the dataset automatically when the volume is created from zero.

## How to Verify PostgreSQL Is Running

Check container status:

```bash
docker-compose ps
```

Check PostgreSQL logs:

```bash
docker logs -f labbi_postgres
```

A healthy result should show the database ready to accept connections.

## How to Verify Metabase Is Running

Check container status:

```bash
docker-compose ps
```

Check Metabase logs:

```bash
docker logs -f labbi_metabase
```

Open Metabase in the browser:

```text
http://YOUR_SERVER_IP:3000
```

## How to Connect Metabase to PostgreSQL

When Metabase opens for the first time:

1. Create the admin user.
2. Choose `PostgreSQL` as database type.
3. Use these connection values:

```text
Host: postgres
Port: 5432
Database name: retail_bi
Username: postgres
Password: value from .env
```

If you are connecting from outside Docker, for example from DataGrip, use:

```text
Host: YOUR_SERVER_IP
Port: 5432
Database name: retail_bi
Username: postgres
Password: value from .env
```

## Dataset Explanation

This project uses the Online Retail dataset, which contains transactional sales data. Important columns include:

- `InvoiceNo`
- `StockCode`
- `Description`
- `Quantity`
- `InvoiceDate`
- `UnitPrice`
- `CustomerID`
- `Country`

The dataset was first loaded into a raw table and then transformed into a cleaned analytical table and a reporting view.

## Database Objects Created

Schema:

- `retail`

Tables:

- `retail.online_retail_raw`
- `retail.online_retail`

Support table:

- `retail.online_retail_lines`

View:

- `retail.v_sales_clean`

## Dashboard Elements Built

The Metabase dashboard is designed to include at least:

- one global KPI for total revenue
- one time-series chart for monthly sales
- one chart by product
- one ranking table for countries or customers
- filters such as country and invoice date

Suggested business-friendly dashboard cards are documented in [dashboard-guide.md](/srv/cursos/administracion_ti/Lab-BI/docs/dashboard-guide.md).

## How to Validate Data from Terminal

Current database:

```bash
docker exec -it labbi_postgres psql -U postgres -d retail_bi -c "SELECT current_database();"
```

Tables in schema `retail`:

```bash
docker exec -it labbi_postgres psql -U postgres -d retail_bi -c "SELECT table_name FROM information_schema.tables WHERE table_schema = 'retail' ORDER BY table_name;"
```

Views in schema `retail`:

```bash
docker exec -it labbi_postgres psql -U postgres -d retail_bi -c "SELECT table_name FROM information_schema.views WHERE table_schema = 'retail' ORDER BY table_name;"
```

Row counts:

```bash
docker exec -it labbi_postgres psql -U postgres -d retail_bi -c "SELECT COUNT(*) AS raw_rows FROM retail.online_retail_raw;"
docker exec -it labbi_postgres psql -U postgres -d retail_bi -c "SELECT COUNT(*) AS clean_rows FROM retail.online_retail;"
docker exec -it labbi_postgres psql -U postgres -d retail_bi -c "SELECT COUNT(*) AS view_rows FROM retail.v_sales_clean;"
```

## Academic Notes

- This project is intentionally simple and focused on the core BI workflow.
- The goal is to demonstrate ETL-style loading, basic cleaning, and dashboard visualization.
- It is suitable for academic explanation in a short class presentation or video demo.
- The implementation prioritizes clarity and reproducibility over advanced production features.
