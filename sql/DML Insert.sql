USE nexussis_sql;
INSERT INTO Person (personID, firstName, lastName, email, phone, dateOfBirth, gender) VALUES
(1, 'Elena', 'Rostova', 'elena.rostova@nexussis.edu', '555-0101', '1984-04-12', 'Female'),
(2, 'Marcus', 'Vance', 'marcus.vance@nexussis.edu', '555-0102', '1979-09-23', 'Male'),
(3, 'Priya', 'Nair', 'priya.nair@nexussis.edu', '555-0103', '1988-11-05', 'Female'),
(4, 'Daniel', 'Kim', 'daniel.kim@nexussis.edu', '555-0104', '1986-01-27', 'Male'),
(5, 'Lucas', 'Meyer', 'lucas.meyer@student.nexussis.edu', '555-0201', '2010-02-14', 'Male'),
(6, 'Maya', 'Lin', 'maya.lin@student.nexussis.edu', '555-0202', '2010-07-19', 'Female'),
(7, 'Noah', 'Okafor', 'noah.okafor@student.nexussis.edu', '555-0203', '2009-12-01', 'Male'),
(8, 'Sofia', 'Alvarez', 'sofia.alvarez@student.nexussis.edu', '555-0204', '2009-05-30', 'Female'),
(9, 'Ethan', 'Brooks', 'ethan.brooks@student.nexussis.edu', '555-0205', '2009-03-08', 'Male'),
(10, 'Zara', 'Hassan', 'zara.hassan@student.nexussis.edu', '555-0206', '2009-08-21', 'Female'),
(11, 'Leo', 'Fontaine', 'leo.fontaine@student.nexussis.edu', '555-0207', '2009-11-11', 'Male'),
(12, 'Amara', 'Diallo', 'amara.diallo@student.nexussis.edu', '555-0208', '2010-06-02', 'Female'),
(13, 'Kenji', 'Sato', 'kenji.sato@student.nexussis.edu', '555-0209', '2010-09-15', 'Male'),
(14, 'Isla', 'Murray', 'isla.murray@student.nexussis.edu', '555-0210', '2010-12-24', 'Female'),
(15, 'Owen', 'Turner', 'owen.turner@student.nexussis.edu', '555-0211', '2010-05-11', 'Male'),
(16, 'Fatima', 'Noor', 'fatima.noor@student.nexussis.edu', '555-0212', '2010-08-22', 'Female'),
(17, 'Gabriel', 'Santos', 'gabriel.santos@student.nexussis.edu', '555-0213', '2009-04-17', 'Male'),
(18, 'Hana', 'Yoshida', 'hana.yoshida@student.nexussis.edu', '555-0214', '2009-09-09', 'Female'),
(19, 'Ibrahim', 'Khan', 'ibrahim.khan@student.nexussis.edu', '555-0215', '2009-12-30', 'Male'),
(20, 'Julia', 'Kowalski', 'julia.kowalski@student.nexussis.edu', '555-0216', '2009-06-25', 'Female');
INSERT INTO Teacher (teacherID, employeeNumber, hireDate, specialization) VALUES
(1, 'EMP-101', '2018-08-01', 'Mathematics & Statistics'),
(2, 'EMP-102', '2016-08-01', 'Computer Science & Databases'),
(3, 'EMP-103', '2020-08-01', 'Physics & Engineering'),
(4, 'EMP-104', '2022-08-01', 'English & Literature');
INSERT INTO Student (studentID, studentNumber, enrollmentDate, currentStatus) VALUES
(5, 'STU-2026-001', '2024-08-20', 'Active'), (6, 'STU-2026-002', '2024-08-20', 'Active'),
(7, 'STU-2026-003', '2023-08-22', 'Active'), (8, 'STU-2026-004', '2023-08-22', 'Active'),
(9, 'STU-2026-005', '2023-08-22', 'Active'), (10, 'STU-2026-006', '2023-08-22', 'Active'),
(11, 'STU-2026-007', '2023-08-22', 'Active'), (12, 'STU-2026-008', '2024-08-20', 'Active'),
(13, 'STU-2026-009', '2024-08-20', 'Active'), (14, 'STU-2026-010', '2024-08-20', 'Active'),
(15, 'STU-2026-011', '2024-08-20', 'Active'), (16, 'STU-2026-012', '2024-08-20', 'Active'),
(17, 'STU-2026-013', '2023-08-22', 'Active'), (18, 'STU-2026-014', '2023-08-22', 'Active'),
(19, 'STU-2026-015', '2023-08-22', 'Active'), (20, 'STU-2026-016', '2023-08-22', 'Active');
INSERT INTO AcademicYear (academicYearID, yearLabel, startDate, endDate, isCurrent) VALUES
(1, '2025-2026', '2025-08-18', '2026-06-12', FALSE),
(2, '2026-2027', '2026-08-17', '2027-06-11', TRUE),
(3, '2027-2028', '2027-08-16', '2028-06-09', FALSE);
INSERT INTO Term (termID, academicYearID, termNumber, termName, startDate, endDate) VALUES
(1, 1, 1, 'Term 1 2025', '2025-08-18', '2025-10-17'), (2, 1, 2, 'Term 2 2025', '2025-10-20', '2025-12-19'),
(3, 1, 3, 'Term 3 2026', '2026-01-12', '2026-03-13'), (4, 1, 4, 'Term 4 2026', '2026-03-16', '2026-06-12'),
(5, 2, 1, 'Term 1 2026', '2026-08-17', '2026-10-23'), (6, 2, 2, 'Term 2 2026', '2026-10-26', '2026-12-24'),
(7, 2, 3, 'Term 3 2027', '2027-01-11', '2027-03-19'), (8, 2, 4, 'Term 4 2027', '2027-03-22', '2027-06-11'),
(9, 3, 1, 'Term 1 2027', '2027-08-16', '2027-10-22'), (10, 3, 2, 'Term 2 2027', '2027-10-25', '2027-12-17'),
(11, 3, 3, 'Term 3 2028', '2028-01-10', '2028-03-17'), (12, 3, 4, 'Term 4 2028', '2028-03-20', '2028-06-09');
INSERT INTO AcademicCalendar (calendarID, academicYearID, termID, calendarDate, eventTitle, eventType, isSchoolDay) VALUES
(1, 1, 2, '2025-11-03', 'Instructional Day', 'Instruction', TRUE), (2, 1, 2, '2025-11-04', 'Instructional Day', 'Instruction', TRUE),
(3, 2, 5, '2026-09-01', 'Instructional Day', 'Instruction', TRUE), (4, 2, 5, '2026-10-12', 'Instructional Day', 'Instruction', TRUE),
(5, 2, 6, '2026-11-02', 'Instructional Day', 'Instruction', TRUE), (6, 2, 6, '2026-11-03', 'Instructional Day', 'Instruction', TRUE),
(7, 2, 6, '2026-11-04', 'Instructional Day', 'Instruction', TRUE), (8, 2, 6, '2026-11-05', 'Instructional Day', 'Instruction', TRUE),
(9, 2, 6, '2026-11-06', 'Instructional Day', 'Instruction', TRUE), (10, 2, 6, '2026-11-26', 'Thanksgiving Break', 'Holiday', FALSE),
(11, 2, 6, '2026-12-07', 'Instructional Day', 'Instruction', TRUE), (12, 2, 6, '2026-12-08', 'Instructional Day', 'Instruction', TRUE),
(13, 2, 6, '2026-12-18', 'Final Exams Begin', 'Exam', TRUE), (14, 2, 7, '2027-01-11', 'Spring Term Opens', 'Instruction', TRUE);
INSERT INTO Homeroom (homeroomID, academicYearID, homeroomTeacherID, gradeLevel, sectionName, maxCapacity) VALUES
(1, 2, 1, 10, '10-A', 30), (2, 2, 2, 11, '11-B', 28), (3, 2, 3, 10, '10-C', 25), (4, 1, 4, 9, '9-A', 30), (5, 1, 1, 10, '10-B', 30);
INSERT INTO StudentHomeroom (studentHomeroomID, studentID, homeroomID, startDate, endDate, assignmentStatus) VALUES
(1, 5, 4, '2025-08-18', '2026-06-12', 'Completed'), (2, 6, 4, '2025-08-18', '2026-06-12', 'Completed'),
(3, 7, 4, '2025-08-18', '2026-06-12', 'Completed'), (4, 8, 4, '2025-08-18', '2026-06-12', 'Completed'),
(5, 12, 4, '2025-08-18', '2026-06-12', 'Completed'), (6, 13, 4, '2025-08-18', '2026-06-12', 'Completed'),
(7, 14, 4, '2025-08-18', '2026-06-12', 'Completed'), (8, 15, 4, '2025-08-18', '2026-06-12', 'Completed'),
(9, 16, 4, '2025-08-18', '2026-06-12', 'Completed'), (10, 9, 5, '2025-08-18', '2026-06-12', 'Completed'),
(11, 10, 5, '2025-08-18', '2026-06-12', 'Completed'), (12, 11, 5, '2025-08-18', '2026-06-12', 'Completed'),
(13, 17, 5, '2025-08-18', '2026-06-12', 'Completed'), (14, 18, 5, '2025-08-18', '2026-06-12', 'Completed'),
(15, 19, 5, '2025-08-18', '2026-06-12', 'Completed'), (16, 20, 5, '2025-08-18', '2026-06-12', 'Completed'),
(17, 5, 1, '2026-08-17', NULL, 'Active'), (18, 6, 1, '2026-08-17', NULL, 'Active'),
(19, 7, 1, '2026-08-17', NULL, 'Active'), (20, 8, 1, '2026-08-17', NULL, 'Active'),
(21, 15, 1, '2026-08-17', NULL, 'Active'), (22, 16, 1, '2026-08-17', NULL, 'Active'),
(23, 9, 2, '2026-08-17', NULL, 'Active'), (24, 10, 2, '2026-08-17', NULL, 'Active'),
(25, 11, 2, '2026-08-17', NULL, 'Active'), (26, 17, 2, '2026-08-17', NULL, 'Active'),
(27, 18, 2, '2026-08-17', NULL, 'Active'), (28, 19, 2, '2026-08-17', NULL, 'Active'),
(29, 20, 2, '2026-08-17', NULL, 'Active'), (30, 12, 3, '2026-08-17', NULL, 'Active'),
(31, 13, 3, '2026-08-17', NULL, 'Active'), (32, 14, 1, '2026-08-17', '2026-09-30', 'Transferred'),
(33, 14, 3, '2026-10-01', NULL, 'Active');
INSERT INTO Subject (subjectID, subjectCode, subjectName, gradeLevel, creditHours) VALUES
(1, 'MATH-201', 'Algebra II & Trigonometry', 10, 4), (2, 'CS-301', 'Relational Databases & SQL', 11, 4),
(3, 'PHYS-305', 'AP Physics 1', 11, 4), (4, 'ENG-102', 'World Literature & Composition', 10, 3),
(5, 'ENG-091', 'Foundations of Literature', 9, 3), (6, 'MATH-101', 'Algebra I', 9, 4),
(7, 'HIST-201', 'World History', 11, 3), (8, 'BIO-101', 'Biology', 10, 4);
INSERT INTO ClassSubject (classSubjectID, homeroomID, subjectID, teacherID) VALUES
(1, 1, 1, 1), (2, 1, 4, 4), (3, 2, 2, 2), (4, 2, 3, 3), (5, 3, 1, 1),
(6, 3, 8, 3), (7, 4, 5, 4), (8, 4, 6, 1), (9, 5, 1, 1), (10, 5, 4, 4);
INSERT INTO Room (roomID, roomNumber, building, capacity, roomType) VALUES
(1, 'B-101', 'Science & Math Wing', 32, 'Classroom'), (2, 'C-204', 'Technology Center', 30, 'Computer Lab'),
(3, 'B-108', 'Science & Math Wing', 28, 'Physics Lab'), (4, 'L-105', 'Library Annex', 24, 'Seminar Room');
INSERT INTO Period (periodID, periodNumber, startTime, endTime) VALUES
(1, 1, '08:00:00', '08:50:00'), (2, 2, '09:00:00', '09:50:00'), (3, 3, '10:05:00', '10:55:00'),
(4, 4, '11:05:00', '11:55:00'), (5, 5, '13:00:00', '13:50:00'), (6, 6, '14:00:00', '14:50:00');
INSERT INTO Schedule (scheduleID, classSubjectID, termID, roomID, periodID, dayOfWeek) VALUES
(1, 1, 6, 1, 1, 1), (2, 3, 6, 2, 2, 1), (3, 4, 6, 3, 3, 1), (4, 2, 6, 4, 4, 1), (5, 5, 6, 1, 5, 1),
(6, 4, 6, 3, 1, 2), (7, 2, 6, 1, 2, 2), (8, 1, 6, 2, 3, 2), (9, 3, 6, 2, 4, 2), (10, 6, 6, 3, 5, 2),
(11, 2, 6, 4, 1, 3), (12, 6, 6, 3, 2, 3), (13, 5, 6, 1, 3, 3), (14, 3, 6, 2, 4, 3), (15, 4, 6, 3, 5, 3),
(16, 6, 6, 3, 1, 4), (17, 1, 6, 2, 2, 4), (18, 2, 6, 4, 3, 4), (19, 5, 6, 1, 4, 4), (20, 3, 6, 2, 5, 4),
(21, 5, 6, 1, 1, 5), (22, 4, 6, 3, 2, 5), (23, 3, 6, 2, 3, 5), (24, 2, 6, 4, 4, 5), (25, 6, 6, 3, 5, 5),
(26, 8, 2, 1, 1, 1), (27, 7, 2, 4, 2, 1), (28, 9, 2, 2, 3, 1), (29, 10, 2, 4, 1, 2), (30, 9, 2, 1, 2, 2), (31, 7, 2, 2, 3, 2);
INSERT INTO AttendanceStatus (attendanceStatusID, statusName) VALUES
(1, 'Present'), (2, 'Late'), (3, 'Excused Absence'), (4, 'Unexcused Absence');
INSERT INTO StudentRecord (studentRecordID, studentID, termID, academicStanding, homeroomRemarks) VALUES
(1, 5, 2, 'Good Standing', 'Solid first term in 9-A.'), (2, 6, 2, 'Honors', 'Strong start.'),
(3, 7, 2, 'Good Standing', 'Steady progress.'), (4, 8, 2, 'Academic Watch', 'Needed support in maths.'),
(5, 9, 2, 'Honors', 'Excellent work.'), (6, 10, 2, 'Good Standing', 'Consistent.'),
(7, 11, 2, 'Good Standing', 'Active in class.'), (8, 12, 2, 'Good Standing', 'Settled well.'),
(9, 13, 2, 'Honors', 'Very strong.'), (10, 14, 2, 'Good Standing', 'Good first term.'),
(11, 15, 2, 'Good Standing', 'Promising start.'), (12, 16, 2, 'Good Standing', 'Steady.'),
(13, 17, 2, 'Honors', 'Top performer.'), (14, 18, 2, 'Good Standing', 'Reliable.'),
(15, 19, 2, 'Academic Watch', 'Attendance concerns.'), (16, 20, 2, 'Good Standing', 'Doing well.'),
(17, 5, 5, 'Good Standing', 'Strong term 1.'), (18, 6, 5, 'Honors', 'Excellent term.'),
(19, 7, 5, 'Good Standing', 'Improving.'), (20, 8, 5, 'Good Standing', 'Recovered from watch.'),
(21, 9, 5, 'Honors', 'Outstanding.'), (22, 10, 5, 'Good Standing', 'Steady.'),
(23, 11, 5, 'Good Standing', 'Good term.'), (24, 12, 5, 'Good Standing', 'Solid.'),
(25, 13, 5, 'Honors', 'Very strong.'), (26, 14, 5, 'Good Standing', 'Adjusted after transfer.'),
(27, 15, 5, 'Good Standing', 'Good term.'), (28, 16, 5, 'Good Standing', 'Consistent.'),
(29, 17, 5, 'Honors', 'Leading the cohort.'), (30, 18, 5, 'Good Standing', 'Reliable.'),
(31, 19, 5, 'Academic Watch', 'Still needs support.'), (32, 20, 5, 'Good Standing', 'Doing well.'),
(33, 5, 6, 'Good Standing', 'Consistent analytical growth.'), (34, 6, 6, 'Honors', 'Exemplary participation.'),
(35, 7, 6, 'Honors', 'Strong lab collaboration.'), (36, 8, 6, 'Good Standing', 'Attendance improved.'),
(37, 9, 6, 'Honors', 'Outstanding schema design.'), (38, 10, 6, 'Good Standing', 'Steady performer.'),
(39, 11, 6, 'Good Standing', 'Active contributor.'), (40, 12, 6, 'Good Standing', 'Solid work.'),
(41, 13, 6, 'Honors', 'Very consistent.'), (42, 14, 6, 'Good Standing', 'Smooth transition to 10-C.'),
(43, 15, 6, 'Good Standing', 'Improving steadily.'), (44, 16, 6, 'Good Standing', 'Reliable.'),
(45, 17, 6, 'Honors', 'Top of cohort.'), (46, 18, 6, 'Good Standing', 'Strong written work.'),
(47, 19, 6, 'Academic Watch', 'Missing assignments.'), (48, 20, 6, 'Good Standing', 'Good term.');
INSERT INTO ClassRecord (classRecordID, studentRecordID, classSubjectID, teacherComment) VALUES
(1, 33, 1, 'Solid grasp of quadratics.'), (2, 33, 2, 'Thoughtful essays.'),
(3, 34, 1, 'Top scorer.'), (4, 34, 2, NULL),
(5, 35, 1, 'Improving proofs.'), (6, 35, 2, NULL),
(7, 36, 1, 'Needs factoring review.'), (8, 36, 2, NULL),
(9, 43, 1, NULL), (10, 43, 2, 'Good reading responses.'),
(11, 44, 1, NULL), (12, 44, 2, NULL),
(13, 37, 3, 'Normalized to 3NF cleanly.'), (14, 37, 4, 'Accurate kinematics.'),
(15, 38, 3, 'Well-structured JOINs.'), (16, 38, 4, NULL),
(17, 39, 3, NULL), (18, 39, 4, 'Strong lab technique.'),
(19, 45, 3, 'Excellent queries.'), (20, 45, 4, NULL),
(21, 46, 3, NULL), (22, 46, 4, 'Good problem solving.'),
(23, 47, 3, NULL), (24, 47, 4, NULL),
(25, 48, 3, 'Solid work.'), (26, 48, 4, NULL),
(27, 40, 5, 'Consistent homework.'), (28, 40, 6, 'Insightful lab notes.'),
(29, 41, 5, NULL), (30, 41, 6, 'Strong diagrams.'),
(31, 42, 5, 'Catching up well.'), (32, 42, 6, NULL),
(33, 1, 7, 'Good foundation.'), (34, 1, 8, NULL),
(35, 2, 7, NULL), (36, 2, 8, 'Strong algebra.'),
(37, 3, 7, 'Improving.'), (38, 3, 8, NULL),
(39, 4, 7, NULL), (40, 4, 8, 'Needed support.'),
(41, 8, 7, 'Settled in.'), (42, 8, 8, NULL),
(43, 9, 7, NULL), (44, 9, 8, 'Very strong.'),
(45, 10, 7, 'Good first year.'), (46, 10, 8, NULL),
(47, 11, 7, NULL), (48, 11, 8, 'Promising.'),
(49, 12, 7, 'Steady.'), (50, 12, 8, NULL),
(51, 5, 9, 'Excellent.'), (52, 5, 10, 'Great essays.'),
(53, 6, 9, NULL), (54, 6, 10, 'Strong.'),
(55, 7, 9, 'Good work.'), (56, 7, 10, NULL),
(57, 13, 9, NULL), (58, 13, 10, 'Solid.'),
(59, 14, 9, 'Reliable.'), (60, 14, 10, NULL),
(61, 15, 9, NULL), (62, 15, 10, 'Improving.'),
(63, 16, 9, 'Top performer.'), (64, 16, 10, NULL);
INSERT INTO Assessment (assessmentID, classSubjectID, termID, title, assessmentType, maxScore, weight, dueDate) VALUES
(1, 1, 6, 'Algebra II Midterm', 'Exam', 100.00, 40.00, '2026-11-20'),
(2, 1, 6, 'Quiz: Polynomials', 'Quiz', 20.00, 10.00, '2026-11-06'),
(3, 2, 6, 'Essay: Epic of Gilgamesh', 'Project', 100.00, 30.00, '2026-12-01'),
(4, 3, 6, 'SQL Normalization Lab', 'Project', 100.00, 50.00, '2026-11-25'),
(5, 4, 6, 'Physics Midterm', 'Exam', 100.00, 40.00, '2026-11-20'),
(6, 5, 6, 'Algebra II Midterm (10-C)', 'Exam', 100.00, 40.00, '2026-11-20'),
(7, 6, 6, 'Biology Lab Report', 'Lab', 50.00, 25.00, '2026-12-05'),
(8, 7, 2, 'Foundations Lit Essay', 'Project', 100.00, 40.00, '2025-11-14'),
(9, 8, 2, 'Algebra I Midterm', 'Exam', 100.00, 40.00, '2025-11-12'),
(10, 9, 2, 'Algebra II Midterm (2025)', 'Exam', 100.00, 40.00, '2025-11-12'),
(11, 10, 2, 'World Lit Essay (2025)', 'Project', 100.00, 30.00, '2025-11-20');
INSERT INTO Result (assessmentID, classRecordID, classSubjectID, score, submittedDate) VALUES
(8, 33, 7, 82.00, '2025-11-14'), (8, 35, 7, 75.00, '2025-11-14'), (8, 37, 7, 88.00, '2025-11-14'),
(8, 39, 7, 70.00, '2025-11-14'), (8, 41, 7, 79.00, '2025-11-14'), (8, 43, 7, 84.00, '2025-11-14'),
(8, 45, 7, 66.00, '2025-11-14'), (8, 47, 7, 91.00, '2025-11-14'), (8, 49, 7, 73.00, '2025-11-14'),
(9, 34, 8, 78.00, '2025-11-12'), (9, 36, 8, 85.00, '2025-11-12'), (9, 38, 8, 72.00, '2025-11-12'),
(9, 40, 8, 69.00, '2025-11-12'), (9, 42, 8, 80.00, '2025-11-12'), (9, 44, 8, 77.00, '2025-11-12'),
(9, 46, 8, 83.00, '2025-11-12'), (9, 48, 8, 74.00, '2025-11-12'), (9, 50, 8, 86.00, '2025-11-12'),
(10, 51, 9, 90.00, '2025-11-12'), (10, 53, 9, 82.00, '2025-11-12'), (10, 55, 9, 87.00, '2025-11-12'),
(10, 57, 9, 76.00, '2025-11-12'), (10, 59, 9, 84.00, '2025-11-12'), (10, 61, 9, 79.00, '2025-11-12'),
(10, 63, 9, 88.00, '2025-11-12'), (11, 52, 10, 85.00, '2025-11-20'), (11, 54, 10, 78.00, '2025-11-20'),
(11, 56, 10, 92.00, '2025-11-20'), (11, 58, 10, 80.00, '2025-11-20'), (11, 60, 10, 74.00, '2025-11-20'),
(11, 62, 10, 86.00, '2025-11-20'), (11, 64, 10, 81.00, '2025-11-20'), (1, 1, 1, 88.00, '2026-11-20'),
(1, 3, 1, 92.00, '2026-11-20'), (1, 5, 1, 76.00, '2026-11-20'), (1, 7, 1, 64.00, '2026-11-20'),
(1, 9, 1, 81.00, '2026-11-20'), (1, 11, 1, 70.00, '2026-11-20'), (2, 1, 1, 18.00, '2026-11-06'),
(2, 3, 1, 19.00, '2026-11-06'), (2, 5, 1, 15.00, '2026-11-06'), (2, 7, 1, 12.00, '2026-11-06'),
(2, 9, 1, 16.00, '2026-11-06'), (2, 11, 1, 14.00, '2026-11-06'), (3, 2, 2, 85.00, '2026-12-01'),
(3, 4, 2, 78.00, '2026-12-01'), (3, 10, 2, 90.00, '2026-12-01'), (4, 13, 3, 95.00, '2026-11-25'),
(4, 15, 3, 88.00, '2026-11-25'), (4, 17, 3, 91.00, '2026-11-25'), (4, 19, 3, 77.00, '2026-11-25'),
(4, 21, 3, 84.00, '2026-11-25'), (5, 14, 4, 72.00, '2026-11-20'), (5, 16, 4, 80.00, '2026-11-20'),
(5, 18, 4, 68.00, '2026-11-20'), (5, 20, 4, 75.00, '2026-11-20'), (5, 22, 4, 83.00, '2026-11-20'),
(5, 24, 4, 79.00, '2026-11-20'), (5, 26, 4, 88.00, '2026-11-20'), (6, 27, 5, 90.00, '2026-11-20'),
(6, 29, 5, 85.00, '2026-11-20'), (6, 31, 5, 78.00, '2026-11-20');
INSERT INTO Attendance (attendanceID, studentID, scheduleID, attendanceStatusID, calendarID, attendanceDate) VALUES
(1, 5, 1, 1, 5, '2026-11-02'), (2, 6, 1, 2, 5, '2026-11-02'), (3, 7, 1, 1, 5, '2026-11-02'),
(4, 8, 1, 4, 5, '2026-11-02'), (5, 15, 1, 1, 5, '2026-11-02'), (6, 16, 1, 1, 5, '2026-11-02'),
(7, 9, 2, 1, 5, '2026-11-02'), (8, 10, 2, 1, 5, '2026-11-02'), (9, 11, 2, 3, 5, '2026-11-02'),
(10, 17, 2, 1, 5, '2026-11-02'), (11, 5, 4, 1, 5, '2026-11-02'), (12, 6, 4, 1, 5, '2026-11-02'),
(13, 12, 13, 1, 7, '2026-11-04'), (14, 13, 13, 1, 7, '2026-11-04'), (15, 14, 13, 2, 7, '2026-11-04'),
(16, 9, 9, 1, 6, '2026-11-03'), (17, 10, 9, 1, 6, '2026-11-03'), (18, 18, 9, 1, 6, '2026-11-03'),
(19, 5, 1, 1, 11, '2026-12-07'), (20, 7, 1, 2, 11, '2026-12-07'), (21, 19, 2, 1, 11, '2026-12-07'),
(22, 20, 2, 1, 11, '2026-12-07');