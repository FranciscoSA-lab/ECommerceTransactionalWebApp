# E-Commerce Transactional Web Application

## Assignment 1 — Database Design & SQL Server Implementation
This repository contains the Conceptual, Logical, and Physical database design for an E-Commerce Transactional Web Application built on Microsoft SQL Server.

## Database Setup (Run in Exact Order)
Open Microsoft SQL Server Management Studio (SSMS) and execute the scripts inside `database/` in this order:
1. `database/create_database.sql` — Creates `ECommerceDB`
2. `database/create_tables.sql` — Creates all 10 tables with auto-generated `BIGINT IDENTITY(1,1)` keys, constraints, and indexes
3. `database/create_triggers.sql` — Creates the multi-row `trg_Products_UpdateStockStatus` trigger (`Quantity = 0` -> `OUT_OF_STOCK`)
4. `database/insert_sample_data.sql` — Loads sample roles, users (placeholder BCrypt hashes), vendors, customers, products, and an order

## Security Note
No database credentials, connection strings, or plain-text passwords are stored in this repository.