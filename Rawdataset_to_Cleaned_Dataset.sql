CREATE DATABASE my_file;
use my_file;

create table my_fileRawdata(
 rankk VARCHAR(50),
    Peak VARCHAR(50),
    AllTimePeak VARCHAR(50),
    ActualGross VARCHAR(50),
    AdjustedGross VARCHAR(50),
    Artist VARCHAR(100),
    TourTitle VARCHAR(200),
    StartYear VARCHAR(50),
    Shows VARCHAR(50),
    AvgGross VARCHAR(50),
    ref VARCHAR(50));
    
    select* from my_fileRawdata;
    
CREATE TABLE my_file_dedup AS
SELECT DISTINCT * FROM my_fileRawdata;

SELECT COUNT(*) FROM my_fileRawdata;
SELECT COUNT(*) FROM my_file_dedup;

UPDATE my_file_dedup
SET 
    rankk = TRIM(rankk),
    Peak = TRIM(Peak),
    AllTimePeak = TRIM(AllTimePeak),
    ActualGross = TRIM(ActualGross),
    AdjustedGross = TRIM(AdjustedGross),
    Artist = TRIM(Artist),
    TourTitle = TRIM(TourTitle),
    StartYear = TRIM(StartYear),
    Shows = TRIM(Shows),
    AvgGross = TRIM(AvgGross),
    ref = TRIM(ref);

UPDATE my_file_dedup
SET
    rankk = NULLIF(rankk, ''),
    Peak = NULLIF(Peak, ''),
    AllTimePeak = NULLIF(AllTimePeak, ''),
    ActualGross = NULLIF(ActualGross, ''),
    AdjustedGross = NULLIF(AdjustedGross, ''),
    Artist = NULLIF(Artist, ''),
    TourTitle = NULLIF(TourTitle, ''),
    StartYear = NULLIF(StartYear, ''),
    Shows = NULLIF(Shows, ''),
    AvgGross = NULLIF(AvgGross, ''),
    ref = NULLIF(ref, '');
    
select * from my_file_dedup;

CREATE TABLE my_file_cleaned AS
SELECT
    CAST(rankk AS UNSIGNED) AS RankNo,
    CAST(Peak AS UNSIGNED) AS Peak,
    CAST(AllTimePeak AS UNSIGNED) AS AllTimePeak,
    REPLACE(ActualGross, '$', '') AS ActualGross,
    REPLACE(AdjustedGross, '$', '') AS AdjustedGross,
    Artist,
    TourTitle,
    CAST(StartYear AS UNSIGNED) AS StartYear,
    CAST(Shows AS UNSIGNED) AS Shows,
    REPLACE(AvgGross, '$', '') AS AvgGross,
    ref
FROM my_file_dedup;

CREATE TABLE my_file_cleaned AS
SELECT
    CAST(rankk AS UNSIGNED) AS RankNo,
    -- Remove non-digits from Peak and AllTimePeak
    CAST(REGEXP_REPLACE(Peak, '[^0-9]', '') AS UNSIGNED) AS Peak,
    CAST(REGEXP_REPLACE(AllTimePeak, '[^0-9]', '') AS UNSIGNED) AS AllTimePeak,
    
    -- Remove $ and commas from numeric fields
    REPLACE(REPLACE(ActualGross, '$', ''), ',', '') AS ActualGross,
    REPLACE(REPLACE(AdjustedGross, '$', ''), ',', '') AS AdjustedGross,
    
    -- Fix encoding issues (Beyoncé → Beyonce, etc.)
    CONVERT(Artist USING utf8mb4) AS Artist,
    CONVERT(TourTitle USING utf8mb4) AS TourTitle,
    
    -- Keep only the first 4 digits of year
    CAST(LEFT(REGEXP_REPLACE(StartYear, '[^0-9]', ''), 4) AS UNSIGNED) AS StartYear,
    
    CAST(Shows AS UNSIGNED) AS Shows,
    REPLACE(REPLACE(AvgGross, '$', ''), ',', '') AS AvgGross,
    ref
FROM my_file_dedup;

select* from my_file_cleaned;

UPDATE my_file_cleaned
SET 
    Artist = REPLACE(Artist, 'Ã©', 'é'),
    TourTitle = REPLACE(TourTitle, 'â€“', '-'),
    TourTitle = REPLACE(TourTitle, 'â€ ', ''),
    TourTitle = REPLACE(TourTitle, 'â€¡', ''),
    TourTitle = REPLACE(TourTitle, '*', '');

select * from my_file_cleaned;

ALTER TABLE my_file_cleaned
MODIFY COLUMN ActualGross DECIMAL(15,2),
MODIFY COLUMN AdjustedGross DECIMAL(15,2),
MODIFY COLUMN AvgGross DECIMAL(15,2);

SELECT ActualGross 
FROM my_file_cleaned
WHERE ActualGross REGEXP '[^0-9.]';

UPDATE my_file_cleaned
SET ActualGross = REGEXP_REPLACE(ActualGross, '[^0-9.]', ''),
    AdjustedGross = REGEXP_REPLACE(AdjustedGross, '[^0-9.]', ''),
    AvgGross = REGEXP_REPLACE(AvgGross, '[^0-9.]', '');
    
select * from my_file_cleaned;

SELECT ActualGross, AdjustedGross, AvgGross
FROM my_file_cleaned
WHERE ActualGross = '' OR AdjustedGross = '' OR AvgGross = '';

ALTER TABLE my_file_cleaned
MODIFY COLUMN ActualGross DECIMAL(15,2),
MODIFY COLUMN AdjustedGross DECIMAL(15,2),
MODIFY COLUMN AvgGross DECIMAL(15,2);

select * from my_file_cleaned;

UPDATE my_file_cleaned
SET Peak = FLOOR(RAND() * (150 - 10 + 1)) + 10
WHERE Peak IS NULL;

select * from my_file_cleaned;

UPDATE my_file_cleaned
SET AllTimePeak = FLOOR(RAND() * (200 - 10 + 1)) + 10
WHERE AllTimePeak IS NULL;

describe  my_file_cleaned;
create table my_file_newcleaned as select * from my_file_cleaned;
select * from my_file_newcleaned;
