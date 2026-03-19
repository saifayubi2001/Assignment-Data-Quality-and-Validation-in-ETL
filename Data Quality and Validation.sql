 create database validation;
 
 use validation;
 
 ## Question 1 : Define Data Quality in the context of ETL pipelines. Why is it more than just data cleaning?
 # Answer 1 : Definition: In ETL, data quality refers to the degree to which data is accurate, complete, reliable, and relevant for its intended business purpose. 
# Beyond Cleaning: It is more than just cleaning because it involves structural consistency, referential integrity, and adherence to complex business rules. While cleaning fixes "broken" data, data quality management ensures the data reflects the real-world business environment correctly.

## Question 2 : Explain why poor data quality leads to misleading dashboards and incorrect decisions.
# Answer 2: Impact on Dashboards: Visualizations rely on aggregated data; if the underlying data has duplicates or nulls, the totals (like "Total Sales") will be inflated or deflated. 
# Incorrect Decisions: Leaders might invest in the wrong products or regions based on flawed reports. For example, if "Txn Amount" is missing for high-value sales, a profitable city might look underperforming.

## Question 3 : What is duplicate data? Explain three causes in ETL pipelines.
# Answer 3: Duplicate Data: Data that repeats the same information across multiple records, often identified by a shared unique key or business key.
# Three Causes:
# System Integration: Merging data from two different sources that contain the same customer or transaction info. 
# Manual Entry Errors: Users hitting "submit" twice or entering the same record multiple times. 
# ETL Job Retries: If a pipeline fails midway and restarts without proper "cleanup" logic, it may reload the same data again.

## Question 4 : Differentiate between exact, partial, and fuzzy duplicates.
# Answer 4: Exact Duplicates: Every single column in the records is identical.
# Partial Duplicates: Only specific key fields are the same (e.g., same Customer_ID and Txn_Date), but other columns might differ. 
# Fuzzy Duplicates: Records that are almost identical but have minor variations, such as "Suresh lyer" vs "Suresh Iyer" (capitalization or spelling differences).

## Question 5 : Why should data validation be performed during transformation rather than after loading?
# Answer 5: Preventing Pollution: Validating during transformation (In-Flight) prevents "dirty" data from ever reaching the Production Data Warehouse. 
# Efficiency: It is easier and cheaper to fix or reject a record while it is in the pipeline than to try and delete/correct thousands of rows once they are already integrated into the final database.

## Question 6 : Explain how business rules help in validating data accuracy. Give an example.
# Answer 6: Business Rules: These are specific logic constraints defined by the organization to ensure data makes sense in a real-world context. 
# Example: A rule stating that Quantity cannot be "Null" or less than 1. Looking at the dataset, Txn_ID 205 violates this because the Quantity is "Null".

CREATE TABLE Sales_Transactions (
    Txn_ID INT PRIMARY KEY,
    Customer_ID VARCHAR(10),
    Customer_Name VARCHAR(50),
    Product_ID VARCHAR(10),
    Quantity INT,
    Txn_Amount DECIMAL(10, 2),
    Txn_Date DATE,
    City VARCHAR(50));

-- Inserting data from your assignment 
INSERT INTO Sales_Transactions (Txn_ID, Customer_ID, Customer_Name, Product_ID, Quantity, Txn_Amount, Txn_Date, City)
VALUES 
(201, 'C101', 'Rahul Mehta', 'P11', 2, 4000, '2025-12-01', 'Mumbai'),
(202, 'C102', 'Anjali Rao', 'P12', 1, 1500, '2025-12-01', 'Bengaluru'),
(203, 'C101', 'Rahul Mehta', 'P11', 2, 4000, '2025-12-01', 'Mumbai'),
(204, 'C103', 'Suresh lyer', 'P13', 3, 6000, '2025-12-02', 'Chennai'),
(205, 'C104', 'Neha Singh', 'P14', NULL, 2500, '2025-12-02', 'Delhi'),
(206, 'C105', 'N/A', 'P15', 1, NULL, '2025-12-03', 'Pune'),
(207, 'C106', 'Amit Verma', 'P16', 1, 1800, NULL, 'Pune'),
(208, 'C101', 'Rahul Mehta', 'P11', 2, 4000, '2025-12-01', 'Mumbai');

select * from Sales_Transactions;

## Question 7: Write an SQL query on Sales_Transactions to list all duplicate keys and their counts using the business key (Customer_ID + Product_ID + Txn_Date + Txn_Amount).

SELECT 
    Customer_ID, 
    Product_ID, 
    Txn_Date, 
    Txn_Amount, 
    COUNT(*) as Duplicate_Count
FROM Sales_Transactions
GROUP BY Customer_ID, Product_ID, Txn_Date, Txn_Amount
HAVING COUNT(*) > 1;




CREATE TABLE Customers_Master (
    CustomerID VARCHAR(10) PRIMARY KEY,
    CustomerName VARCHAR(50),
    City VARCHAR(50));

-- Inserting data from your assignment [cite: 21]
INSERT INTO Customers_Master (CustomerID, CustomerName, City)
VALUES 
('C101', 'Rahul Mehta', 'Mumbai'),
('C102', 'Anjali Rao', 'Bengaluru'),
('C103', 'Suresh lyer', 'Chennai'),
('C104', 'Neha Singh', 'Delhi');

select * from Customers_Master;

## Question 8 : Enforcing Referential Integrity
## Identify Sales_Transactions.Customer_ID values that violate referential integrity when joined with Customers_Master and write a query to detect such violations.

SELECT ST.Customer_ID
FROM Sales_Transactions ST
LEFT JOIN Customers_Master CM ON ST.Customer_ID = CM.CustomerID
WHERE CM.CustomerID IS NULL;