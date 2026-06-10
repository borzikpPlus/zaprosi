/* =====================================================================
   Домашнее задание: Подзапросы (БД «Hospital»)

   9 запросов с использованием подзапросов (в WHERE, в IN, скалярные,
   с агрегатами).

   Скрипт самодостаточный: создаёт схему БД «Hospital» (7 таблиц),
   наполняет данными и выполняет 9 запросов.

   Схема:
     Departments         — отделения
     Doctors             — врачи
     Wards               — палаты               (FK -> Departments)
     Examinations        — обследования
     DoctorsExaminations — кто/где/когда         (FK -> Doctors, Examinations, Wards)
     Sponsors            — спонсоры
     Donations           — пожертвования         (FK -> Departments, Sponsors)

   СУБД: Microsoft SQL Server (T-SQL)
   ===================================================================== */

-- 1. СОЗДАНИЕ БД И ТАБЛИЦ -----------------------------------------------

DROP DATABASE IF EXISTS HospitalDB;
GO
CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO

CREATE TABLE Departments (
    Id       INT IDENTITY(1,1) PRIMARY KEY,
    Building INT           NOT NULL CHECK (Building BETWEEN 1 AND 5),
    Name     NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Doctors (
    Id      INT IDENTITY(1,1) PRIMARY KEY,
    Name    NVARCHAR(50) NOT NULL,
    Surname NVARCHAR(50) NOT NULL,
    Salary  MONEY        NOT NULL CHECK (Salary > 0),
    Premium MONEY        NOT NULL DEFAULT 0 CHECK (Premium >= 0)
);

CREATE TABLE Wards (
    Id           INT IDENTITY(1,1) PRIMARY KEY,
    Name         NVARCHAR(20) NOT NULL UNIQUE,
    Places       INT          NOT NULL CHECK (Places >= 1),
    DepartmentId INT          NOT NULL REFERENCES Departments(Id)
);

CREATE TABLE Examinations (
    Id   INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE DoctorsExaminations (
    Id            INT IDENTITY(1,1) PRIMARY KEY,
    DoctorId      INT  NOT NULL REFERENCES Doctors(Id),
    ExaminationId INT  NOT NULL REFERENCES Examinations(Id),
    WardId        INT  NOT NULL REFERENCES Wards(Id),
    StartTime     TIME NOT NULL,
    EndTime       TIME NOT NULL CHECK (EndTime > StartTime)
);

CREATE TABLE Sponsors (
    Id   INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Donations (
    Id           INT IDENTITY(1,1) PRIMARY KEY,
    Amount       MONEY NOT NULL CHECK (Amount > 0),
    Date         DATE  NOT NULL CHECK (Date <= CAST(GETDATE() AS DATE)),
    DepartmentId INT   NOT NULL REFERENCES Departments(Id),
    SponsorId    INT   NOT NULL REFERENCES Sponsors(Id)
);
GO

-- 2. ЗАПОЛНЕНИЕ ДАННЫМИ -------------------------------------------------

INSERT INTO Departments (Building, Name) VALUES
    (1, N'Cardiology'),
    (1, N'Neurology'),
    (1, N'Microbiology'),
    (2, N'Gastroenterology'),
    (2, N'Oncology'),
    (2, N'Pediatrics'),
    (3, N'General Surgery'),
    (3, N'Therapy');

INSERT INTO Doctors (Name, Surname, Salary, Premium) VALUES
    (N'Thomas',  N'Gerada', 2000, 300),   -- ставка 2000, всего 2300
    (N'Anthony', N'Davis',  1800, 200),   -- всего 2000 (база для запроса 6)
    (N'Joshua',  N'Bell',   2100, 400),   -- всего 2500
    (N'Maria',   N'Lopez',  2500, 500),   -- всего 3000
    (N'John',    N'Smith',  1500, 100),   -- всего 1600
    (N'Emma',    N'Brown',  2200, 600);   -- всего 2800

INSERT INTO Wards (Name, Places, DepartmentId) VALUES
    (N'C1',  12, (SELECT Id FROM Departments WHERE Name=N'Cardiology')),
    (N'N1',  18, (SELECT Id FROM Departments WHERE Name=N'Neurology')),
    (N'M1',  10, (SELECT Id FROM Departments WHERE Name=N'Microbiology')),
    (N'M2',  20, (SELECT Id FROM Departments WHERE Name=N'Microbiology')),  -- ср. по Microbiology = 15
    (N'O1',  25, (SELECT Id FROM Departments WHERE Name=N'Oncology')),
    (N'G1',   8, (SELECT Id FROM Departments WHERE Name=N'Gastroenterology')),
    (N'GS1', 30, (SELECT Id FROM Departments WHERE Name=N'General Surgery')),
    (N'P1',  14, (SELECT Id FROM Departments WHERE Name=N'Pediatrics'));

INSERT INTO Examinations (Name) VALUES
    (N'Blood Test'),
    (N'X-Ray'),
    (N'MRI'),
    (N'Ultrasound'),
    (N'ECG');

INSERT INTO DoctorsExaminations (DoctorId, ExaminationId, WardId, StartTime, EndTime) VALUES
    ((SELECT Id FROM Doctors WHERE Surname=N'Bell'),   (SELECT Id FROM Examinations WHERE Name=N'MRI'),        (SELECT Id FROM Wards WHERE Name=N'M1'),  '09:00', '10:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Bell'),   (SELECT Id FROM Examinations WHERE Name=N'X-Ray'),      (SELECT Id FROM Wards WHERE Name=N'O1'),  '13:00', '14:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Gerada'), (SELECT Id FROM Examinations WHERE Name=N'Blood Test'), (SELECT Id FROM Wards WHERE Name=N'C1'),  '12:00', '13:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Davis'),  (SELECT Id FROM Examinations WHERE Name=N'ECG'),        (SELECT Id FROM Wards WHERE Name=N'N1'),  '14:00', '15:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Lopez'),  (SELECT Id FROM Examinations WHERE Name=N'Ultrasound'), (SELECT Id FROM Wards WHERE Name=N'GS1'), '10:00', '11:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Smith'),  (SELECT Id FROM Examinations WHERE Name=N'Blood Test'), (SELECT Id FROM Wards WHERE Name=N'P1'),  '16:00', '17:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Brown'),  (SELECT Id FROM Examinations WHERE Name=N'MRI'),        (SELECT Id FROM Wards WHERE Name=N'M2'),  '12:30', '14:30');

INSERT INTO Sponsors (Name) VALUES
    (N'Red Cross'),
    (N'HealthFund'),
    (N'CityBank'),
    (N'GreenLife');

INSERT INTO Donations (Amount, Date, DepartmentId, SponsorId) VALUES
    (5000, '2025-01-15', (SELECT Id FROM Departments WHERE Name=N'Neurology'),        (SELECT Id FROM Sponsors WHERE Name=N'Red Cross')),
    (3000, '2025-02-20', (SELECT Id FROM Departments WHERE Name=N'Oncology'),         (SELECT Id FROM Sponsors WHERE Name=N'HealthFund')),
    (1000, '2025-03-10', (SELECT Id FROM Departments WHERE Name=N'Cardiology'),       (SELECT Id FROM Sponsors WHERE Name=N'CityBank')),
    (2000, '2025-04-05', (SELECT Id FROM Departments WHERE Name=N'Microbiology'),     (SELECT Id FROM Sponsors WHERE Name=N'CityBank')),
    (4000, '2025-05-12', (SELECT Id FROM Departments WHERE Name=N'Gastroenterology'), (SELECT Id FROM Sponsors WHERE Name=N'GreenLife')),
    ( 500, '2025-06-01', (SELECT Id FROM Departments WHERE Name=N'Cardiology'),       (SELECT Id FROM Sponsors WHERE Name=N'Red Cross'));
GO

/* =====================================================================
   3. ЗАПРОСЫ С ПОДЗАПРОСАМИ
   ===================================================================== */

-- 1. Названия отделений в том же корпусе, что и «Cardiology»
SELECT Name
FROM Departments
WHERE Building = (SELECT Building FROM Departments WHERE Name = N'Cardiology')
  AND Name <> N'Cardiology';

-- 2. Названия отделений в тех же корпусах, что «Gastroenterology» и «General Surgery»
SELECT Name
FROM Departments
WHERE Building IN (SELECT Building FROM Departments
                   WHERE Name IN (N'Gastroenterology', N'General Surgery'))
  AND Name NOT IN (N'Gastroenterology', N'General Surgery');

-- 3. Отделение, которое получило меньше всего пожертвований
SELECT Name
FROM Departments
WHERE Id = (SELECT TOP 1 DepartmentId
            FROM Donations
            GROUP BY DepartmentId
            ORDER BY SUM(Amount) ASC);

-- 4. Фамилии врачей, ставка которых больше, чем у «Thomas Gerada»
SELECT Surname
FROM Doctors
WHERE Salary > (SELECT Salary FROM Doctors
                WHERE Name = N'Thomas' AND Surname = N'Gerada');

-- 5. Палаты, вместимость которых больше средней вместимости в «Microbiology»
SELECT Name
FROM Wards
WHERE Places > (SELECT AVG(Places)
                FROM Wards
                WHERE DepartmentId = (SELECT Id FROM Departments WHERE Name = N'Microbiology'));

-- 6. Полные имена врачей, чья зарплата (ставка+надбавка) превышает
--    зарплату «Anthony Davis» более чем на 100
SELECT Name + N' ' + Surname AS FullName
FROM Doctors
WHERE (Salary + Premium) > (SELECT Salary + Premium FROM Doctors
                            WHERE Name = N'Anthony' AND Surname = N'Davis') + 100;

-- 7. Отделения, в которых проводит обследования врач «Joshua Bell»
SELECT Name
FROM Departments
WHERE Id IN (SELECT DepartmentId
             FROM Wards
             WHERE Id IN (SELECT WardId
                          FROM DoctorsExaminations
                          WHERE DoctorId = (SELECT Id FROM Doctors
                                            WHERE Name = N'Joshua' AND Surname = N'Bell')));

-- 8. Спонсоры, которые не делали пожертвования «Neurology» и «Oncology»
SELECT Name
FROM Sponsors
WHERE Id NOT IN (SELECT SponsorId
                 FROM Donations
                 WHERE DepartmentId IN (SELECT Id FROM Departments
                                        WHERE Name IN (N'Neurology', N'Oncology')));

-- 9. Фамилии врачей, проводящих обследования в период с 12:00 до 15:00
SELECT Surname
FROM Doctors
WHERE Id IN (SELECT DoctorId
             FROM DoctorsExaminations
             WHERE StartTime >= '12:00' AND EndTime <= '15:00');
GO
