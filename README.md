# Coffee Shop Database: D5 Front End (command-line menu)

A Python menu program that runs our D4 queries live against MySQL.
All SQL goes through PyMySQL with `%s` parameters (no ORM, no string-built SQL).

## Features

| # | Menu option | What it does |
|---|-------------|--------------|
| 1 | List page | All rows of `Products`, read live from MySQL |
| 2 | Filter list | Customers by first name, last name and/or email (`LIKE %s`) |
| 3 | Report | D4 **Q3 [R15]**: customers with 2+ orders (3-table JOIN + GROUP BY + HAVING) |
| 4 | Add to table | Inserts a row into `Orders` (FKs to `Customer` and `Employee`); prints the MySQL error on a violation |

## Requirements

- Python 3.9+
- MySQL 8

## 1. Load the database (from the repository root)

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS coffee_shop"
mysql -u root -p coffee_shop < schema.sql
mysql -u root -p coffee_shop < data.sql
```

## 2. Install

```bash
python3 -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

## 3. Run

```bash
python app.py -u root -d coffee_shop
```

You will be prompted for the MySQL password. Other options: `--host` (default localhost), `--port` (default 3306), `-p PASSWORD`.

## Demo script

1. Option **3**: the report.
2. Option **4**: order `1050`, customer `1`, employee `102`, `Card`, today's date. The program prints "Order 1050 was added." and shows it in the latest orders.
3. Option **4** again: order `1051`, customer `999`. The program prints
   `MySQL error 1452: Cannot add or update a child row: a foreign key constraint fails ...` and returns to the menu.
4. Option **4** with order `1050` again: `MySQL error 1062: Duplicate entry`.

Clean up afterwards: `DELETE FROM Orders WHERE Order_Number IN (1050, 1051);`
