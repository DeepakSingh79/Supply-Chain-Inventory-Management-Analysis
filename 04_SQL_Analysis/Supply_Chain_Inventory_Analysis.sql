-- ============================================
-- SUPPLY CHAIN & INVENTORY MANAGEMENT ANALYSIS
-- ============================================
-- ======================
-- 01. DATABASE SELECTION
-- ======================

-- 01.1 Select Database
USE supply_chain_inventory_analysis;


-- =================================
-- 01. OVERALL INVENTORY PERFORMANCE
-- =================================

-- 01.1 Overall Inventory Movement

SELECT
    COUNT(*) AS Total_Transactions,
    SUM(CASE WHEN Quantity > 0 THEN Quantity ELSE 0 END) AS Total_Inward_Quantity,
    SUM(CASE WHEN Quantity < 0 THEN ABS(Quantity) ELSE 0 END) AS Total_Outward_Quantity,
    SUM(Quantity) AS Net_Movement_Quantity,
    ROUND(SUM(Value), 2) AS Total_Movement_Value
FROM stock_movements;


-- =============================
-- 02. MONTHLY MOVEMENT ANALYSIS
-- =============================

-- 02.1 Monthly Stock Movement

SELECT
    YEAR(MovementDate) AS Movement_Year,
    MONTH(MovementDate) AS Movement_Month,
    DATE_FORMAT(MovementDate, '%Y-%m') AS Movement_Period,
    SUM(Quantity) AS Net_Movement_Quantity,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(Value), 2) AS Total_Movement_Value
FROM stock_movements
GROUP BY
    YEAR(MovementDate),
    MONTH(MovementDate),
    DATE_FORMAT(MovementDate, '%Y-%m')
ORDER BY
    Movement_Year,
    Movement_Month;


-- ==========================
-- 03. MOVEMENT TYPE ANALYSIS
-- ==========================

-- 03.1 Movement Type-wise Quantity & Value

SELECT
    MovementType,
    COUNT(*) AS Total_Transactions,
    SUM(Quantity) AS Net_Quantity,
    ROUND(SUM(Value), 2) AS Total_Value
FROM stock_movements
GROUP BY MovementType
ORDER BY Total_Transactions DESC;


-- =====================
-- 04. CATEGORY ANALYSIS
-- =====================

-- 04.1 Category-wise Stock Movement

SELECT
    i.Category,
    SUM(sm.Quantity) AS Net_Movement_Quantity,
    COUNT(sm.MovementKey) AS Total_Transactions,
    ROUND(SUM(sm.Value), 2) AS Total_Movement_Value
FROM stock_movements sm
JOIN dim_item i
    ON sm.ItemCode = i.ItemCode
GROUP BY i.Category
ORDER BY Net_Movement_Quantity DESC;


-- ======================
-- 05. ITEM-WISE ANALYSIS
-- ======================

-- 05.1 Top 10 Items by Net Quantity

SELECT
    i.ItemCode,
    i.ItemName,
    SUM(sm.Quantity) AS Net_Movement_Quantity
FROM stock_movements sm
JOIN dim_item i
    ON sm.ItemCode = i.ItemCode
GROUP BY
    i.ItemCode,
    i.ItemName
ORDER BY Net_Movement_Quantity DESC
LIMIT 10;


-- 05.2 Top 10 Items by Movement Value

SELECT
    i.ItemCode,
    i.ItemName,
    ROUND(SUM(sm.Value), 2) AS Total_Movement_Value
FROM stock_movements sm
JOIN dim_item i
    ON sm.ItemCode = i.ItemCode
GROUP BY
    i.ItemCode,
    i.ItemName
ORDER BY Total_Movement_Value DESC
LIMIT 10;


-- =====================
-- 06. LOCATION ANALYSIS
-- =====================

-- 06.1 Location-wise Stock Movement

SELECT
    l.LocationCode,
    l.LocationName,
    l.City,
    SUM(sm.Quantity) AS Net_Movement_Quantity,
    COUNT(sm.MovementKey) AS Total_Transactions,
    ROUND(SUM(sm.Value), 2) AS Total_Movement_Value
FROM stock_movements sm
JOIN dim_location l
    ON sm.LocationCode = l.LocationCode
GROUP BY
    l.LocationCode,
    l.LocationName,
    l.City
ORDER BY Total_Movement_Value DESC;


-- =====================
-- 07. SUPPLIER ANALYSIS
-- =====================

-- 07.1 Supplier-wise Purchase Price Analysis

SELECT
    s.SupplierCode,
    s.SupplierName,
    s.Country,
    COUNT(p.PriceLineKey) AS Total_Price_Records,
    ROUND(AVG(p.ContractPrice), 2) AS Average_Contract_Price,
    ROUND(MIN(p.ContractPrice), 2) AS Minimum_Contract_Price,
    ROUND(MAX(p.ContractPrice), 2) AS Maximum_Contract_Price
FROM purchase_price p
JOIN dim_supplier s
    ON p.SupplierCode = s.SupplierCode
GROUP BY
    s.SupplierCode,
    s.SupplierName,
    s.Country
ORDER BY Average_Contract_Price DESC;


-- ===========================
-- 08. PURCHASE PRICE ANALYSIS
-- ===========================

-- 08.1 Item-wise Purchase Price Analysis

SELECT
    i.ItemCode,
    i.ItemName,
    COUNT(p.PriceLineKey) AS Total_Price_Records,
    ROUND(AVG(p.ContractPrice), 2) AS Average_Contract_Price,
    ROUND(MIN(p.ContractPrice), 2) AS Minimum_Contract_Price,
    ROUND(MAX(p.ContractPrice), 2) AS Maximum_Contract_Price
FROM purchase_price p
JOIN dim_item i
    ON p.ItemCode = i.ItemCode
GROUP BY
    i.ItemCode,
    i.ItemName
ORDER BY Average_Contract_Price DESC;


-- =========================
-- 09. STOCK BUDGET ANALYSIS
-- =========================

-- 09.1 Overall Stock Budget Performance

SELECT
    COUNT(*) AS Total_Budget_Records,
    ROUND(SUM(PlanValue), 2) AS Total_Planned_Value,
    ROUND(AVG(PlanCoverDays), 2) AS Average_Plan_Cover_Days
FROM fact_stock_budget;


-- 09.2 Entity-wise Stock Budget

SELECT
    EntityCode,
    ROUND(SUM(PlanValue), 2) AS Total_Planned_Value,
    ROUND(AVG(PlanCoverDays), 2) AS Average_Plan_Cover_Days,
    COUNT(BudgetID) AS Total_Budget_Records
FROM fact_stock_budget
GROUP BY EntityCode
ORDER BY Total_Planned_Value DESC;


-- 09.3 Monthly Stock Budget Trend

SELECT
    PeriodKey,
    ROUND(SUM(PlanValue), 2) AS Total_Planned_Value,
    ROUND(AVG(PlanCoverDays), 2) AS Average_Plan_Cover_Days
FROM fact_stock_budget
GROUP BY PeriodKey
ORDER BY PeriodKey;


-- ===================================
-- 10. PHYSICAL STOCK COUNT & VARIANCE
-- ===================================

-- 10.1 Overall Stock Count Variance

SELECT
    COUNT(*) AS Total_Stock_Count_Records,
    SUM(SystemQty) AS Total_System_Quantity,
    SUM(CountedQty) AS Total_Physical_Quantity,
    SUM(CountedQty - SystemQty) AS Total_Stock_Variance,
    SUM(CASE
        WHEN CountedQty - SystemQty < 0 THEN 1
        ELSE 0
    END) AS Shortage_Records,
    SUM(CASE
        WHEN CountedQty - SystemQty > 0 THEN 1
        ELSE 0
    END) AS Excess_Records
FROM fact_stock_count;


-- 10.2 Location-wise Stock Count Variance

SELECT
    l.LocationCode,
    l.LocationName,
    SUM(f.SystemQty) AS Total_System_Quantity,
    SUM(f.CountedQty) AS Total_Physical_Quantity,
    SUM(f.CountedQty - f.SystemQty) AS Stock_Variance,
    COUNT(f.CountID) AS Total_Count_Records
FROM fact_stock_count f
JOIN dim_location l
    ON f.LocationCode = l.LocationCode
GROUP BY
    l.LocationCode,
    l.LocationName
ORDER BY Stock_Variance ASC;


-- 10.3 Item-wise Stock Count Variance

SELECT
    i.ItemCode,
    i.ItemName,
    SUM(f.SystemQty) AS Total_System_Quantity,
    SUM(f.CountedQty) AS Total_Physical_Quantity,
    SUM(f.CountedQty - f.SystemQty) AS Stock_Variance,
    COUNT(f.CountID) AS Total_Count_Records
FROM fact_stock_count f
JOIN dim_item i
    ON f.ItemCode = i.ItemCode
GROUP BY
    i.ItemCode,
    i.ItemName
ORDER BY Stock_Variance ASC;


-- 10.4 Monthly Stock Count Variance

SELECT
    DATE_FORMAT(CountDate, '%Y-%m') AS Count_Month,
    SUM(SystemQty) AS Total_System_Quantity,
    SUM(CountedQty) AS Total_Physical_Quantity,
    SUM(CountedQty - SystemQty) AS Stock_Variance,
    COUNT(CountID) AS Total_Count_Records
FROM fact_stock_count
GROUP BY DATE_FORMAT(CountDate, '%Y-%m')
ORDER BY Count_Month;