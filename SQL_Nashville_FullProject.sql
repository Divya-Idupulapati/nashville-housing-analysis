SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'secure_file_priv';

CREATE TABLE nashville_housing (
    UniqueID        INT PRIMARY KEY,
    ParcelID        VARCHAR(20),
    LandUse         VARCHAR(50),
    PropertyAddress VARCHAR(100),
    SaleDate        DATE,
    SalePrice       INT,
    LegalReference  VARCHAR(30),
    SoldAsVacant    VARCHAR(3),
    OwnerName       VARCHAR(100),
    OwnerAddress    VARCHAR(150),
    Acreage         DECIMAL(5,2),
    TaxDistrict     VARCHAR(50),
    LandValue       INT,
    BuildingValue   INT,
    TotalValue      INT,
    YearBuilt       SMALLINT,
    Bedrooms        SMALLINT,
    FullBath        SMALLINT,
    HalfBath        SMALLINT
);

LOAD DATA LOCAL INFILE '/private/tmp/Nashville_Housing.csv'
INTO TABLE nashville_housing
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    @UniqueID,
    @ParcelID,
    @LandUse,
    @PropertyAddress,
    @SaleDate,
    @SalePrice,
    @LegalReference,
    @SoldAsVacant,
    @OwnerName,
    @OwnerAddress,
    @Acreage,
    @TaxDistrict,
    @LandValue,
    @BuildingValue,
    @TotalValue,
    @YearBuilt,
    @Bedrooms,
    @FullBath,
    @HalfBath
)
SET
    UniqueID        = NULLIF(@UniqueID, ''),
    ParcelID        = NULLIF(@ParcelID, ''),
    LandUse         = NULLIF(@LandUse, ''),
    PropertyAddress = NULLIF(@PropertyAddress, ''),
    SaleDate        = STR_TO_DATE(NULLIF(@SaleDate, ''), '%M %d, %Y'),
    SalePrice       = NULLIF(@SalePrice, ''),
    LegalReference  = NULLIF(@LegalReference, ''),
    SoldAsVacant    = NULLIF(@SoldAsVacant, ''),
    OwnerName       = NULLIF(@OwnerName, ''),
    OwnerAddress    = NULLIF(@OwnerAddress, ''),
    Acreage         = NULLIF(@Acreage, ''),
    TaxDistrict     = NULLIF(@TaxDistrict, ''),
    LandValue       = NULLIF(@LandValue, ''),
    BuildingValue   = NULLIF(@BuildingValue, ''),
    TotalValue      = NULLIF(@TotalValue, ''),
    YearBuilt       = NULLIF(@YearBuilt, ''),
    Bedrooms        = NULLIF(@Bedrooms, ''),
    FullBath        = NULLIF(@FullBath, ''),
    HalfBath        = NULLIF(@HalfBath, '');

/*
Nashville Housing - Data Cleaning & Business Analysis
  
  BUSINESS OBJECTIVE:
  Analyze Nashville property sales to uncover market
  trends, pricing drivers, and investment opportunities that
  can inform real estate strategy and decision-making.
*/
    
 -- SECTION 1: DATA CLEANING
 
   SELECT *
    FROM nashville_housing;
    
-- Standardize Date Format
    
    -- STEP 1: Preview the conversion first
    
SELECT SaleDate,DATE(SaleDate) AS SaleDateConverted
FROM nashville_housing;
    
    -- STEP 2: Try updating SaleDate directly
  
UPDATE nashville_housing
SET SaleDate = DATE(SaleDate);

-- Populate Property Address Data
SELECT *
FROM nashville_housing 
WHERE PropertyAddress IS NULL;

SELECT COUNT(*)
FROM nashville_housing 
WHERE PropertyAddress IS NULL;

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, IFNULL(a.PropertyAddress, b.PropertyAddress) AS FilledAddress
FROM nashville_housing a
JOIN nashville_housing b
	ON a.ParcelID = b.ParcelID
    AND a.UniqueID != b.UniqueID
WHERE a.PropertyAddress IS NULL;

UPDATE nashville_housing a
JOIN nashville_housing b
    ON a.ParcelID = b.ParcelID
    AND a.UniqueID != b.UniqueID
SET a.PropertyAddress = IFNULL(a.PropertyAddress, b.PropertyAddress)
WHERE a.PropertyAddress IS NULL;    

-- Breaking out Address Into Individual Columns (Address, City, State)

SELECT PropertyAddress
FROM nashville_housing;

SELECT
    SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1) AS StreetAddress,
    SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1, LENGTH(PropertyAddress)) AS City
FROM nashville_housing;
    
ALTER TABLE nashville_housing
ADD COLUMN StreetAddress VARCHAR(100),
ADD COLUMN City    VARCHAR(50);
    
UPDATE nashville_housing
SET
    StreetAddress = SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1),
    City    = TRIM(SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1, LENGTH(PropertyAddress)));

ALTER TABLE nashville_housing
CHANGE StreetAddress PropertyStreetAddress VARCHAR(100);

ALTER TABLE nashville_housing
CHANGE City PropertyCity VARCHAR(50);

SELECT PropertyAddress, PropertyStreetAddress, PropertyCity
FROM nashville_housing;    



SELECT OwnerAddress
FROM nashville_housing;


SELECT
    SUBSTRING_INDEX(OwnerAddress, ',', 1) AS OwnerStreetAddress,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1)) AS OwnerCity,
    TRIM(SUBSTRING_INDEX(OwnerAddress, ',', -1)) AS OwnerState
FROM nashville_housing;
 
 
ALTER TABLE nashville_housing
ADD COLUMN OwnerStreetAddress VARCHAR(100),
ADD COLUMN OwnerCity    VARCHAR(50),
ADD COLUMN OwnerState   VARCHAR(10);


UPDATE nashville_housing
SET
    OwnerStreetAddress = SUBSTRING_INDEX(OwnerAddress, ',', 1),
    OwnerCity    = TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1)),
    OwnerState   = TRIM(SUBSTRING_INDEX(OwnerAddress, ',', -1));


SELECT OwnerAddress, OwnerStreetAddress,  OwnerCity, OwnerState
FROM nashville_housing;   
 
-- Change Y and N to Yes and No in 'Sold AS Vacant' field

SELECT DISTINCT(SoldASVacant), COUNT(SoldASVacant)
FROM nashville_housing
GROUP BY SoldAsVacant
ORDER BY 2;


SELECT SoldASVacant,
CASE WHEN SoldASVacant = 'Y' THEN 'Yes'
	 WHEN SoldASVacant = 'N' THEN 'No'
     ELSE SoldASVacant
     END AS SoldASVacantUpdated
FROM nashville_housing;


UPDATE nashville_housing
SET SoldASVacant = 
CASE WHEN SoldASVacant = 'Y' THEN 'Yes'
	 WHEN SoldASVacant = 'N' THEN 'No'
     ELSE SoldASVacant
     END;
 
 
 -- Remove Duplicates
WITH RowNumCTE AS( 
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY ParcelID,
			 PropertyAddress,
             SalePrice,
             SaleDate,
             LegalReference
             ORDER BY 
				UniqueID
) row_num
FROM nashville_housing
ORDER BY ParcelID
)
SELECT *
FROM RowNumCTE
WHERE row_num > 1
ORDER BY PropertyAddress;
 
 
DELETE FROM nashville_housing
WHERE UniqueID IN (
    SELECT UniqueID FROM (
        SELECT UniqueID,
            ROW_NUMBER() OVER(
                PARTITION BY ParcelID,
                             PropertyAddress,
                             SalePrice,
                             SaleDate,
                             LegalReference
                ORDER BY UniqueID
            ) AS row_num
        FROM nashville_housing
    ) temp
    WHERE row_num > 1
);
 

-- Delete Unused Columns

SELECT *
FROM nashville_housing;

ALTER TABLE nashville_housing
DROP COLUMN OwnerAddress,
DROP COLUMN TaxDistrict,
DROP COLUMN PropertyAddress;
 
SELECT count(*)
FROM nashville_housing;

-- SECTION 2: SALES TREND ANALYSIS
-- Business Question: How has the Nashville housing market grown or declined over time?

-- 2A. Total sales volume and revenue by year
-- Insight: Identifies market growth years and slowdowns
SELECT
    YEAR(SaleDate)          AS SaleYear,
    COUNT(*)                AS TotalTransactions,
    SUM(SalePrice)          AS TotalRevenue,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    MIN(SalePrice)          AS MinSalePrice,
    MAX(SalePrice)          AS MaxSalePrice
FROM nashville_housing
WHERE SalePrice > 0
GROUP BY YEAR(SaleDate)
ORDER BY SaleYear;

-- 2B. Monthly sales trend (volume + avg price)
-- Insight: Reveals seasonality — which months are hottest for buying/selling
SELECT
    YEAR(SaleDate)           AS SaleYear,
    MONTH(SaleDate)          AS SaleMonth,
    DATE_FORMAT(SaleDate, '%Y-%m') AS YearMonth,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice
FROM nashville_housing
WHERE SalePrice > 0
GROUP BY YEAR(SaleDate), MONTH(SaleDate), DATE_FORMAT(SaleDate, '%Y-%m')
ORDER BY SaleYear, SaleMonth;

-- 2C. Year-over-Year growth in avg sale price
-- Insight: Quantifies market appreciation rate for investment decisions
WITH YearlyAvg AS (
    SELECT
        YEAR(SaleDate) AS SaleYear,
        ROUND(AVG(SalePrice), 0) AS AvgPrice
    FROM nashville_housing
    WHERE SalePrice > 0
    GROUP BY YEAR(SaleDate)
)
SELECT
    SaleYear,
    AvgPrice,
    LAG(AvgPrice) OVER (ORDER BY SaleYear) AS PrevYearAvgPrice,
    ROUND(
        (AvgPrice - LAG(AvgPrice) OVER (ORDER BY SaleYear)) /
        LAG(AvgPrice) OVER (ORDER BY SaleYear) * 100, 2
    ) AS YoY_Growth_Pct
FROM YearlyAvg
ORDER BY SaleYear;


-- SECTION 3: LAND USE & PROPERTY TYPE ANALYSIS
-- Business Question: Which property types are most traded and which command the highest prices?

-- 3A. Sales volume and avg price by land use
-- Insight: Helps investors target high-value or high-volume property types
SELECT
    LandUse,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    ROUND(MIN(SalePrice), 0) AS MinPrice,
    ROUND(MAX(SalePrice), 0) AS MaxPrice,
    SUM(SalePrice)           AS TotalRevenue
FROM nashville_housing
WHERE SalePrice > 0
GROUP BY LandUse
ORDER BY TotalSales DESC;


-- 3B. Top 10 most sold land use types
-- Insight: Quickly shows market composition — residential vs commercial vs land
SELECT
    LandUse,
    COUNT(*) AS TotalSales,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS MarketSharePct
FROM nashville_housing
GROUP BY LandUse
ORDER BY TotalSales DESC
LIMIT 10;



-- SECTION 4: PRICE VS ASSESSED VALUE ANALYSIS
-- Business Question: Are buyers paying fair value, overpaying,or finding deals in Nashville?

-- 4A. Sale price vs total assessed value ratio
-- A ratio > 1 means buyer paid MORE than assessed value (seller's market)
-- A ratio < 1 means buyer paid LESS (buyer's market / deal)
SELECT
    UniqueID,
    PropertyCity,
    LandUse,
    SalePrice,
    TotalValue,
    ROUND(SalePrice / NULLIF(TotalValue, 0), 2)     AS PriceToValueRatio,
    CASE
        WHEN SalePrice > TotalValue * 1.1  THEN 'Overpaid (>10% above assessed)'
        WHEN SalePrice < TotalValue * 0.9  THEN 'Good Deal (>10% below assessed)'
        ELSE 'Fair Market Value'
    END AS DealCategory
FROM nashville_housing
WHERE SalePrice > 0 AND TotalValue > 0;


-- 4B. Summary of deal categories across the market
-- Insight: What % of Nashville transactions were deals vs overpaid?
SELECT
    CASE
        WHEN SalePrice > TotalValue * 1.1  THEN 'Overpaid'
        WHEN SalePrice < TotalValue * 0.9  THEN 'Good Deal'
        ELSE 'Fair Market Value'
    END AS DealCategory,
    COUNT(*) AS TotalTransactions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS Percentage,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice
FROM nashville_housing
WHERE SalePrice > 0 AND TotalValue > 0
GROUP BY DealCategory
ORDER BY TotalTransactions DESC;


-- 4C. Avg price-to-value ratio by land use
-- Insight: Which property types are most over/undervalued?
SELECT
    LandUse,
    COUNT(*)                                              AS TotalSales,
    ROUND(AVG(SalePrice / NULLIF(TotalValue, 0)), 2)      AS AvgPriceToValueRatio,
    ROUND(AVG(SalePrice), 0)                              AS AvgSalePrice,
    ROUND(AVG(TotalValue), 0)                             AS AvgAssessedValue
FROM nashville_housing
WHERE SalePrice > 0 AND TotalValue > 0
GROUP BY LandUse
ORDER BY AvgPriceToValueRatio DESC;


-- SECTION 5: CITY-LEVEL MARKET COMPARISON
-- Business Question: Which Nashville neighborhoods/cities
-- are the most expensive and most active?

-- 5A. Market overview by city
-- Insight: Ranks cities by avg price and volume — key for location strategy
SELECT
    PropertyCity,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    ROUND(MIN(SalePrice), 0) AS MinSalePrice,
    ROUND(MAX(SalePrice), 0) AS MaxSalePrice,
    SUM(SalePrice)           AS TotalRevenue
FROM nashville_housing
WHERE SalePrice > 0 AND PropertyCity IS NOT NULL AND PropertyCity != ''
GROUP BY PropertyCity
ORDER BY AvgSalePrice DESC;


-- 5B. Top 10 cities by transaction volume
-- Insight: Identifies most liquid markets — easier to buy and sell
SELECT
    PropertyCity,
    COUNT(*) AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice
FROM nashville_housing
WHERE SalePrice > 0 AND PropertyCity IS NOT NULL AND PropertyCity != ''
GROUP BY PropertyCity
ORDER BY TotalSales DESC
LIMIT 10;


-- 5C. City price trend over time (for Power BI line chart)
-- Insight: Which cities are appreciating fastest?
SELECT
    PropertyCity,
    YEAR(SaleDate)           AS SaleYear,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice
FROM nashville_housing
WHERE SalePrice > 0
    AND PropertyCity IS NOT NULL
    AND PropertyCity != ''
GROUP BY PropertyCity, YEAR(SaleDate)
ORDER BY PropertyCity, SaleYear;



-- SECTION 6: PROPERTY FEATURES VS SALE PRICE
-- Business Question: What physical characteristics most influence a property's sale price?


-- 6A. Avg sale price by number of bedrooms
-- Insight: Quantifies the bedroom premium in Nashville
SELECT
    Bedrooms,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    ROUND(AVG(SalePrice), 0) - FIRST_VALUE(ROUND(AVG(SalePrice),0))
        OVER (ORDER BY Bedrooms) AS PriceUpliftVs1Bed
FROM nashville_housing
WHERE SalePrice > 0 AND Bedrooms > 0 AND Bedrooms <= 8
GROUP BY Bedrooms
ORDER BY Bedrooms;


-- 6B. Avg sale price by bathroom count (full baths)
SELECT
    FullBath,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice
FROM nashville_housing
WHERE SalePrice > 0 AND FullBath > 0 AND FullBath <= 6
GROUP BY FullBath
ORDER BY FullBath;


-- 6C. Property age vs sale price
-- Groups properties into age buckets to show era-based pricing
-- Insight: Are newer or historic homes fetching premiums?
SELECT
    CASE
        WHEN YearBuilt >= 2010 THEN 'New Build (2010+)'
        WHEN YearBuilt >= 1990 THEN 'Modern (1990-2009)'
        WHEN YearBuilt >= 1970 THEN 'Established (1970-1989)'
        WHEN YearBuilt >= 1950 THEN 'Mid-Century (1950-1969)'
        WHEN YearBuilt  < 1950 THEN 'Historic (Pre-1950)'
        ELSE 'Unknown'
    END AS PropertyEra,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    ROUND(AVG(Acreage), 2)   AS AvgAcreage
FROM nashville_housing
WHERE SalePrice > 0 AND YearBuilt IS NOT NULL AND YearBuilt > 0
GROUP BY PropertyEra
ORDER BY AvgSalePrice DESC;


-- 6D. Land value vs building value contribution
-- Insight: Is value driven by the land or the structure?
SELECT
    LandUse,
    ROUND(AVG(LandValue), 0)                                         AS AvgLandValue,
    ROUND(AVG(BuildingValue), 0)                                     AS AvgBuildingValue,
    ROUND(AVG(LandValue) / NULLIF(AVG(TotalValue), 0) * 100, 1)     AS LandValuePct,
    ROUND(AVG(BuildingValue) / NULLIF(AVG(TotalValue), 0) * 100, 1) AS BuildingValuePct
FROM nashville_housing
WHERE TotalValue > 0
GROUP BY LandUse
ORDER BY AvgLandValue DESC
LIMIT 15;




-- SECTION 7: VACANT PROPERTY & INVESTMENT ANALYSIS
-- Business Question: What is the scale of vacant land
-- opportunity in Nashville, and where is it concentrated?

-- 7A. Vacant vs non-vacant breakdown
-- Insight: Sizes the vacant land investment market
SELECT
    SoldAsVacant,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    SUM(SalePrice)           AS TotalRevenue,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS MarketSharePct
FROM nashville_housing
WHERE SalePrice > 0
GROUP BY SoldAsVacant;


-- 7B. Vacant property sales by city
-- Insight: Identifies cities with highest development/investment opportunity
SELECT
    PropertyCity,
    COUNT(*)                 AS VacantSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    ROUND(AVG(Acreage), 2)   AS AvgAcreage
FROM nashville_housing
WHERE SoldAsVacant = 'Yes'
    AND SalePrice > 0
    AND PropertyCity IS NOT NULL
    AND PropertyCity != ''
GROUP BY PropertyCity
ORDER BY VacantSales DESC
LIMIT 15;


-- 7C. Absentee owner analysis
-- Properties where owner city differs from property city = likely investor-owned
-- Insight: Quantifies investor presence in the Nashville market
SELECT
    CASE
        WHEN OwnerCity != PropertyCity
         AND OwnerCity IS NOT NULL
         AND OwnerCity != ''         THEN 'Absentee / Investor Owner'
        WHEN OwnerCity = PropertyCity THEN 'Local Owner'
        ELSE 'Unknown'
    END AS OwnershipType,
    COUNT(*)                 AS TotalProperties,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS Percentage
FROM nashville_housing
WHERE SalePrice > 0
GROUP BY OwnershipType
ORDER BY TotalProperties DESC;


-- 7D. Vacant land price trend over time
-- Insight: Is vacant land appreciating? Good signal for developers/investors
SELECT
    YEAR(SaleDate)           AS SaleYear,
    COUNT(*)                 AS VacantSales,
    ROUND(AVG(SalePrice), 0) AS AvgVacantPrice,
    ROUND(AVG(Acreage), 2)   AS AvgAcreage
FROM nashville_housing
WHERE SoldAsVacant = 'Yes' AND SalePrice > 0
GROUP BY YEAR(SaleDate)
ORDER BY SaleYear;



-- POWER BI READY VIEWS
-- These views are optimized as direct data sources for Power BI dashboards


-- View 1: Full cleaned dataset for Power BI
CREATE OR REPLACE VIEW vw_NashvilleHousingClean AS
SELECT
    UniqueID, ParcelID, LandUse, SaleDate,
    YEAR(SaleDate) AS SaleYear, MONTH(SaleDate) AS SaleMonth,
    SalePrice, SoldAsVacant,
    Acreage, LandValue, BuildingValue, TotalValue,
    ROUND(SalePrice / NULLIF(TotalValue, 0), 2) AS PriceToValueRatio,
    YearBuilt,
    CASE
        WHEN YearBuilt >= 2010 THEN 'New Build (2010+)'
        WHEN YearBuilt >= 1990 THEN 'Modern (1990-2009)'
        WHEN YearBuilt >= 1970 THEN 'Established (1970-1989)'
        WHEN YearBuilt >= 1950 THEN 'Mid-Century (1950-1969)'
        WHEN YearBuilt  < 1950 THEN 'Historic (Pre-1950)'
        ELSE 'Unknown'
    END AS PropertyEra,
    Bedrooms, FullBath, HalfBath,
    PropertyStreetAddress, PropertyCity,
    OwnerStreetAddress, OwnerCity, OwnerState,
    CASE
        WHEN OwnerCity != PropertyCity
         AND OwnerCity IS NOT NULL
         AND OwnerCity != ''         THEN 'Absentee / Investor'
        WHEN OwnerCity = PropertyCity THEN 'Local Owner'
        ELSE 'Unknown'
    END AS OwnershipType,
    CASE
        WHEN SalePrice > TotalValue * 1.1 THEN 'Overpaid'
        WHEN SalePrice < TotalValue * 0.9 THEN 'Good Deal'
        ELSE 'Fair Market Value'
    END AS DealCategory
FROM nashville_housing
WHERE SalePrice > 0;

-- View 2: City-level summary for map visuals in Power BI
CREATE OR REPLACE VIEW vw_CityMarketSummary AS
SELECT
    PropertyCity,
    COUNT(*)                 AS TotalSales,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    MAX(SalePrice)           AS MaxSalePrice,
    SUM(SalePrice)           AS TotalRevenue,
    ROUND(AVG(Acreage), 2)   AS AvgAcreage,
    SUM(CASE WHEN SoldAsVacant = 'Yes' THEN 1 ELSE 0 END) AS VacantSales
FROM nashville_housing
WHERE SalePrice > 0 AND PropertyCity IS NOT NULL AND PropertyCity != ''
GROUP BY PropertyCity;

-- View 3: Yearly trend for KPI and line charts
CREATE OR REPLACE VIEW vw_YearlySalesTrend AS
SELECT
    YEAR(SaleDate)           AS SaleYear,
    COUNT(*)                 AS TotalTransactions,
    ROUND(AVG(SalePrice), 0) AS AvgSalePrice,
    SUM(SalePrice)           AS TotalRevenue
FROM nashville_housing
WHERE SalePrice > 0
GROUP BY YEAR(SaleDate)
ORDER BY SaleYear;




    