-- ============================================================
--  FILE 7: SQL QUICK REFERENCE CHEATSHEET
--  (Run any block independently for quick practice)
-- ============================================================

/*
═══════════════════════════════════════════════════════════════
   SQL COMMAND CATEGORIES
═══════════════════════════════════════════════════════════════

  DDL - Data Definition Language
    CREATE  → Make new DB / Table
    ALTER   → Modify table structure
    DROP    → Delete table/DB permanently
    TRUNCATE→ Delete all rows (keep structure)
    RENAME  → Rename table

  DML - Data Manipulation Language
    INSERT  → Add rows
    UPDATE  → Modify rows
    DELETE  → Remove rows

  DQL - Data Query Language
    SELECT  → Read/retrieve data

  DCL - Data Control Language
    GRANT   → Give permission
    REVOKE  → Remove permission

  TCL - Transaction Control Language
    COMMIT  → Save changes permanently
    ROLLBACK→ Undo changes
    SAVEPOINT→ Set a checkpoint

═══════════════════════════════════════════════════════════════
   CLAUSES AND THEIR ORDER (Must follow this order!)
═══════════════════════════════════════════════════════════════

  SELECT   column1, column2          ← What to show
  FROM     table_name                ← Where to get data
  JOIN     other_table ON condition  ← Combine tables
  WHERE    condition                 ← Filter ROWS
  GROUP BY column                    ← Group rows
  HAVING   condition                 ← Filter GROUPS
  ORDER BY column ASC/DESC           ← Sort result
  LIMIT    n                         ← How many rows

═══════════════════════════════════════════════════════════════
   JOINS QUICK REFERENCE
═══════════════════════════════════════════════════════════════

  INNER JOIN  → Only matching rows in BOTH tables
  LEFT JOIN   → All rows from LEFT + match from right (NULL if no match)
  RIGHT JOIN  → All rows from RIGHT + match from left (NULL if no match)
  CROSS JOIN  → Every row × every row (Cartesian product)
  SELF JOIN   → Table joined with itself (uses alias)

  Full Outer Join in MySQL:
  SELECT * FROM A LEFT JOIN B ON A.id = B.id
  UNION
  SELECT * FROM A RIGHT JOIN B ON A.id = B.id;

═══════════════════════════════════════════════════════════════
   AGGREGATE FUNCTIONS
═══════════════════════════════════════════════════════════════

  COUNT(*)    → Total rows
  COUNT(col)  → Non-NULL values
  SUM(col)    → Total sum
  AVG(col)    → Average
  MIN(col)    → Smallest value
  MAX(col)    → Largest value

  Rule: If you SELECT non-aggregated columns with aggregate functions,
        you MUST use GROUP BY.

═══════════════════════════════════════════════════════════════
   WINDOW FUNCTIONS
═══════════════════════════════════════════════════════════════

  RANK()         → Rank with gaps (1,1,3)
  DENSE_RANK()   → Rank without gaps (1,1,2)
  ROW_NUMBER()   → Unique sequential number
  SUM() OVER()   → Running/partition total
  AVG() OVER()   → Partition average per row
  COUNT() OVER() → Partition count per row
  LAG(col, n)    → Value from n rows BEFORE
  LEAD(col, n)   → Value from n rows AFTER

  Syntax:
  function() OVER (PARTITION BY col ORDER BY col)

═══════════════════════════════════════════════════════════════
   STORED PROCEDURE SYNTAX
═══════════════════════════════════════════════════════════════

  DELIMITER //
  CREATE PROCEDURE name (IN param datatype)
  BEGIN
    SQL statements;
  END //
  DELIMITER ;

  CALL name(value);
  DROP PROCEDURE IF EXISTS name;

═══════════════════════════════════════════════════════════════
*/

-- ============================================================
--  PRACTICE BLOCK 1: All Clause Order
-- ============================================================
USE sales_management;

SELECT country,
       COUNT(*)      AS customer_count,
       AVG(creditLimit) AS avg_credit
FROM customers
WHERE creditLimit > 0
GROUP BY country
HAVING COUNT(*) >= 1
ORDER BY avg_credit DESC
LIMIT 5;


-- ============================================================
--  PRACTICE BLOCK 2: INNER JOIN Practice
-- ============================================================

SELECT o.orderNumber,
       c.customerName,
       o.orderDate,
       o.status
FROM orders o
INNER JOIN customers c ON o.customerNumber = c.customerNumber
ORDER BY o.orderDate DESC;


-- ============================================================
--  PRACTICE BLOCK 3: Aggregate with GROUP BY + HAVING
-- ============================================================

-- Find products that have been ordered more than 1 time:
SELECT productCode,
       COUNT(orderNumber)             AS times_ordered,
       SUM(quantityOrdered)           AS total_qty,
       SUM(quantityOrdered * priceEach) AS total_revenue
FROM orderdetails
GROUP BY productCode
HAVING COUNT(orderNumber) > 1
ORDER BY total_revenue DESC;


-- ============================================================
--  PRACTICE BLOCK 4: Subquery Practice
-- ============================================================

-- Find all products whose buy price is above the average buy price:
SELECT productCode, productName, buyPrice
FROM products
WHERE buyPrice > (SELECT AVG(buyPrice) FROM products)
ORDER BY buyPrice DESC;


-- ============================================================
--  PRACTICE BLOCK 5: Window Function Quick Test
-- ============================================================
USE university_db;

-- Show professor salary rank across ALL professors:
SELECT prof_name,
       salary,
       RANK()       OVER (ORDER BY salary DESC) AS overall_rank,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rank,
       LAG(salary)  OVER (ORDER BY salary DESC) AS prev_salary
FROM professors;


-- ============================================================
--  PRACTICE BLOCK 6: DML Practice
-- ============================================================
USE sales_management;

-- INSERT → Add a test payment
INSERT INTO payments (customerNumber, checkNumber, paymentDate, amount)
VALUES (103, 'TEST001', CURDATE(), 9999.99);

-- UPDATE → Modify the test payment
UPDATE payments
SET amount = 11111.11
WHERE checkNumber = 'TEST001';

-- SELECT → Check it
SELECT * FROM payments WHERE checkNumber = 'TEST001';

-- DELETE → Clean up
DELETE FROM payments WHERE checkNumber = 'TEST001';


-- ============================================================
--  PRACTICE BLOCK 7: Stored Procedure Mini Practice
-- ============================================================
USE university_db;

DELIMITER //
DROP PROCEDURE IF EXISTS ShowAllCourses //
CREATE PROCEDURE ShowAllCourses()
BEGIN
    SELECT c.course_name, c.credits, p.prof_name, d.dept_name
    FROM courses c
    JOIN professors  p ON c.prof_id = p.prof_id
    JOIN departments d ON c.dept_id = d.dept_id
    ORDER BY d.dept_name, c.course_name;
END //
DELIMITER ;

CALL ShowAllCourses();
