USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'Academy')
BEGIN
    ALTER DATABASE Academy SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Academy;
END
GO

CREATE DATABASE Academy;
GO

USE Academy;
GO

CREATE TABLE Groups (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(10) NOT NULL UNIQUE CHECK (Name <> ''),
    Year INT NOT NULL CHECK (Year BETWEEN 1 AND 5),
    DepartmentId INT NOT NULL
);

CREATE TABLE Departments (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Building INT NOT NULL CHECK (Building BETWEEN 1 AND 5),
    Financing MONEY NOT NULL DEFAULT 0 CHECK (Financing >= 0),
    Name NVARCHAR(100) NOT NULL UNIQUE CHECK (Name <> ''),
    FacultyId INT NOT NULL,
    HeadId INT NULL
);

CREATE TABLE Faculties (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Financing MONEY NOT NULL DEFAULT 0 CHECK (Financing >= 0),
    Name NVARCHAR(100) NOT NULL UNIQUE CHECK (Name <> ''),
    Building INT NOT NULL CHECK (Building BETWEEN 1 AND 5),
    DeanId INT NULL
);

CREATE TABLE Teachers (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    IsProfessor BIT NOT NULL DEFAULT 0,
    Name NVARCHAR(MAX) NOT NULL CHECK (Name <> ''),
    Salary MONEY NOT NULL CHECK (Salary > 0),
    Surname NVARCHAR(MAX) NOT NULL CHECK (Surname <> '')
);

CREATE TABLE Curators (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(MAX) NULL CHECK (Name <> ''),
    Surname NVARCHAR(MAX) NULL CHECK (Surname <> ''),
    TeacherId INT NULL
);

CREATE TABLE GroupsCurators (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    CuratorId INT NOT NULL,
    GroupId INT NOT NULL
);

CREATE TABLE Subjects (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL UNIQUE CHECK (Name <> '')
);

CREATE TABLE Lectures (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Date DATE NULL CHECK (Date <= GETDATE()),
    LectureRoom NVARCHAR(MAX) NULL CHECK (LectureRoom <> ''),
    SubjectId INT NOT NULL,
    TeacherId INT NOT NULL
);

CREATE TABLE GroupsLectures (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    GroupId INT NOT NULL,
    LectureId INT NOT NULL
);

CREATE TABLE Students (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(MAX) NOT NULL CHECK (Name <> ''),
    Rating INT NOT NULL CHECK (Rating BETWEEN 0 AND 5),
    Surname NVARCHAR(MAX) NOT NULL CHECK (Surname <> '')
);

CREATE TABLE GroupsStudents (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    GroupId INT NOT NULL,
    StudentId INT NOT NULL
);

CREATE TABLE Assistants (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    TeacherId INT NOT NULL
);

CREATE TABLE Deans (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    TeacherId INT NOT NULL
);

CREATE TABLE Heads (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    TeacherId INT NOT NULL
);

CREATE TABLE LectureRooms (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Building INT NOT NULL CHECK (Building BETWEEN 1 AND 5),
    Name NVARCHAR(10) NOT NULL UNIQUE CHECK (Name <> '')
);

CREATE TABLE Schedules (
    Id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Class INT NOT NULL CHECK (Class BETWEEN 1 AND 8),
    DayOfWeek INT NOT NULL CHECK (DayOfWeek BETWEEN 1 AND 7),
    Week INT NOT NULL CHECK (Week BETWEEN 1 AND 52),
    LectureId INT NOT NULL,
    LectureRoomId INT NOT NULL
);
GO

ALTER TABLE Departments 
    ADD CONSTRAINT FK_Departments_Faculties FOREIGN KEY (FacultyId) REFERENCES Faculties(Id);
GO

ALTER TABLE Groups
    ADD CONSTRAINT FK_Groups_Departments FOREIGN KEY (DepartmentId) REFERENCES Departments(Id);
GO

ALTER TABLE GroupsCurators
    ADD CONSTRAINT FK_GroupsCurators_Curators FOREIGN KEY (CuratorId) REFERENCES Curators(Id), 
    CONSTRAINT FK_GroupsCurators_Groups FOREIGN KEY (GroupId) REFERENCES Groups(Id);
GO

ALTER TABLE Lectures
    ADD CONSTRAINT FK_Lectures_Subjects FOREIGN KEY (SubjectId) REFERENCES Subjects(Id), 
    CONSTRAINT FK_Lectures_Teachers FOREIGN KEY (TeacherId) REFERENCES Teachers(Id);
GO

ALTER TABLE GroupsLectures
    ADD CONSTRAINT FK_GroupsLectures_Groups FOREIGN KEY (GroupId) REFERENCES Groups(Id), 
    CONSTRAINT FK_GroupsLectures_Lectures FOREIGN KEY (LectureId) REFERENCES Lectures(Id);
GO

ALTER TABLE GroupsStudents 
    ADD CONSTRAINT FK_GroupsStudents_Groups FOREIGN KEY (GroupId) REFERENCES Groups(Id), 
    CONSTRAINT FK_GroupsStudents_Students FOREIGN KEY (StudentId) REFERENCES Students(Id);
GO

ALTER TABLE Assistants 
    ADD CONSTRAINT FK_Assistants_Teachers FOREIGN KEY (TeacherId) REFERENCES Teachers(Id);
GO

ALTER TABLE Deans 
    ADD CONSTRAINT FK_Deans_Teachers FOREIGN KEY (TeacherId) REFERENCES Teachers(Id);
GO

ALTER TABLE Heads 
    ADD CONSTRAINT FK_Heads_Teachers FOREIGN KEY (TeacherId) REFERENCES Teachers(Id);
GO

ALTER TABLE Curators 
    ADD CONSTRAINT FK_Curators_Teachers FOREIGN KEY (TeacherId) REFERENCES Teachers(Id);
GO

ALTER TABLE Faculties 
    ADD CONSTRAINT FK_Faculties_Deans FOREIGN KEY (DeanId) REFERENCES Deans(Id);
GO

ALTER TABLE Departments 
    ADD CONSTRAINT FK_Departments_Heads FOREIGN KEY (HeadId) REFERENCES Heads(Id);
GO

ALTER TABLE Schedules 
    ADD CONSTRAINT FK_Schedules_Lectures FOREIGN KEY (LectureId) REFERENCES Lectures(Id),
    CONSTRAINT FK_Schedules_LectureRooms FOREIGN KEY (LectureRoomId) REFERENCES LectureRooms(Id);
GO

INSERT INTO Teachers (IsProfessor, Name, Salary, Surname) VALUES 
(1, N'Edward', 4000, N'Hopper'),
(0, N'Alex', 3200, N'Carmack'),
(1, N'John', 4500, N'Smith'),
(0, N'Саманта', 2800, N'Адамс'),
(0, N'Олександр', 3000, N'Шевченко');

INSERT INTO Deans (TeacherId) VALUES (3);
INSERT INTO Heads (TeacherId) VALUES (1);
INSERT INTO Curators (TeacherId) VALUES (4);
INSERT INTO Assistants (TeacherId) VALUES (5);

INSERT INTO Faculties (Building, Financing, Name, DeanId) VALUES 
(1, 100000, N'Computer Science', 1),
(2, 80000, N'Software Engineering', 1);

INSERT INTO Departments (Building, Financing, Name, FacultyId, HeadId) VALUES 
(1, 150000, N'Software Development', 1, 1),
(2, 90000, N'Cybersecurity', 1, 1),
(3, 70000, N'Web Technologies', 2, 1);

INSERT INTO Groups (Name, Year, DepartmentId) VALUES 
(N'F505', 5, 1),
(N'P107', 2, 1),
(N'D221', 5, 2);

INSERT INTO GroupsCurators (CuratorId, GroupId) VALUES (1, 2);

INSERT INTO Subjects (Name) VALUES 
(N'Database Theory'),
(N'ООП'),
(N'Web Programming');

INSERT INTO LectureRooms (Building, Name) VALUES 
(1, N'А311'),
(1, N'А104'),
(2, N'А103'),
(3, N'201');

INSERT INTO Lectures (Date, LectureRoom, SubjectId, TeacherId) VALUES 
('2026-01-10', N'А311', 1, 1),
('2026-01-11', N'А103', 2, 2),
('2026-01-12', N'А104', 3, 5);

INSERT INTO GroupsLectures (GroupId, LectureId) VALUES 
(1, 2),
(1, 3),
(2, 1);

INSERT INTO Schedules (Class, DayOfWeek, Week, LectureId, LectureRoomId) VALUES 
(1, 1, 1, 1, 1),
(2, 3, 2, 2, 2),
(3, 5, 1, 3, 3);

INSERT INTO Students (Name, Rating, Surname) VALUES 
(N'Олексій', 4, N'Макаренко'),
(N'Марія', 5, N'Бондаренко');

INSERT INTO GroupsStudents (GroupId, StudentId) VALUES 
(1, 1),
(2, 2);
GO

SELECT DISTINCT LR.Name 
FROM LectureRooms LR
JOIN Schedules S ON LR.Id = S.LectureRoomId
JOIN Lectures L ON S.LectureId = L.Id
JOIN Teachers T ON L.TeacherId = T.Id
WHERE T.Name = N'Edward' AND T.Surname = N'Hopper';

SELECT DISTINCT T.Surname 
FROM Teachers T
JOIN Assistants A ON T.Id = A.TeacherId
JOIN Lectures L ON T.Id = L.TeacherId
JOIN GroupsLectures GL ON L.Id = GL.LectureId
JOIN Groups G ON GL.GroupId = G.Id
WHERE G.Name = N'F505';

SELECT DISTINCT Sub.Name 
FROM Subjects Sub
JOIN Lectures L ON Sub.Id = L.SubjectId
JOIN Teachers T ON L.TeacherId = T.Id
JOIN GroupsLectures GL ON L.Id = GL.LectureId
JOIN Groups G ON GL.GroupId = G.Id
WHERE T.Name = N'Alex' AND T.Surname = N'Carmack' AND G.Year = 5;

SELECT Surname FROM Teachers
WHERE Id NOT IN (
    SELECT L.TeacherId 
    FROM Lectures L 
    JOIN Schedules S ON L.Id = S.LectureId 
    WHERE S.DayOfWeek = 1
);

SELECT Name, Building 
FROM LectureRooms
WHERE Id NOT IN (
    SELECT LectureRoomId 
    FROM Schedules 
    WHERE DayOfWeek = 3 AND Week = 2 AND Class = 3
);

SELECT DISTINCT T.Name + N' ' + T.Surname AS FullName
FROM Teachers T
JOIN Lectures L ON T.Id = L.TeacherId
JOIN GroupsLectures GL ON L.Id = GL.LectureId
JOIN Groups G ON GL.GroupId = G.Id
JOIN Departments D ON G.DepartmentId = D.Id
JOIN Faculties F ON D.FacultyId = F.Id
WHERE F.Name = N'Computer Science'
  AND T.Id NOT IN (
      SELECT C.TeacherId 
      FROM Curators C
      JOIN GroupsCurators GC ON C.Id = GC.CuratorId
      JOIN Groups G2 ON GC.GroupId = G2.Id
      JOIN Departments D2 ON G2.DepartmentId = D2.Id
      WHERE D2.Name = N'Software Development'
  );

SELECT Building FROM Faculties
UNION
SELECT Building FROM Departments
UNION
SELECT Building FROM LectureRooms;

SELECT FullName 
FROM (
    SELECT T.Name + N' ' + T.Surname AS FullName, 1 AS Priority FROM Teachers T JOIN Deans D ON T.Id = D.TeacherId
    UNION ALL
    SELECT T.Name + N' ' + T.Surname, 2 FROM Teachers T JOIN Heads H ON T.Id = H.TeacherId
    UNION ALL
    SELECT T.Name + N' ' + T.Surname, 3 FROM Teachers T
    UNION ALL
    SELECT T.Name + N' ' + T.Surname, 4 FROM Teachers T JOIN Curators C ON T.Id = C.TeacherId
    UNION ALL
    SELECT T.Name + N' ' + T.Surname, 5 FROM Teachers T JOIN Assistants A ON T.Id = A.TeacherId
) AS SortedTeachers
ORDER BY Priority;

SELECT DISTINCT S.DayOfWeek
FROM Schedules S
JOIN LectureRooms LR ON S.LectureRoomId = LR.Id
WHERE LR.Name IN (N'А311', N'А104');
GO

CREATE VIEW v_TeachersStatus AS
SELECT 
    T.Name + N' ' + T.Surname AS FullName,
    CASE WHEN A.Id IS NOT NULL THEN 1 ELSE 0 END AS IsAssistant,
    CASE WHEN D.Id IS NOT NULL THEN 1 ELSE 0 END AS IsDean,
    CASE WHEN C.Id IS NOT NULL THEN 1 ELSE 0 END AS IsCurator,
    CASE WHEN H.Id IS NOT NULL THEN 1 ELSE 0 END AS IsHead
FROM Teachers T
LEFT JOIN Assistants A ON T.Id = A.TeacherId
LEFT JOIN Deans D ON T.Id = D.TeacherId
LEFT JOIN Curators C ON T.Id = C.TeacherId
LEFT JOIN Heads H ON T.Id = H.TeacherId;
GO

SELECT * FROM v_TeachersStatus;
GO

CREATE VIEW v_FacultiesDeans AS
SELECT 
    F.Name AS FacultyName,
    T.Name + N' ' + T.Surname AS DeanName
FROM Faculties F
JOIN Deans D ON F.DeanId = D.Id
JOIN Teachers T ON D.TeacherId = T.Id;
GO

SELECT * FROM v_FacultiesDeans;
GO

CREATE VIEW v_GroupsCurators AS
SELECT 
    G.Name AS GroupName,
    G.Year,
    T.Name + N' ' + T.Surname AS CuratorName
FROM Groups G
LEFT JOIN GroupsCurators GC ON G.Id = GC.GroupId
LEFT JOIN Curators C ON GC.CuratorId = C.Id
LEFT JOIN Teachers T ON C.TeacherId = T.Id;
GO

SELECT * FROM v_GroupsCurators;
GO