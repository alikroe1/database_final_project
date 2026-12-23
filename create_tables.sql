CREATE TABLE IF NOT EXISTS States (
  State_name VARCHAR(40) PRIMARY KEY,
  Abbreviation CHAR(2) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS Legislators (
  Bioguide_id VARCHAR(10) PRIMARY KEY,
  Name VARCHAR(100) NOT NULL,
  Birthday DATE,
  Gender CHAR(1) CHECK (Gender IN ('M','F'))
);
CREATE TABLE IF NOT EXISTS Has_legislator (
  Bioguide_id VARCHAR(10) NOT NULL,
  `Year` INT NOT NULL,
  Chamber ENUM('house','senate') NOT NULL,
  State_name VARCHAR(40) NOT NULL,
  District VARCHAR(5),
  Party VARCHAR(30) NOT NULL,
  PRIMARY KEY (Bioguide_id, `Year`, Chamber),
  FOREIGN KEY (Bioguide_id) REFERENCES Legislators(Bioguide_id),
  FOREIGN KEY (State_name) REFERENCES States(State_name)
);
CREATE TABLE IF NOT EXISTS SP500 (
  `Date` DATE PRIMARY KEY,
  Price DECIMAL(12,2) NOT NULL,
  `Open` DECIMAL(12,2),
  High DECIMAL(12,2),
  Low DECIMAL(12,2),
  Volume VARCHAR(20),
  `Change` DECIMAL(6,2)
);
CREATE TABLE IF NOT EXISTS Governor (
  Governor_ID INT NOT NULL,
  Name VARCHAR(100) NOT NULL,
  State CHAR(2) NOT NULL,
  Party VARCHAR(60),
  Start_Year INT NOT NULL,
  End_Year INT,
  PRIMARY KEY (Governor_ID, Start_Year)
);

CREATE TABLE IF NOT EXISTS President (
  PresID INT NOT NULL,
  Name VARCHAR(100) NOT NULL,
  Party VARCHAR(60),
  Start_Year INT NOT NULL,
  End_Year INT,
  PRIMARY KEY (PresID, Start_Year)
);

CREATE TABLE IF NOT EXISTS Borders (
  State_name VARCHAR(30) NOT NULL,
  Bordering_state_name VARCHAR(30) NOT NULL,
  PRIMARY KEY (State_name, Bordering_state_name)
);

CREATE TABLE IF NOT EXISTS Treasury (
  `Date` DATE PRIMARY KEY,
  `Yield` DECIMAL(6,3) NOT NULL
);

CREATE TABLE IF NOT EXISTS Economic_statistics (
  `state` VARCHAR(50) NOT NULL,
  `year` SMALLINT NOT NULL,
  `realGDP` DECIMAL(15,3),
  `realPersonalIncome` DECIMAL(15,3),
  `realPCE` DECIMAL(15,3),
  `GDP` DECIMAL(15,3),
  `personalIncome` DECIMAL(15,3),
  `disposablePersonalIncome` DECIMAL(15,3),
  `personalConsumption` DECIMAL(15,3),
  `realPerCapitaPersonalIncome` DECIMAL(12,3),
  `realPerCapitaPCE` DECIMAL(12,3),
  `perCapitaPersonalIncome` DECIMAL(12,3),
  `perCapitaDisposablePersonalIncome` DECIMAL(12,3),
  `perCapitaPCE` DECIMAL(12,3),
  `regionalPriceParity` DECIMAL(7,3),
  `regionalPriceDeflator` DECIMAL(7,3),
  `totalEmployment` INT,
  PRIMARY KEY (`state`, `year`)
);

CREATE TABLE IF NOT EXISTS state_population (
  `state` VARCHAR(50) NOT NULL,
  `year` SMALLINT NOT NULL,
  `population` INT,
  PRIMARY KEY (`state`, `year`)
);

CREATE TABLE IF NOT EXISTS state_health_expenditure (
  `State_name` VARCHAR(50) NOT NULL,
  `Year` SMALLINT NOT NULL,
  `Expenditure` INT NOT NULL,
  PRIMARY KEY (`State_name`, `Year`)
);

CREATE TABLE IF NOT EXISTS cancer_incidence (
  `State_name` VARCHAR(50) NOT NULL,
  `Year` SMALLINT NOT NULL,
  `Sex` VARCHAR(10) NOT NULL,
  `Race` VARCHAR(100) NOT NULL,
  `Cases` INT,
  PRIMARY KEY (`State_name`, `Year`, `Sex`, `Race`)
);