-- Outdated
CREATE VIEW National_GDP AS
SELECT YEAR(g.`Date`) AS `Year`, SUM(g.GDP) AS GDP
FROM GDP g
GROUP BY YEAR(g.`Date`);

CREATE VIEW Congress_composition AS
SELECT y.`Year`, t.chamber, COUNT(*) AS seats,
       100 * SUM(t.party LIKE 'Rep%') / COUNT(*) AS rep_pct,
       100 * SUM(t.party LIKE 'Dem%') / COUNT(*) AS dem_pct
FROM Year_dim y
JOIN Legislator_terms t ON t.start_year <= y.`Year` AND t.end_year > y.`Year`
GROUP BY y.`Year`, t.chamber;

CREATE VIEW President_year AS
SELECT y.`Year`, p.party
FROM Year_dim y
JOIN President_terms pt ON pt.start_year <= y.`Year` AND pt.end_year > y.`Year`
JOIN President p ON p.bioguide_id = pt.bioguide_id;

CREATE VIEW Governor_year AS
SELECT g.state_territory, y.`Year`, g.governor, g.party, g.ivy_attendance
FROM Governor g
JOIN Year_dim y ON y.`Year` >= g.first_year AND y.`Year` < g.first_year + g.years_in_office;

CREATE VIEW Gov_control AS
SELECT p.`Year`, p.party AS president_party,
       IF(h.rep_pct > 50, 'Republican', 'Democrat') AS house_majority,
       IF(s.rep_pct > 50, 'Republican', 'Democrat') AS senate_majority,
       IF(p.party LIKE 'Rep%', 'Republican', 'Democrat') = IF(h.rep_pct > 50, 'Republican', 'Democrat')
       AND IF(p.party LIKE 'Rep%', 'Republican', 'Democrat') = IF(s.rep_pct > 50, 'Republican', 'Democrat') AS unified
FROM President_year p
JOIN Congress_composition h ON h.`Year` = p.`Year` AND h.chamber = 'house'
JOIN Congress_composition s ON s.`Year` = p.`Year` AND s.chamber = 'senate';

CREATE VIEW SP500_annual AS
SELECT YEAR(`Date`) AS `Year`, AVG(Price) AS avg_price,
       MAX(High) AS year_high, MIN(Low) AS year_low
FROM `S&P500_Historical_Data`
GROUP BY YEAR(`Date`);

CREATE VIEW Treasury_annual AS
SELECT YEAR(`Date`) AS `Year`, AVG(`Yield`) AS avg_yield
FROM Treasury
GROUP BY YEAR(`Date`);