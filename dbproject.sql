-- Create Database
CREATE DATABASE CyberIncidentDB;
USE CyberIncidentDB;

-- Users Table
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    department VARCHAR(50)
);

-- Analysts Table
CREATE TABLE Analysts (
    analyst_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    specialization VARCHAR(100)
);

-- Incident Types
CREATE TABLE Incident_Types (
    type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL
);

-- Incidents Table
CREATE TABLE Incidents (
    incident_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255),
    description TEXT,
    severity ENUM('Low','Medium','High','Critical'),
    status ENUM('Open','In Progress','Resolved') DEFAULT 'Open',
    user_id INT,
    type_id INT,
    reported_date DATE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (type_id) REFERENCES Incident_Types(type_id)
);

-- Assignments Table
CREATE TABLE Assignments (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    incident_id INT,
    analyst_id INT,
    assigned_date DATE,
    FOREIGN KEY (incident_id) REFERENCES Incidents(incident_id),
    FOREIGN KEY (analyst_id) REFERENCES Analysts(analyst_id)
);

-- Logs Table
CREATE TABLE Logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    incident_id INT,
    action VARCHAR(255),
    log_date DATE,
    FOREIGN KEY (incident_id) REFERENCES Incidents(incident_id)
);

-- Sample Data
INSERT INTO Users (name, email, department) VALUES
('Ali Khan', 'ali@gmail.com', 'IT'),
('Sara Ahmed', 'sara@gmail.com', 'HR');

INSERT INTO Analysts (name, specialization) VALUES
('Usman', 'Malware Analysis'),
('Hassan', 'Network Security');

INSERT INTO Incident_Types (type_name) VALUES
('Phishing'),
('Malware'),
('DDoS');

INSERT INTO Incidents (title, description, severity, user_id, type_id, reported_date)
VALUES
('Phishing Email', 'Suspicious email received', 'High', 1, 1, '2026-05-01'),
('Virus Detected', 'System infected', 'Critical', 2, 2, '2026-05-02');

INSERT INTO Assignments (incident_id, analyst_id, assigned_date)
VALUES
(1, 1, '2026-05-03'),
(2, 2, '2026-05-03');

INSERT INTO Logs (incident_id, action, log_date)
VALUES
(1, 'Incident Created', '2026-05-01'),
(2, 'Assigned to Analyst', '2026-05-03');


-- 1. JOIN (Incident + User + Type)
SELECT i.incident_id, i.title, u.name AS reported_by, t.type_name
FROM Incidents i
JOIN Users u ON i.user_id = u.user_id
JOIN Incident_Types t ON i.type_id = t.type_id;

-- 2. Aggregation (Count incidents by severity)
SELECT severity, COUNT(*) AS total
FROM Incidents
GROUP BY severity;

-- 3. Nested Query (Incidents not assigned)
SELECT title
FROM Incidents
WHERE incident_id NOT IN (
    SELECT incident_id FROM Assignments
);

-- 4. Analysts handling most incidents
SELECT a.name, COUNT(*) AS total_cases
FROM Assignments asg
JOIN Analysts a ON asg.analyst_id = a.analyst_id
GROUP BY a.name
ORDER BY total_cases DESC;

-- 5. View for reporting
CREATE VIEW Incident_Report AS
SELECT i.title, i.severity, i.status, u.name AS user_name
FROM Incidents i
JOIN Users u ON i.user_id = u.user_id;

SELECT * FROM Incident_Report;
