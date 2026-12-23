-- Outdated

CREATE DATABASE IF NOT EXISTS econ_health_politics;
USE econ_health_politics;

CREATE TABLE States (
  State_name VARCHAR(40) NOT NULL,
  Abbreviation CHAR(2) NOT NULL,
  PRIMARY KEY (State_name),
  UNIQUE (Abbreviation)
);

CREATE TABLE `S&P500_Historical_Data` (
  `Date` DATE NOT NULL,
  Price DECIMAL(12,2) NOT NULL,
  `Open` DECIMAL(12,2),
  High DECIMAL(12,2),
  Low DECIMAL(12,2),
  Volume VARCHAR(20),
  `Change` DECIMAL(6,2),
  PRIMARY KEY (`Date`)
);

CREATE TABLE Treasury (
  `Date` DATE NOT NULL,
  `Yield` DECIMAL(6,3) NOT NULL,
  PRIMARY KEY (`Date`)
);

CREATE TABLE National_Health_Expenditure (
  `Year` INT NOT NULL,
  Expenditure DECIMAL(14,2) NOT NULL CHECK (Expenditure >= 0),
  PRIMARY KEY (`Year`)
);

CREATE TABLE Legislators_current (
  Bioguide_id VARCHAR(10) NOT NULL,
  Name VARCHAR(100) NOT NULL,
  District VARCHAR(5),
  Party VARCHAR(30) NOT NULL,
  Birthday DATE,
  Gender CHAR(1) CHECK (Gender IN ('M','F')),
  PRIMARY KEY (Bioguide_id)
);

CREATE TABLE Legislators_historical (
  Bioguide_id VARCHAR(10) NOT NULL,
  Name VARCHAR(100) NOT NULL,
  District VARCHAR(5),
  Party VARCHAR(30) NOT NULL,
  PRIMARY KEY (Bioguide_id)
);

CREATE TABLE Legislators (
  Bioguide_id VARCHAR(10) NOT NULL,
  Name VARCHAR(100) NOT NULL,
  District VARCHAR(5),
  Party VARCHAR(30) NOT NULL,
  Birthday DATE,
  Gender CHAR(1) CHECK (Gender IN ('M','F')),
  PRIMARY KEY (Bioguide_id)
);

CREATE TABLE President (
  PresID INT NOT NULL,
  Bioguide_id VARCHAR(10),
  Name VARCHAR(100) NOT NULL,
  Party VARCHAR(30) NOT NULL,
  Start_Year INT NOT NULL,
  End_Year INT NOT NULL,
  PRIMARY KEY (PresID),
  CHECK (End_Year > Start_Year)
);

CREATE TABLE Governor (
  Governor_id INT NOT NULL,
  Bioguide_id VARCHAR(10),
  Name VARCHAR(100) NOT NULL,
  Party VARCHAR(30) NOT NULL,
  School VARCHAR(150),
  Birth_State VARCHAR(40),
  Birthday DATE,
  Gender CHAR(1) CHECK (Gender IN ('M','F')),
  Ivy_Attendance BOOLEAN,
  Occupation VARCHAR(100),
  Race VARCHAR(50),
  PRIMARY KEY (Governor_id),
  FOREIGN KEY (Birth_State) REFERENCES States(State_name)
);

CREATE TABLE Cancer_incidence (
  Entry_num INT NOT NULL,
  `Year` INT NOT NULL,
  Incidence DECIMAL(10,2),
  Cancer_Type VARCHAR(80) NOT NULL,
  Race VARCHAR(50),
  Sex VARCHAR(10) NOT NULL,
  Age VARCHAR(20),
  Stage VARCHAR(30),
  Rural VARCHAR(20),
  PRIMARY KEY (Entry_num)
);

CREATE TABLE GDP (
  Entry_code INT NOT NULL,
  `Date` DATE NOT NULL,
  GDP DECIMAL(16,2) NOT NULL,
  PRIMARY KEY (Entry_code)
);

CREATE TABLE Div_Int_Rent (
  Entry_code INT NOT NULL,
  `Date` DATE NOT NULL,
  DIR DECIMAL(16,2) NOT NULL,
  PRIMARY KEY (Entry_code)
);

CREATE TABLE Borders (
  State_name VARCHAR(40) NOT NULL,
  Bordering_state_name VARCHAR(40) NOT NULL,
  PRIMARY KEY (State_name, Bordering_state_name),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Bordering_state_name) REFERENCES States(State_name),
  CHECK (State_name <> Bordering_state_name)
);

CREATE TABLE Has_Governor (
  State_name VARCHAR(40) NOT NULL,
  Governor_id INT NOT NULL,
  `Year` INT NOT NULL,
  PRIMARY KEY (State_name, `Year`),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Governor_id) REFERENCES Governor(Governor_id)
);

CREATE TABLE Has_Cancer_Incidence (
  State_name VARCHAR(40) NOT NULL,
  Entry_num INT NOT NULL,
  PRIMARY KEY (Entry_num),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Entry_num) REFERENCES Cancer_incidence(Entry_num)
);

CREATE TABLE Has_GDP (
  State_name VARCHAR(40) NOT NULL,
  Entry_code INT NOT NULL,
  PRIMARY KEY (Entry_code),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Entry_code) REFERENCES GDP(Entry_code)
);

CREATE TABLE Has_DIR (
  State_name VARCHAR(40) NOT NULL,
  Entry_code INT NOT NULL,
  PRIMARY KEY (Entry_code),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Entry_code) REFERENCES Div_Int_Rent(Entry_code)
);

CREATE TABLE Has_legislator (
  State_name VARCHAR(40) NOT NULL,
  Bioguide_id VARCHAR(10) NOT NULL,
  `Year` INT NOT NULL,
  Chamber ENUM('house','senate') NOT NULL,
  Party VARCHAR(30) NOT NULL,
  PRIMARY KEY (State_name, Bioguide_id, `Year`),
  FOREIGN KEY (State_name) REFERENCES States(State_name),
  FOREIGN KEY (Bioguide_id) REFERENCES Legislators(Bioguide_id)
);

CREATE TABLE State_Population (
  State_name VARCHAR(40) NOT NULL,
  `Year` INT NOT NULL,
  Population INT NOT NULL CHECK (Population > 0),
  PRIMARY KEY (State_name, `Year`),
  FOREIGN KEY (State_name) REFERENCES States(State_name)
);
