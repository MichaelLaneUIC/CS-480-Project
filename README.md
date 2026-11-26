# Coffee Shop Database (CS 480 term project)

Flask + PyMySQL front end over a MySQL 8 database. All SQL is parameterized; no ORM.

## Files
- `Schema.sql`, `Data.sql`: build the database
- `queries.sql`: the D4 queries (run after the two files above)
- `app.py`, `db.py`, `templates/`: front end
- `D4_queries.pdf`: D4 deliverable

## Install and run (from a clean checkout)
1. Requirements: MySQL 8 and Python 3.10+.
2. Create and load the database:
   ```
   mysql -u root -p -e "CREATE DATABASE coffee"
   mysql -u root -p coffee < Schema.sql
   mysql -u root -p coffee < Data.sql
   ```
3. Install Python packages:
   ```
   python -m venv venv
   source venv/bin/activate          # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```
4. Set the connection (defaults: localhost, root, empty password, database `coffee`):
   ```
   export DB_HOST=localhost DB_USER=root DB_PASSWORD=yourpassword DB_NAME=coffee
   ```
   Windows PowerShell: `$env:DB_PASSWORD="yourpassword"`
5. Start the app and open http://127.0.0.1:5000
   ```
   python app.py
   ```

## Features
1. List: `/products` (live rows from Products)
2. Search: `/customers` (parameterized LIKE on first/last name)
3. Report: `/report` (join + GROUP BY + RANK window function, from D4)
4. Insert form: `/review/new` (Review has an FK to Customer; DB errors are shown, not raised)

Things to try in the insert form: customer ID 999 (FK error), stars 7 (CHECK error), a duplicate review ID (PK error).

## Queries
```
mysql -u root -p coffee < queries.sql
```
Q10 and Q12b end in ROLLBACK; Q12 COMMITs (re-running it adds 5 more reward points to customer 1).
