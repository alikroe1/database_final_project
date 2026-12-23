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