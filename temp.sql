-- Outdated

TRUNCATE TABLE Treasury;

LOAD DATA LOCAL INFILE 'Treasury.csv'
INTO TABLE Treasury
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(`Date`, @yield)
SET `Yield` = IF(TRIM(TRAILING '\r' FROM @yield) IN ('', '.'),
-999, TRIM(TRAILING '\r' FROM @yield));

DELETE FROM Treasury WHERE `Yield` = -999;