-- Coffee Shop Database: queries.sql (D4)
-- Run after schema.sql and data.sql:  mysql coffee < queries.sql
-- Bracketed numbers are the D1 requirements each query answers.

-- =====================================================================
-- Q1 [R22, R15]  JOIN of 3+ tables
-- Task: every order line with customer, cashier, product, and line total.
-- =====================================================================
SELECT o.Order_Number, o.Date_Ordered,
       CONCAT(c.First_Name, ' ', c.Last_Name) AS customer,
       CONCAT(e.First_Name, ' ', e.Last_Name) AS cashier,
       p.Name AS product, oi.Quantity,
       oi.Quantity * p.Price AS line_total
FROM Orders o
JOIN Customer   c  ON c.Customer_ID = o.Customer_ID
JOIN Employee   e  ON e.Employee_ID = o.Employee_ID
JOIN OrderItems oi ON oi.Order_Number = o.Order_Number
JOIN Products   p  ON p.Product_ID = oi.Product_ID
ORDER BY o.Order_Number, p.Name;

-- =====================================================================
-- Q2 [R3, R7, R19]  JOIN of 3+ tables (self-join + multivalued table)
-- Task: each employee with manager name and number of phone numbers on file.
-- =====================================================================
SELECT e.Employee_ID,
       CONCAT(e.First_Name, ' ', e.Last_Name) AS employee,
       CONCAT(m.First_Name, ' ', m.Last_Name) AS manager,
       COUNT(ph.Phone_Number) AS phones_on_file
FROM Employee e
LEFT JOIN Employee m        ON m.Employee_ID = e.Manager_ID
LEFT JOIN Phone_Numbers ph  ON ph.Employee_ID = e.Employee_ID
GROUP BY e.Employee_ID, e.First_Name, e.Last_Name, m.First_Name, m.Last_Name
ORDER BY e.Employee_ID;

-- =====================================================================
-- Q3 [R15]  GROUP BY + HAVING
-- Task: customers with 2 or more orders, with their total items bought.
-- =====================================================================
SELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS customer,
       COUNT(DISTINCT o.Order_Number) AS orders_placed,
       SUM(oi.Quantity) AS items_bought
FROM Customer c
JOIN Orders o       ON o.Customer_ID = c.Customer_ID
JOIN OrderItems oi  ON oi.Order_Number = o.Order_Number
GROUP BY c.Customer_ID, c.First_Name, c.Last_Name
HAVING COUNT(DISTINCT o.Order_Number) >= 2
ORDER BY orders_placed DESC, items_bought DESC;

-- =====================================================================
-- Q4 [R17, R5]  GROUP BY + HAVING
-- Task: products that sold 4 or more units, with revenue.
-- =====================================================================
SELECT p.Product_ID, p.Name, SUM(oi.Quantity) AS units_sold,
       SUM(oi.Quantity * p.Price) AS revenue
FROM Products p
JOIN OrderItems oi ON oi.Product_ID = p.Product_ID
GROUP BY p.Product_ID, p.Name
HAVING SUM(oi.Quantity) >= 4
ORDER BY revenue DESC;

-- =====================================================================
-- Q5 [R1, R10]  SUBQUERY
-- Task: customers whose rewards balance is above the average balance.
-- =====================================================================
SELECT Customer_ID, First_Name, Last_Name, Rewards
FROM Customer
WHERE Rewards > (SELECT AVG(Rewards) FROM Customer)
ORDER BY Rewards DESC;

-- =====================================================================
-- Q6 [R4, R5]  CTE
-- Task: customers who spent more than the average customer.
-- =====================================================================
WITH spend AS (
    SELECT o.Customer_ID, SUM(oi.Quantity * p.Price) AS total_spent
    FROM Orders o
    JOIN OrderItems oi ON oi.Order_Number = o.Order_Number
    JOIN Products p    ON p.Product_ID = oi.Product_ID
    GROUP BY o.Customer_ID
)
SELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS customer,
       s.total_spent
FROM spend s
JOIN Customer c ON c.Customer_ID = s.Customer_ID
WHERE s.total_spent > (SELECT AVG(total_spent) FROM spend)
ORDER BY s.total_spent DESC;

-- =====================================================================
-- Q7 [R11]  WINDOW FUNCTION with PARTITION BY (ROW_NUMBER)
-- Task: the two most recent orders handled by each employee.
-- =====================================================================
WITH r AS (
    SELECT Employee_ID, Order_Number, Date_Ordered,
           ROW_NUMBER() OVER (PARTITION BY Employee_ID
                              ORDER BY Date_Ordered DESC, Order_Number DESC) AS rn
    FROM Orders
)
SELECT * FROM r WHERE rn <= 2 ORDER BY Employee_ID, rn;

-- =====================================================================
-- Q8 [R19, R25]  WINDOW FUNCTION with PARTITION BY (RANK)
-- Task: rank employees by hourly wage within each manager's team.
-- =====================================================================
SELECT Manager_ID, Employee_ID,
       CONCAT(First_Name, ' ', Last_Name) AS employee, Hourly_Wage,
       RANK() OVER (PARTITION BY Manager_ID ORDER BY Hourly_Wage DESC) AS wage_rank
FROM Employee
WHERE Manager_ID IS NOT NULL
ORDER BY Manager_ID, wage_rank;

-- =====================================================================
-- Q9 [R2, R12]  OUTER JOIN keeping unmatched rows
-- Task: products that have never been ordered (and their stock).
-- =====================================================================
SELECT p.Product_ID, p.Name, p.Inventory
FROM Products p
LEFT JOIN OrderItems oi ON oi.Product_ID = p.Product_ID
WHERE oi.Order_Number IS NULL;

-- =====================================================================
-- Q10 [R16, R19]  DELETE through a foreign key (show what ON DELETE did)
-- Task: remove employee 101 (top manager); direct reports must keep their
--       rows with Manager_ID = NULL (ON DELETE SET NULL) and the phone rows
--       must disappear (ON DELETE CASCADE). Rolled back so data is kept.
-- =====================================================================
START TRANSACTION;
SELECT 'before' AS step, COUNT(*) AS reports_of_101
  FROM Employee WHERE Manager_ID = 101;
SELECT 'before' AS step, COUNT(*) AS phones_of_101
  FROM Phone_Numbers WHERE Employee_ID = 101;
DELETE FROM Employee WHERE Employee_ID = 101;
SELECT 'after' AS step, COUNT(*) AS employees_now_without_manager
  FROM Employee WHERE Manager_ID IS NULL;
SELECT 'after' AS step, COUNT(*) AS phones_of_101
  FROM Phone_Numbers WHERE Employee_ID = 101;
ROLLBACK;

-- =====================================================================
-- Q11 [R4, R24]  CREATE VIEW, then a later query that reads it
-- Task: order totals as a view; then daily revenue from the view.
-- =====================================================================
CREATE OR REPLACE VIEW Order_Totals AS
SELECT o.Order_Number, o.Customer_ID, o.Employee_ID, o.Payment, o.Date_Ordered,
       SUM(oi.Quantity)            AS items,
       SUM(oi.Quantity * p.Price)  AS order_total
FROM Orders o
JOIN OrderItems oi ON oi.Order_Number = o.Order_Number
JOIN Products p    ON p.Product_ID = oi.Product_ID
GROUP BY o.Order_Number, o.Customer_ID, o.Employee_ID, o.Payment, o.Date_Ordered;

SELECT Date_Ordered, COUNT(*) AS orders, SUM(order_total) AS daily_revenue
FROM Order_Totals
GROUP BY Date_Ordered
ORDER BY Date_Ordered;

-- =====================================================================
-- Q12 [R4, R5, R12]  TRANSACTION (START TRANSACTION ... COMMIT)
-- Task: reassign order 1001 to employee 103 and credit customer 1 with 5
--       reward points atomically: both updates succeed or neither does.
-- =====================================================================
START TRANSACTION;
UPDATE Orders   SET Employee_ID = 103 WHERE Order_Number = 1001;
UPDATE Customer SET Rewards = Rewards + 5 WHERE Customer_ID = 1;
COMMIT;
SELECT o.Order_Number, o.Employee_ID, c.Customer_ID, c.Rewards
FROM Orders o JOIN Customer c ON c.Customer_ID = o.Customer_ID
WHERE o.Order_Number = 1001;

-- =====================================================================
-- Q12b [R4, R5, R12]  TRANSACTION rolled back
-- Task: place an order (order, line, stock decrease); ROLLBACK undoes all
--       three so the demo data stays unchanged.
-- =====================================================================
START TRANSACTION;
INSERT INTO Orders (Order_Number, Customer_ID, Employee_ID, Payment, Date_Ordered)
VALUES (1034, 4, 102, 'Card', CURDATE());
INSERT INTO OrderItems (Order_Number, Product_ID, Quantity) VALUES (1034, 1, 2);
UPDATE Products SET Inventory = Inventory - 2 WHERE Product_ID = 1;
SELECT Product_ID, Name, Inventory FROM Products WHERE Product_ID = 1;
ROLLBACK;

-- =====================================================================
-- Q13 [R18, R21]  OUTER JOIN + aggregate (extra)
-- Task: average stars and review count per customer; the LEFT JOIN would
--       keep customers with no reviews (every customer has one in this data).
-- =====================================================================
SELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS customer,
       ROUND(AVG(r.Stars), 2) AS avg_stars,
       COUNT(r.Review_ID) AS reviews_written
FROM Customer c
LEFT JOIN Review r ON r.Customer_ID = c.Customer_ID
GROUP BY c.Customer_ID, c.First_Name, c.Last_Name
ORDER BY avg_stars DESC;

-- =====================================================================
-- Q14 [R21]  Customers who left 4-5 star reviews (SUBQUERY)
-- =====================================================================
SELECT Customer_ID, First_Name, Last_Name
FROM Customer
WHERE Customer_ID IN (SELECT Customer_ID FROM Review WHERE Stars BETWEEN 4 AND 5)
ORDER BY Last_Name;

-- =====================================================================
-- Q15 [R24]  How many orders were there in November?
-- =====================================================================
SELECT COUNT(*) AS november_orders
FROM Orders
WHERE Date_Ordered >= '2026-11-01' AND Date_Ordered < '2026-12-01';

-- =====================================================================
-- Q16 [R25]  Employees who make more than $50 an hour
-- =====================================================================
SELECT First_Name, Last_Name, Hourly_Wage
FROM Employee
WHERE Hourly_Wage > 50;
