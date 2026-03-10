CREATE DATABASE TradeDataWarehouse;

CREATE TABLE FactTable (
    CountryKey INT NOT NULL,
    DateKey INT NOT NULL,
    TradeGroupKey INT NOT NULL,
    TradeTypeKey INT NOT NULL,
    TradeValue DECIMAL(18,2),

    CONSTRAINT PK_FactTable PRIMARY KEY CLUSTERED (
        CountryKey, DateKey, TradeGroupKey, TradeTypeKey
    ),

    FOREIGN KEY (CountryKey) REFERENCES DimCountry(CountryKey),
    FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
    FOREIGN KEY (TradeGroupKey) REFERENCES DimTradeGroup(TradeGroupKey),
    FOREIGN KEY (TradeTypeKey) REFERENCES DimTradeType(TradeTypeKey)
);


CREATE TABLE DimTradeType (
    TradeTypeKey INT PRIMARY KEY,
    DomesticInventoryImpact VARCHAR(50),
    TradeActivityRole VARCHAR(50),
    TradeDirection VARCHAR(50),
    TradeTypeName VARCHAR(100)
);

CREATE TABLE DimTradeGroup (
    TradeGroupKey INT PRIMARY KEY,
    IsEURelatedGroup BIT,
    TradeGroupCategory VARCHAR(100),
    TradeGroupDescription VARCHAR(255),
    TradeGroupName VARCHAR(100)
);

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    DateYear INT,
    DateQuarter INT,
    DateMonth VARCHAR(50),
    IsCurrentYear BIT
);

CREATE TABLE DimCountry (
    CountryKey INT PRIMARY KEY,
    Continent VARCHAR(50),
    CountryISO_Code VARCHAR(10),
    CountryName VARCHAR(100),
    IsEUMember BIT
);

drop table DimCountry
drop table DimDate
drop table DimTradeGroup
drop table DimTradeType
drop table FactTable

select * from  FactTable
select * from DimTradeType
select * from DimTradeGroup
select * from DimDate
select * from DimCountry

truncate table DimCountry
truncate table DimDate
truncate table DimTradeGroup
truncate table DimTradeType




SELECT TOP 5 
    dc.CountryName,
    SUM(ft.TradeValue) AS TotalTradeValue
FROM 
    FactTable ft
JOIN 
    DimCountry dc ON ft.CountryKey = dc.CountryKey
GROUP BY 
    dc.CountryName
ORDER BY 
    TotalTradeValue DESC;


    BHAVANS-BOOK-36\SQLEXPRESS - SERVER NAME 


WITH RankedImports AS (
    SELECT 
        dd.DateYear,
        dc.CountryName,
        SUM(ft.TradeValue) AS TotalImportValue,
        ROW_NUMBER() OVER (
            PARTITION BY dd.DateYear 
            ORDER BY SUM(ft.TradeValue) DESC
        ) AS RankPerYear
    FROM 
        FactTable ft
    JOIN 
        DimCountry dc ON ft.CountryKey = dc.CountryKey
    JOIN 
        DimTradeType dtt ON ft.TradeTypeKey = dtt.TradeTypeKey
    JOIN 
        DimDate dd ON ft.DateKey = dd.DateKey
    WHERE 
        dtt.TradeTypeName = 'IMPORT'
    GROUP BY 
        dd.DateYear, dc.CountryName
)
SELECT 
    DateYear,
    CountryName,
    TotalImportValue
FROM 
    RankedImports
WHERE 
    RankPerYear = 1
ORDER BY 
    DateYear;


    WITH RankedImports AS (
    SELECT 
        dd.DateYear,
        dc.CountryName,
        SUM(ft.TradeValue) AS TotalImportValue,
        ROW_NUMBER() OVER (
            PARTITION BY dd.DateYear 
            ORDER BY SUM(ft.TradeValue) DESC
        ) AS RankPerYear
    FROM 
        FactTable ft
    JOIN 
        DimCountry dc ON ft.CountryKey = dc.CountryKey
    JOIN 
        DimTradeType dtt ON ft.TradeTypeKey = dtt.TradeTypeKey
    JOIN 
        DimDate dd ON ft.DateKey = dd.DateKey
    WHERE 
        dtt.TradeTypeName = 'EXPORT'
    GROUP BY 
        dd.DateYear, dc.CountryName
)
SELECT 
    DateYear,
    CountryName,
    TotalImportValue
FROM 
    RankedImports
WHERE 
    RankPerYear = 1
ORDER BY 
    DateYear;



    SELECT 
    dd.DateYear,
    dtt.TradeTypeName,
    SUM(ft.TradeValue) AS TotalTradeValue
FROM 
    FactTable ft
JOIN 
    DimCountry dc ON ft.CountryKey = dc.CountryKey
JOIN 
    DimTradeType dtt ON ft.TradeTypeKey = dtt.TradeTypeKey
JOIN 
    DimDate dd ON ft.DateKey = dd.DateKey
WHERE 
    dc.CountryName = 'Ireland'
    AND dtt.TradeTypeName IN ('IMPORT', 'EXPORT')
GROUP BY 
    dd.DateYear, dtt.TradeTypeName
ORDER BY 
    dd.DateYear, dtt.TradeTypeName;

SELECT 
    dDate.DateYear,
    dDate.DateMonth,
    dCountry.CountryName,
    dCountry.CountryISO_Code,
    dTradeType.TradeDirection, 
    SUM(fact.TradeValue) AS TotalTradeValue
FROM 
    FactTable fact
    INNER JOIN DimDate dDate ON fact.DateKey = dDate.DateKey
    INNER JOIN DimCountry dCountry ON fact.CountryKey = dCountry.CountryKey
    INNER JOIN DimTradeType dTradeType ON fact.TradeTypeKey = dTradeType.TradeTypeKey
    INNER JOIN DimTradeGroup dTradeGroup ON fact.TradeGroupKey = dTradeGroup.TradeGroupKey
WHERE 
    dTradeType.TradeDirection IN ('IMPORT', 'EXPORT')
GROUP BY 
    dDate.DateYear,
    dDate.DateMonth,
    dCountry.CountryName,
    dCountry.CountryISO_Code,
    dTradeType.TradeDirection
ORDER BY 
    dDate.DateYear,
    dDate.DateMonth,
    dCountry.CountryName,
    dTradeType.TradeDirection;



    SELECT
    TT.Trade_Type_Name,
    SUM(F.Trade_Value) AS Total_Trade_Value
FROM
    FactTable AS F
JOIN
    DimTradeType AS TT ON F.Trade_Type_ID = TT.Trade_Type_ID
GROUP BY
    TT.Trade_Type_Name
ORDER BY
    Total_Trade_Value DESC;