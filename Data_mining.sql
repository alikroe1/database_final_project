CREATE OR REPLACE VIEW StateFacts AS
SELECT e.`state` AS State_name, e.`year` AS `Year`, g.IsRep,
       e.perCapitaPersonalIncome >
         AVG(e.perCapitaPersonalIncome) OVER (PARTITION BY e.`year`) AS HighIncome,
       h.Expenditure / p.population >
         AVG(h.Expenditure / p.population) OVER (PARTITION BY e.`year`) AS HighHealth,
       c.RatePer100k >
         AVG(c.RatePer100k) OVER (PARTITION BY e.`year`) AS HighCancer
FROM Economic_statistics e
JOIN (SELECT s.State_name, y.`year` AS `Year`, MAX(s.Party LIKE 'Republican%') AS IsRep
      FROM (SELECT DISTINCT `year` FROM Economic_statistics) y
      JOIN StateGov s ON s.Start_Year <= y.`year`
        AND (s.End_Year IS NULL OR s.End_Year > y.`year`)
      WHERE s.Party LIKE 'Republican%' OR s.Party LIKE 'Democrat%'
      GROUP BY s.State_name, y.`year`
      HAVING MIN(s.Party LIKE 'Republican%') = MAX(s.Party LIKE 'Republican%')
     ) g ON g.State_name = e.`state` AND g.`Year` = e.`year`
JOIN state_health_expenditure h ON h.State_name = e.`state` AND h.`Year` = e.`year`
JOIN state_population p ON p.`state` = e.`state` AND p.`year` = e.`year`
JOIN CancerState c ON c.State_name = e.`state` AND c.`Year` = e.`year`
WHERE e.perCapitaPersonalIncome IS NOT NULL AND c.RatePer100k IS NOT NULL;

CREATE OR REPLACE VIEW StateItems AS
SELECT State_name, `Year`, 'gov' AS Attr,
       IF(IsRep, 'Republican governor', 'Democratic governor') AS Item FROM StateFacts
UNION ALL
SELECT State_name, `Year`, 'income',
       IF(HighIncome, 'High income', 'Low income') FROM StateFacts
UNION ALL
SELECT State_name, `Year`, 'health',
       IF(HighHealth, 'High health spending', 'Low health spending') FROM StateFacts
UNION ALL
SELECT State_name, `Year`, 'cancer',
       IF(HighCancer, 'High cancer rate', 'Low cancer rate') FROM StateFacts;

-- Mining 1: association rules (Antecedent => Consequent).
WITH Total AS (SELECT COUNT(*) AS n FROM StateFacts),
Single AS (SELECT Item, COUNT(*) AS cnt FROM StateItems GROUP BY Item),
Pairs AS (
  SELECT a.Item AS Antecedent, b.Item AS Consequent, COUNT(*) AS cnt
  FROM StateItems a
  JOIN StateItems b ON a.State_name = b.State_name AND a.`Year` = b.`Year`
    AND a.Attr <> b.Attr
  GROUP BY a.Item, b.Item
)
SELECT p.Antecedent, p.Consequent,
       ROUND(100 * p.cnt / t.n, 1) AS SupportPct,
       ROUND(100 * p.cnt / x.cnt, 1) AS ConfidencePct,
       ROUND((p.cnt / x.cnt) / (y.cnt / t.n), 2) AS Lift
FROM Pairs p
JOIN Single x ON x.Item = p.Antecedent
JOIN Single y ON y.Item = p.Consequent
CROSS JOIN Total t
WHERE p.cnt / t.n >= 0.10      -- minimum support
  AND p.cnt / x.cnt >= 0.55    -- minimum confidence
ORDER BY Lift DESC, SupportPct DESC;

-- Mining 2: sequence correlation. After the 10-year yield moves,
-- how often is the S&P 500 lower two trading days later?
WITH Daily AS (
  SELECT t.`Yield` - LAG(t.`Yield`) OVER (ORDER BY s.`Date`) AS YieldChange,
         s.Price,
         LEAD(s.Price, 2) OVER (ORDER BY s.`Date`) AS PriceLater
  FROM SP500 s
  JOIN Treasury t ON t.`Date` = s.`Date`
  WHERE t.`Yield` > 0
)
SELECT IF(YieldChange > 0, 'Yield up', 'Yield down') AS YieldMove,
       COUNT(*) AS Days,
       ROUND(100 * AVG(PriceLater < Price), 1) AS PctSP500Lower
FROM Daily
WHERE YieldChange <> 0 AND PriceLater IS NOT NULL
GROUP BY YieldMove WITH ROLLUP;
