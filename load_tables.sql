DROP TABLE IF EXISTS cancer_incidence, state_health_expenditure, state_population,
  Economic_statistics, Treasury, SP500, President, Governor, Borders,
  Has_legislator, Legislators, States;

SOURCE create_tables.sql;

LOAD DATA LOCAL INFILE 'states.csv' INTO TABLE States
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(State_name, Abbreviation);
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'legislators.csv' INTO TABLE Legislators
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Bioguide_id, Name, @birthday, @gender)
SET Birthday = NULLIF(@birthday, ''), Gender = NULLIF(@gender, '');
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'has_legislator.csv' INTO TABLE Has_legislator
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Bioguide_id, `Year`, Chamber, State_name, @district, Party)
SET District = NULLIF(@district, '');
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'borders.csv' INTO TABLE Borders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(State_name, Bordering_state_name);
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'governor.csv' INTO TABLE Governor
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Governor_ID, Name, State, @party, Start_Year, @end_year)
SET Party = NULLIF(@party, ''), End_Year = NULLIF(@end_year, '');
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'president.csv' INTO TABLE President
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(PresID, Name, @party, Start_Year, @end_year)
SET Party = NULLIF(@party, ''), End_Year = NULLIF(@end_year, '');
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'sp500.csv' INTO TABLE SP500
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(`Date`, Price, @o, @h, @l, @vol, @chg)
SET `Open` = NULLIF(@o, ''), High = NULLIF(@h, ''), Low = NULLIF(@l, ''),
    Volume = NULLIF(@vol, ''), `Change` = NULLIF(@chg, '');
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'Treasury.csv' INTO TABLE Treasury
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(`Date`, `Yield`);
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'Economic_statistics.csv' INTO TABLE Economic_statistics
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(`state`, `year`, @a, @b, @c, @d, @e, @f, @g, @h, @i, @j, @k, @l, @m, @n, @o)
SET realGDP = NULLIF(@a, ''),
    realPersonalIncome = NULLIF(@b, ''),
    realPCE = NULLIF(@c, ''),
    GDP = NULLIF(@d, ''),
    personalIncome = NULLIF(@e, ''),
    disposablePersonalIncome = NULLIF(@f, ''),
    personalConsumption = NULLIF(@g, ''),
    realPerCapitaPersonalIncome = NULLIF(@h, ''),
    realPerCapitaPCE = NULLIF(@i, ''),
    perCapitaPersonalIncome = NULLIF(@j, ''),
    perCapitaDisposablePersonalIncome = NULLIF(@k, ''),
    perCapitaPCE = NULLIF(@l, ''),
    regionalPriceParity = NULLIF(@m, ''),
    regionalPriceDeflator = NULLIF(@n, ''),
    totalEmployment = NULLIF(@o, '');
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'state_population.csv' INTO TABLE state_population
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(`state`, `year`, population);
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'state_health_expenditure.csv' INTO TABLE state_health_expenditure
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(State_name, `Year`, Expenditure);
SHOW WARNINGS;

LOAD DATA LOCAL INFILE 'cancer_incidence.csv' INTO TABLE cancer_incidence
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(State_name, `Year`, Sex, Race, @cases)
SET Cases = NULLIF(@cases, '');
SHOW WARNINGS;