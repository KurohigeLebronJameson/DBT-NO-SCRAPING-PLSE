USE nexussis_sql;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DELETE FROM Attendance WHERE attendanceID = 20;
DELETE FROM Attendance WHERE scheduleID = 9 AND attendanceDate = '2026-11-03';
DELETE FROM Assessment WHERE assessmentID = 7;

START TRANSACTION;
DELETE FROM Result WHERE assessmentID = 2;
DELETE FROM Assessment WHERE assessmentID = 2;
COMMIT;

SELECT calendarID, calendarDate, termID AS termBefore FROM AcademicCalendar WHERE calendarID = 14;
DELETE FROM Term WHERE termID = 7;
SELECT calendarID, calendarDate, termID AS termAfter FROM AcademicCalendar WHERE calendarID = 14;

INSERT INTO Person (firstName, lastName, email, dateOfBirth, gender) VALUES ('Temp', 'Contractor', 'temp.contractor@nexussis.edu', '1990-01-01', 'Other');
SET @pid = LAST_INSERT_ID();
INSERT INTO Teacher (teacherID, employeeNumber, hireDate, specialization) VALUES (@pid, 'EMP-999', '2026-12-01', 'Cover Staff');
SELECT COUNT(*) AS teacherRowsBefore FROM Teacher WHERE teacherID = @pid;
DELETE FROM Person WHERE personID = @pid;
SELECT COUNT(*) AS teacherRowsAfter FROM Teacher WHERE teacherID = @pid;