CREATE OR REPLACE VIEW StateGov AS
SELECT s.State_name, g.Name, g.Party, g.Start_Year, g.End_Year
FROM Governor g JOIN States s ON s.Abbreviation = g.State;

CREATE OR REPLACE VIEW ChamberControl AS
SELECT `Year`, Chamber,
       100 * AVG(Party = 'Republican') AS PctR,
       100 * AVG(Party = 'Democrat') AS PctD,
       CASE WHEN SUM(Party = 'Republican') > SUM(Party = 'Democrat') THEN 'Republican'
            WHEN SUM(Party = 'Democrat') > SUM(Party = 'Republican') THEN 'Democrat'
            ELSE 'Tied' END AS Majority
FROM Has_legislator
GROUP BY `Year`, Chamber;

CREATE OR REPLACE VIEW SPYear AS
SELECT YEAR(`Date`) AS `Year`, AVG(Price) AS AvgPrice, MAX(High - Low) AS MaxSpread
FROM SP500
GROUP BY YEAR(`Date`);

CREATE OR REPLACE VIEW CancerState AS
SELECT c.State_name, c.`Year`,
       SUM(IF(c.Sex = 'Female', c.Cases, NULL)) AS FemaleCases,
       100 * SUM(c.Cases) / MAX(p.population) AS RatePer100k,
       100 * SUM(IF(c.Sex = 'Female', c.Cases, NULL)) / MAX(p.population) AS FemalePer100k
FROM cancer_incidence c
LEFT JOIN state_population p ON p.`state` = c.State_name AND p.`year` = c.`Year`
GROUP BY c.State_name, c.`Year`;

CREATE OR REPLACE VIEW HealthGDP AS
SELECT h.State_name, h.`Year`, h.Expenditure, e.GDP
FROM state_health_expenditure h
JOIN Economic_statistics e ON e.`state` = h.State_name AND e.`year` = h.`Year`
WHERE e.GDP > 0;

-- Q1
SELECT c.Chamber, FLOOR(c.PctR / 10) * 10 AS PctRepublicanFrom,
       ROUND(AVG(s.AvgPrice), 2) AS AvgSP500
FROM ChamberControl c
JOIN SPYear s ON s.`Year` = c.`Year`
WHERE c.`Year` >= 1970
GROUP BY c.Chamber, PctRepublicanFrom
ORDER BY c.Chamber, PctRepublicanFrom;

-- Q2
SELECT IF(g.Party LIKE 'Republican%', 'Republican', 'Democrat') AS GovernorParty,
       ROUND(AVG(c.FemaleCases), 1) AS MeanFemaleCases
FROM CancerState c
JOIN StateGov g ON g.State_name = c.State_name
  AND g.Start_Year <= c.`Year` AND (g.End_Year IS NULL OR g.End_Year > c.`Year`)
WHERE c.`Year` = 2023 AND (g.Party LIKE 'Republican%' OR g.Party LIKE 'Democrat%')
GROUP BY GovernorParty;

-- Q3
SELECT `state`, `year`, GDP, personalIncome
FROM Economic_statistics
WHERE GDP IS NOT NULL AND personalIncome IS NOT NULL
ORDER BY `state`, `year`;

-- Q4
SELECT FLOOR((e.`year` - 1) / 4) * 4 + 1 AS CycleStart,
       IF(g.Party LIKE 'Republican%', 'Republican', 'Democrat') AS GovernorParty,
       ROUND(SUM(e.perCapitaPersonalIncome * p.population) / SUM(p.population), 2) AS PerCapitaIncome
FROM Economic_statistics e
JOIN state_population p ON p.`state` = e.`state` AND p.`year` = e.`year`
JOIN StateGov g ON g.State_name = e.`state`
  AND g.Start_Year <= e.`year` AND (g.End_Year IS NULL OR g.End_Year > e.`year`)
WHERE e.perCapitaPersonalIncome IS NOT NULL
  AND (g.Party LIKE 'Republican%' OR g.Party LIKE 'Democrat%')
GROUP BY CycleStart, GovernorParty
ORDER BY CycleStart, GovernorParty;

-- Q5
SELECT s.`Year`, s.MaxSpread, ROUND(c.PctD, 2) AS PctHouseDemocrat
FROM SPYear s
JOIN ChamberControl c ON c.`Year` = s.`Year` AND c.Chamber = 'house'
ORDER BY s.`Year`;

-- Q6
SELECT p.Party AS PresidentParty,
       IF(p.Party LIKE CONCAT(h.Majority, '%') AND p.Party LIKE CONCAT(sn.Majority, '%'),
          'Unified', 'Divided') AS Government,
       ROUND(AVG(s.AvgPrice), 2) AS AvgSP500
FROM SPYear s
JOIN President p ON p.Start_Year <= s.`Year` AND (p.End_Year IS NULL OR p.End_Year > s.`Year`)
JOIN ChamberControl h ON h.`Year` = s.`Year` AND h.Chamber = 'house'
JOIN ChamberControl sn ON sn.`Year` = s.`Year` AND sn.Chamber = 'senate'
GROUP BY PresidentParty, Government
ORDER BY PresidentParty, Government;

-- Q7
SELECT p.Party AS PresidentParty, ROUND(AVG(n.PctGDP), 2) AS AvgHealthPctGDP
FROM (SELECT `Year`, 100 * SUM(Expenditure) / SUM(GDP) AS PctGDP
      FROM HealthGDP GROUP BY `Year`) n
JOIN President p ON p.Start_Year <= n.`Year` AND (p.End_Year IS NULL OR p.End_Year > n.`Year`)
GROUP BY PresidentParty;

-- Q8
WITH Ranked AS (
  SELECT h.State_name, h.`Year`,
         ROW_NUMBER() OVER (PARTITION BY h.`Year` ORDER BY h.Expenditure / p.population) AS rn,
         COUNT(*) OVER (PARTITION BY h.`Year`) AS n
  FROM state_health_expenditure h
  JOIN state_population p ON p.`state` = h.State_name AND p.`year` = h.`Year`
)
SELECT r.`Year`, IF(r.rn > CEIL(r.n / 2), 'Above median', 'At or below median') AS SpendingGroup,
       ROUND(AVG(c.RatePer100k), 2) AS AvgRatePer100k
FROM Ranked r
JOIN CancerState c ON c.State_name = r.State_name AND c.`Year` = r.`Year`
GROUP BY r.`Year`, SpendingGroup
ORDER BY r.`Year`, SpendingGroup;

-- Q9
WITH Neighbors AS (
  SELECT c.State_name, c.`Year`, c.RatePer100k,
         100 * AVG(g.Party LIKE 'Republican%') AS PctR
  FROM CancerState c
  JOIN Borders b ON b.State_name = c.State_name
  JOIN StateGov g ON g.State_name = b.Bordering_state_name
    AND g.Start_Year <= c.`Year` AND (g.End_Year IS NULL OR g.End_Year > c.`Year`)
  GROUP BY c.State_name, c.`Year`, c.RatePer100k
)
SELECT FLOOR(PctR / 25) * 25 AS PctRepublicanNeighborsFrom,
       ROUND(AVG(RatePer100k), 2) AS AvgRatePer100k
FROM Neighbors
GROUP BY PctRepublicanNeighborsFrom
ORDER BY PctRepublicanNeighborsFrom;

-- Q10
SELECT s.`Year`, ROUND(s.AvgPrice, 2) AS AvgSP500, SUM(h.Expenditure) AS HealthExpenditure
FROM SPYear s
JOIN state_health_expenditure h ON h.`Year` = s.`Year`
GROUP BY s.`Year`, s.AvgPrice
ORDER BY s.`Year`;

-- Q11
DROP PROCEDURE IF EXISTS HouseFlipSP500;
DELIMITER $$
CREATE PROCEDURE HouseFlipSP500()
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_year, v_prev_year INT;
  DECLARE v_majority, v_prev_majority VARCHAR(10);
  DECLARE cur CURSOR FOR
    SELECT `Year`, Majority FROM ChamberControl WHERE Chamber = 'house' ORDER BY `Year`;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  DROP TABLE IF EXISTS FlipYears;
  CREATE TABLE FlipYears (`Year` INT PRIMARY KEY, Flipped BOOLEAN NOT NULL);

  OPEN cur;
  year_loop: LOOP
    FETCH cur INTO v_year, v_majority;
    IF done THEN
      LEAVE year_loop;
    END IF;
    IF v_prev_year = v_year - 1 THEN
      INSERT INTO FlipYears VALUES (v_year, v_majority <> v_prev_majority);
    END IF;
    SET v_prev_year = v_year;
    SET v_prev_majority = v_majority;
  END LOOP;
  CLOSE cur;

  SELECT IF(f.Flipped, 'Flip', 'No flip') AS HouseMajority,
         COUNT(DISTINCT f.`Year`) AS NumYears,
         ROUND(AVG(s.Price), 2) AS MeanSP500
  FROM FlipYears f
  JOIN SP500 s ON YEAR(s.`Date`) = f.`Year`
  GROUP BY f.Flipped;
END$$
DELIMITER ;
CALL HouseFlipSP500();

-- Q12
SELECT h.State_name, h.`Year`, ROUND(t.AvgYield, 3) AS AvgYield,
       ROUND(100 * h.Expenditure / h.GDP, 2) AS HealthPctGDP
FROM HealthGDP h
JOIN (SELECT YEAR(`Date`) AS `Year`, AVG(`Yield`) AS AvgYield
      FROM Treasury GROUP BY YEAR(`Date`)) t ON t.`Year` = h.`Year`
ORDER BY h.State_name, h.`Year`;

-- Q13
DROP PROCEDURE IF EXISTS TopIncomeStates;
DELIMITER $$
CREATE PROCEDURE TopIncomeStates()
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_year INT;
  DECLARE cur CURSOR FOR
    SELECT DISTINCT `year` FROM Economic_statistics
    WHERE perCapitaPersonalIncome IS NOT NULL ORDER BY `year`;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  DROP TABLE IF EXISTS TopStates;
  CREATE TABLE TopStates (
    `Year` INT, State_name VARCHAR(50), Income DECIMAL(12,3),
    PRIMARY KEY (`Year`, State_name));

  OPEN cur;
  year_loop: LOOP
    FETCH cur INTO v_year;
    IF done THEN
      LEAVE year_loop;
    END IF;
    INSERT INTO TopStates
      SELECT `year`, `state`, perCapitaPersonalIncome
      FROM Economic_statistics
      WHERE `year` = v_year AND perCapitaPersonalIncome IS NOT NULL
      ORDER BY perCapitaPersonalIncome DESC
      LIMIT 3;
  END LOOP;
  CLOSE cur;

  SELECT t.`Year`, t.State_name, t.Income, g.Name AS Governor, g.Party
  FROM TopStates t
  LEFT JOIN StateGov g ON g.State_name = t.State_name
    AND g.Start_Year <= t.`Year` AND (g.End_Year IS NULL OR g.End_Year > t.`Year`)
  ORDER BY t.`Year`, t.Income DESC;
END$$
DELIMITER ;
CALL TopIncomeStates();

-- Q14
SELECT l.Bioguide_id, l.Name,
       GROUP_CONCAT(DISTINCT h.Party ORDER BY h.Party SEPARATOR ', ') AS Parties,
       GROUP_CONCAT(DISTINCT h.Chamber ORDER BY h.Chamber SEPARATOR ', ') AS Chambers
FROM Legislators l
JOIN Has_legislator h ON h.Bioguide_id = l.Bioguide_id
GROUP BY l.Bioguide_id, l.Name
HAVING COUNT(DISTINCT h.Party) > 1
ORDER BY l.Name;

-- Q15
SELECT ROUND(AVG(c.FemalePer100k), 2) AS AvgFemaleRatePer100k
FROM CancerState c
WHERE c.`Year` >= 1990
  AND c.State_name IN (SELECT State_name FROM StateGov)
  AND c.State_name NOT IN (
    SELECT State_name FROM StateGov
    WHERE (End_Year IS NULL OR End_Year > 1990)
      AND COALESCE(Party, '') NOT LIKE 'Republican%');