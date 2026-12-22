USE nexussis_sql;

UPDATE Result SET score = 71.00, submittedDate = '2026-11-23' WHERE assessmentID = 1 AND classRecordID = 7;

UPDATE Result SET score = LEAST(score + 2, (SELECT maxScore FROM Assessment WHERE assessmentID = 2)) WHERE assessmentID = 2;

UPDATE Attendance SET attendanceStatusID = 3 WHERE attendanceID = 4;
UPDATE Attendance SET attendanceStatusID = 1 WHERE attendanceID = 15;

UPDATE ClassRecord SET teacherComment = 'Two labs outstanding; catch-up plan agreed 08 Dec.' WHERE classRecordID = 23;
UPDATE ClassRecord SET teacherComment = 'Kinematics retest scheduled; attendance is the main blocker.' WHERE classRecordID = 24;
UPDATE ClassRecord SET teacherComment = 'Confident on quadratics, weak on polynomial division.' WHERE classRecordID = 9;
UPDATE StudentRecord SET academicStanding = 'Academic Watch', homeroomRemarks = 'Declining quiz scores; advisor meeting booked with parents.' WHERE studentRecordID = 43;
UPDATE StudentRecord SET academicStanding = 'Good Standing', homeroomRemarks = 'Standing corrected after grade appeal, Dec 2025.' WHERE studentRecordID = 4;

UPDATE Assessment SET dueDate = '2026-12-08', title = 'Essay: Epic of Gilgamesh (extended)' WHERE assessmentID = 3;

UPDATE Schedule SET roomID = 1 WHERE scheduleID = 8;
UPDATE Schedule SET periodID = 6 WHERE scheduleID = 3;

UPDATE Teacher SET specialization = 'Physics, Biology & Engineering' WHERE teacherID = 3;
UPDATE Person SET phone = '555-0299', email = 'lucas.meyer26@student.nexussis.edu' WHERE personID = 5;
UPDATE Room SET capacity = 28 WHERE roomID = 4;
UPDATE Homeroom SET maxCapacity = 26 WHERE homeroomID = 3;

START TRANSACTION;
UPDATE StudentHomeroom SET endDate = '2026-12-22', assignmentStatus = 'Transferred' WHERE studentID = 16 AND endDate IS NULL;
INSERT INTO StudentHomeroom (studentID, homeroomID, startDate, endDate, assignmentStatus) VALUES (16, 3, '2026-12-23', NULL, 'Active');
INSERT INTO ClassRecord (studentRecordID, classSubjectID, teacherComment) VALUES (44, 5, 'Transferred in from 10-A; baseline assessment pending.');
INSERT INTO ClassRecord (studentRecordID, classSubjectID, teacherComment) VALUES (44, 6, NULL);
COMMIT;