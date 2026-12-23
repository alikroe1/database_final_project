CREATE TABLE IF NOT EXISTS States (
  State_name   VARCHAR(50) PRIMARY KEY,
  Abbreviation CHAR(2) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Legislators (
  Bioguide_id VARCHAR(10) PRIMARY KEY,
  Name        VARCHAR(100) NOT NULL,
  Birthday    DATE,
  Gender      CHAR(1) CHECK (Gender IN ('M','F'))
);

CREATE TABLE IF NOT EXISTS Has_legislator (
  Bioguide_id VARCHAR(10) NOT NULL,
  `Year`      SMALLINT NOT NULL CHECK (`Year` BETWEEN 1789 AND 2100),
  Chamber     VARCHAR(6) NOT NULL CHECK (Chamber IN ('house','senate')),
  State_name  VARCHAR(50) NOT NULL,
  District    VARCHAR(5),
  Party       VARCHAR(30) NOT NULL,
  PRIMARY KEY (Bioguide_id, `Year`, Chamber),
  FOREIGN KEY (Bioguide_id) REFERENCES Legislators(Bioguide_id),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  CHECK ((Chamber = 'senate' AND District IS NULL)
      OR (Chamber = 'house' AND District IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS Borders (
  State_name           VARCHAR(50) NOT NULL,
  Bordering_state_name VARCHAR(50) NOT NULL,
  PRIMARY KEY (State_name, Bordering_state_name),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Bordering_state_name) REFERENCES States(State_name),
  CHECK (State_name <> Bordering_state_name)
);

CREATE TABLE IF NOT EXISTS Governor (
  Governor_ID INT NOT NULL,
  Name        VARCHAR(100) NOT NULL,
  State       CHAR(2) NOT NULL,
  Party       VARCHAR(60),
  Start_Year  SMALLINT NOT NULL CHECK (Start_Year BETWEEN 1775 AND 2100),
  End_Year    SMALLINT,
  PRIMARY KEY (Governor_ID, Start_Year),
  FOREIGN KEY (State) REFERENCES States(Abbreviation),
  CHECK (End_Year IS NULL OR End_Year >= Start_Year)
);

CREATE TABLE IF NOT EXISTS President (
  PresID     INT NOT NULL,
  Name       VARCHAR(100) NOT NULL,
  Party      VARCHAR(60),
  Start_Year SMALLINT NOT NULL CHECK (Start_Year BETWEEN 1789 AND 2100),
  End_Year   SMALLINT,
  PRIMARY KEY (PresID, Start_Year),
  CHECK (End_Year IS NULL OR End_Year >= Start_Year)
);

CREATE TABLE IF NOT EXISTS SP500 (
  `Date`   DATE PRIMARY KEY,
  Price    DECIMAL(12,2) NOT NULL CHECK (Price > 0),
  `Open`   DECIMAL(12,2) CHECK (`Open` > 0),
  High     DECIMAL(12,2) CHECK (High > 0),
  Low      DECIMAL(12,2) CHECK (Low > 0),
  Volume   BIGINT CHECK (Volume >= 0),
  `Change` DECIMAL(6,2) CHECK (`Change` >= -100),  -- percent
  CHECK (High >= Low)
);

CREATE TABLE IF NOT EXISTS Treasury (
  `Date`  DATE PRIMARY KEY,
  `Yield` DECIMAL(6,3) NOT NULL CHECK (`Yield` BETWEEN -5 AND 30)
);

CREATE TABLE IF NOT EXISTS Economic_statistics (
  `state` VARCHAR(50) NOT NULL,
  `year`  SMALLINT NOT NULL CHECK (`year` BETWEEN 1900 AND 2100),
  realGDP                           DECIMAL(15,3) CHECK (realGDP >= 0),
  realPersonalIncome                DECIMAL(15,3) CHECK (realPersonalIncome >= 0),
  realPCE                           DECIMAL(15,3) CHECK (realPCE >= 0),
  GDP                               DECIMAL(15,3) CHECK (GDP >= 0),
  personalIncome                    DECIMAL(15,3) CHECK (personalIncome >= 0),
  disposablePersonalIncome          DECIMAL(15,3) CHECK (disposablePersonalIncome >= 0),
  personalConsumption               DECIMAL(15,3) CHECK (personalConsumption >= 0),
  realPerCapitaPersonalIncome       DECIMAL(12,3) CHECK (realPerCapitaPersonalIncome >= 0),
  realPerCapitaPCE                  DECIMAL(12,3) CHECK (realPerCapitaPCE >= 0),
  perCapitaPersonalIncome           DECIMAL(12,3) CHECK (perCapitaPersonalIncome >= 0),
  perCapitaDisposablePersonalIncome DECIMAL(12,3) CHECK (perCapitaDisposablePersonalIncome >= 0),
  perCapitaPCE                      DECIMAL(12,3) CHECK (perCapitaPCE >= 0),
  regionalPriceParity               DECIMAL(7,3) CHECK (regionalPriceParity > 0),
  regionalPriceDeflator             DECIMAL(7,3) CHECK (regionalPriceDeflator > 0),
  totalEmployment                   INT CHECK (totalEmployment >= 0),
  PRIMARY KEY (`state`, `year`),
  FOREIGN KEY (`state`) REFERENCES States(State_name)
);

CREATE TABLE IF NOT EXISTS state_population (
  `state`    VARCHAR(50) NOT NULL,
  `year`     SMALLINT NOT NULL CHECK (`year` BETWEEN 1789 AND 2100),
  population INT NOT NULL CHECK (population > 0),
  PRIMARY KEY (`state`, `year`),
  FOREIGN KEY (`state`) REFERENCES States(State_name)
);

CREATE TABLE IF NOT EXISTS state_health_expenditure (
  State_name  VARCHAR(50) NOT NULL,
  `Year`      SMALLINT NOT NULL CHECK (`Year` BETWEEN 1900 AND 2100),
  Expenditure INT NOT NULL CHECK (Expenditure >= 0),
  PRIMARY KEY (State_name, `Year`),
  FOREIGN KEY (State_name) REFERENCES States(State_name)
);

CREATE TABLE IF NOT EXISTS cancer_incidence (
  State_name VARCHAR(50) NOT NULL,
  `Year`     SMALLINT NOT NULL CHECK (`Year` BETWEEN 1900 AND 2100),
  Sex        VARCHAR(10) NOT NULL CHECK (Sex IN ('Male','Female')),
  Race       VARCHAR(100) NOT NULL,
  Cases      INT CHECK (Cases >= 0),  -- NULL if suppressed
  PRIMARY KEY (State_name, `Year`, Sex, Race),
  FOREIGN KEY (State_name) REFERENCES States(State_name)
);