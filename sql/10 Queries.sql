USE nexussis_sql;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- fixed reference date inside Term 6, so results are identical on any run date
SET @today  := '2026-12-07';
SET @termID := (SELECT termID FROM Term WHERE @today BETWEEN startDate AND endDate ORDER BY startDate LIMIT 1);
SET @yearID := (SELECT academicYearID FROM Term WHERE termID = @termID);

-- 1. Student placement history
SELECT CONCAT(p.firstName,' ',p.lastName) AS studentName, stu.studentNumber, ay.yearLabel, h.gradeLevel, h.sectionName,
       CONCAT(tp.firstName,' ',tp.lastName) AS homeroomAdvisor, sh.startDate, sh.endDate, sh.assignmentStatus,
       DATEDIFF(COALESCE(sh.endDate, @today), sh.startDate) + 1 AS daysInPlacement,
       CASE WHEN sh.endDate IS NULL THEN 'Current' ELSE 'Historical' END AS placementState
FROM StudentHomeroom sh
JOIN Student stu ON stu.studentID = sh.studentID
JOIN Person p ON p.personID = stu.studentID
JOIN Homeroom h ON h.homeroomID = sh.homeroomID
JOIN AcademicYear ay ON ay.academicYearID = h.academicYearID
JOIN Person tp ON tp.personID = h.homeroomTeacherID
WHERE stu.studentNumber = 'STU-2026-001'
ORDER BY ay.startDate DESC, sh.startDate;

-- 2. Students with more than one placement in a year
WITH multi AS (
    SELECT sh.studentID, h.academicYearID, COUNT(*) AS placementsThatYear
    FROM StudentHomeroom sh JOIN Homeroom h ON h.homeroomID = sh.homeroomID
    GROUP BY sh.studentID, h.academicYearID HAVING COUNT(*) > 1)
SELECT CONCAT(p.firstName,' ',p.lastName) AS studentName, stu.studentNumber, ay.yearLabel, h.sectionName,
       sh.startDate, sh.endDate, sh.assignmentStatus, m.placementsThatYear,
       DATEDIFF(COALESCE(sh.endDate, @today), sh.startDate) + 1 AS daysInPlacement
FROM multi m
JOIN StudentHomeroom sh ON sh.studentID = m.studentID
JOIN Homeroom h ON h.homeroomID = sh.homeroomID AND h.academicYearID = m.academicYearID
JOIN Student stu ON stu.studentID = sh.studentID
JOIN Person p ON p.personID = sh.studentID
JOIN AcademicYear ay ON ay.academicYearID = h.academicYearID
ORDER BY ay.startDate, studentName, sh.startDate;

-- 3. Weighted gradebook with letter grade and class rank
WITH gb AS (
    SELECT cr.classRecordID, sr.studentID, h.sectionName AS homeroom, sub.subjectCode, sub.subjectName,
           COUNT(a.assessmentID) AS totalAssessments, COUNT(r.score) AS gradedCount, SUM(a.weight) AS totalWeight,
           SUM(CASE WHEN r.score IS NOT NULL THEN a.weight ELSE 0 END) AS gradedWeight,
           SUM(CASE WHEN r.score IS NOT NULL THEN r.score / a.maxScore * a.weight ELSE 0 END) AS earnedWeight
    FROM ClassRecord cr
    JOIN StudentRecord sr ON sr.studentRecordID = cr.studentRecordID
    JOIN ClassSubject cs ON cs.classSubjectID = cr.classSubjectID
    JOIN Homeroom h ON h.homeroomID = cs.homeroomID
    JOIN Subject sub ON sub.subjectID = cs.subjectID
    LEFT JOIN Assessment a ON a.classSubjectID = cs.classSubjectID AND a.termID = sr.termID
    LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
    WHERE sr.termID = @termID
    GROUP BY cr.classRecordID, sr.studentID, h.sectionName, sub.subjectCode, sub.subjectName),
calc AS (SELECT gb.*, ROUND(earnedWeight / NULLIF(gradedWeight,0) * 100, 2) AS currentAverage,
         ROUND(earnedWeight / NULLIF(totalWeight,0) * 100, 2) AS projectedIfMissingZero FROM gb)
SELECT CONCAT(p.firstName,' ',p.lastName) AS studentName, stu.studentNumber, c.homeroom, c.subjectCode, c.subjectName,
       c.gradedCount, c.totalAssessments, c.currentAverage, c.projectedIfMissingZero,
       CASE WHEN c.gradedCount = 0 THEN 'No graded work' WHEN c.gradedCount < c.totalAssessments THEN 'Provisional' ELSE 'Complete' END AS gradeStatus,
       CASE WHEN c.currentAverage >= 90 THEN 'A' WHEN c.currentAverage >= 80 THEN 'B' WHEN c.currentAverage >= 70 THEN 'C'
            WHEN c.currentAverage >= 60 THEN 'D' WHEN c.currentAverage IS NULL THEN 'N/A' ELSE 'F' END AS letterGrade,
       RANK() OVER (PARTITION BY c.homeroom, c.subjectCode ORDER BY c.currentAverage DESC) AS rankInClass
FROM calc c
JOIN Student stu ON stu.studentID = c.studentID
JOIN Person p ON p.personID = c.studentID
ORDER BY c.homeroom, c.subjectCode, rankInClass;

-- 4. Weekly timetable pivot for a homeroom
WITH tt AS (
    SELECT sch.dayOfWeek, sch.periodID, sub.subjectCode, r.roomNumber
    FROM Schedule sch
    JOIN ClassSubject cs ON cs.classSubjectID = sch.classSubjectID
    JOIN Subject sub ON sub.subjectID = cs.subjectID
    JOIN Room r ON r.roomID = sch.roomID
    WHERE sch.termID = @termID
      AND cs.homeroomID = (SELECT h.homeroomID FROM Homeroom h WHERE h.sectionName = '10-A' AND h.academicYearID = @yearID))
SELECT per.periodNumber,
       CONCAT(TIME_FORMAT(per.startTime,'%H:%i'),'-',TIME_FORMAT(per.endTime,'%H:%i')) AS timeSlot,
       MAX(CASE WHEN tt.dayOfWeek = 1 THEN CONCAT(tt.subjectCode,' (',tt.roomNumber,')') END) AS monday,
       MAX(CASE WHEN tt.dayOfWeek = 2 THEN CONCAT(tt.subjectCode,' (',tt.roomNumber,')') END) AS tuesday,
       MAX(CASE WHEN tt.dayOfWeek = 3 THEN CONCAT(tt.subjectCode,' (',tt.roomNumber,')') END) AS wednesday,
       MAX(CASE WHEN tt.dayOfWeek = 4 THEN CONCAT(tt.subjectCode,' (',tt.roomNumber,')') END) AS thursday,
       MAX(CASE WHEN tt.dayOfWeek = 5 THEN CONCAT(tt.subjectCode,' (',tt.roomNumber,')') END) AS friday
FROM Period per LEFT JOIN tt ON tt.periodID = per.periodID
GROUP BY per.periodID, per.periodNumber, per.startTime, per.endTime
ORDER BY per.periodNumber;

-- 5. Attendance summary per student
SELECT stu.studentNumber, CONCAT(p.firstName,' ',p.lastName) AS studentName, h.sectionName AS homeroom,
       SUM(CASE WHEN ast.statusName = 'Present' THEN 1 ELSE 0 END) AS presentCount,
       SUM(CASE WHEN ast.statusName = 'Late' THEN 1 ELSE 0 END) AS lateCount,
       SUM(CASE WHEN ast.statusName = 'Excused Absence' THEN 1 ELSE 0 END) AS excusedCount,
       SUM(CASE WHEN ast.statusName = 'Unexcused Absence' THEN 1 ELSE 0 END) AS unexcusedCount,
       COUNT(a.attendanceID) AS sessionsLogged,
       ROUND(SUM(CASE WHEN ast.statusName IN ('Present','Late') THEN 1 ELSE 0 END) / NULLIF(COUNT(a.attendanceID),0) * 100, 1) AS attendancePct
FROM Student stu
JOIN Person p ON p.personID = stu.studentID
LEFT JOIN Attendance a ON a.studentID = stu.studentID
     AND a.attendanceDate BETWEEN (SELECT startDate FROM Term WHERE termID = @termID) AND (SELECT endDate FROM Term WHERE termID = @termID)
LEFT JOIN AttendanceStatus ast ON ast.attendanceStatusID = a.attendanceStatusID
LEFT JOIN StudentHomeroom sh ON sh.studentID = stu.studentID AND sh.endDate IS NULL
LEFT JOIN Homeroom h ON h.homeroomID = sh.homeroomID
GROUP BY stu.studentID, stu.studentNumber, p.firstName, p.lastName, h.sectionName
ORDER BY attendancePct ASC, unexcusedCount DESC, studentName;

-- 6. Outstanding / ungraded work
WITH expected AS (
    SELECT sh.studentID, cs.classSubjectID, cs.homeroomID, t.termID
    FROM StudentHomeroom sh
    JOIN Homeroom h ON h.homeroomID = sh.homeroomID
    JOIN Term t ON t.academicYearID = h.academicYearID
    JOIN ClassSubject cs ON cs.homeroomID = h.homeroomID
    WHERE t.termID = @termID
      AND sh.startDate <= t.endDate AND (sh.endDate IS NULL OR sh.endDate >= t.startDate))
SELECT CONCAT(p.firstName,' ',p.lastName) AS studentName, h.sectionName AS homeroom, sub.subjectCode,
       a.title AS assessment, a.dueDate,
       CASE WHEN a.dueDate < @today THEN 'OVERDUE' ELSE 'Upcoming' END AS dueState,
       CASE WHEN cr.classRecordID IS NULL THEN 'No class record' ELSE 'Not yet graded' END AS reason
FROM expected e
JOIN Person p ON p.personID = e.studentID
JOIN Homeroom h ON h.homeroomID = e.homeroomID
JOIN ClassSubject cs ON cs.classSubjectID = e.classSubjectID
JOIN Subject sub ON sub.subjectID = cs.subjectID
JOIN Assessment a ON a.classSubjectID = e.classSubjectID AND a.termID = e.termID
LEFT JOIN StudentRecord sr ON sr.studentID = e.studentID AND sr.termID = e.termID
LEFT JOIN ClassRecord cr ON cr.studentRecordID = sr.studentRecordID AND cr.classSubjectID = e.classSubjectID
LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
WHERE r.score IS NULL
ORDER BY dueState, a.dueDate, homeroom, studentName;

-- 7. Homeroom capacity
SELECT h.gradeLevel, h.sectionName, CONCAT(p.firstName,' ',p.lastName) AS advisor,
       COUNT(stu.studentID) AS activeStudents, h.maxCapacity,
       h.maxCapacity - COUNT(stu.studentID) AS seatsRemaining,
       CONCAT(ROUND(COUNT(stu.studentID) / h.maxCapacity * 100, 1), '%') AS fillRate,
       CASE WHEN COUNT(stu.studentID) > h.maxCapacity THEN 'OVER CAPACITY' ELSE 'OK' END AS capacityStatus
FROM Homeroom h
JOIN Person p ON p.personID = h.homeroomTeacherID
LEFT JOIN StudentHomeroom sh ON sh.homeroomID = h.homeroomID AND sh.endDate IS NULL AND sh.assignmentStatus = 'Active'
LEFT JOIN Student stu ON stu.studentID = sh.studentID AND stu.currentStatus = 'Active'
WHERE h.academicYearID = @yearID
GROUP BY h.homeroomID, h.gradeLevel, h.sectionName, p.firstName, p.lastName, h.maxCapacity
ORDER BY h.gradeLevel, h.sectionName;

-- 8. Students on Academic Watch with outstanding assessments
SELECT CONCAT(p.firstName,' ',p.lastName) AS studentName, stu.studentNumber, h.sectionName AS homeroom,
       sr.academicStanding, sr.homeroomRemarks, sub.subjectCode,
       COALESCE(cr.teacherComment, '(no comment recorded)') AS teacherComment,
       (SELECT COUNT(*) FROM Assessment a LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
        WHERE a.classSubjectID = cs.classSubjectID AND a.termID = sr.termID AND r.score IS NULL) AS outstandingAssessments
FROM StudentRecord sr
JOIN Student stu ON stu.studentID = sr.studentID
JOIN Person p ON p.personID = sr.studentID
LEFT JOIN ClassRecord cr ON cr.studentRecordID = sr.studentRecordID
LEFT JOIN ClassSubject cs ON cs.classSubjectID = cr.classSubjectID
LEFT JOIN Subject sub ON sub.subjectID = cs.subjectID
LEFT JOIN Homeroom h ON h.homeroomID = cs.homeroomID
WHERE sr.academicStanding = 'Academic Watch' AND sr.termID = @termID
ORDER BY homeroom, studentName, sub.subjectCode;

-- 9. At-risk dashboard
WITH att AS (
    SELECT a.studentID, COUNT(*) AS logged,
           SUM(CASE WHEN ast.statusName IN ('Present','Late') THEN 1 ELSE 0 END) AS attended
    FROM Attendance a JOIN AttendanceStatus ast ON ast.attendanceStatusID = a.attendanceStatusID
    WHERE a.attendanceDate BETWEEN (SELECT startDate FROM Term WHERE termID = @termID) AND (SELECT endDate FROM Term WHERE termID = @termID)
    GROUP BY a.studentID),
grd AS (
    SELECT sr.studentID, ROUND(AVG(r.score / a.maxScore * 100), 1) AS avgScorePct,
           SUM(CASE WHEN r.score IS NULL THEN 1 ELSE 0 END) AS missingWork
    FROM StudentRecord sr
    JOIN ClassRecord cr ON cr.studentRecordID = sr.studentRecordID
    JOIN Assessment a ON a.classSubjectID = cr.classSubjectID AND a.termID = sr.termID
    LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
    WHERE sr.termID = @termID
    GROUP BY sr.studentID)
SELECT CONCAT(p.firstName,' ',p.lastName) AS studentName, stu.studentNumber, h.sectionName AS homeroom, sr.academicStanding,
       ROUND(att.attended / NULLIF(att.logged,0) * 100, 1) AS attendancePct, grd.avgScorePct, grd.missingWork,
       CASE WHEN att.logged IS NULL OR grd.avgScorePct IS NULL THEN 'Insufficient data'
            WHEN att.attended / att.logged < 0.80 AND grd.avgScorePct < 75 THEN 'High'
            WHEN att.attended / att.logged < 0.90 OR grd.avgScorePct < 75 OR grd.missingWork > 0 THEN 'Medium'
            ELSE 'Low' END AS riskLevel
FROM StudentRecord sr
JOIN Student stu ON stu.studentID = sr.studentID
JOIN Person p ON p.personID = sr.studentID
LEFT JOIN att ON att.studentID = sr.studentID
LEFT JOIN grd ON grd.studentID = sr.studentID
LEFT JOIN StudentHomeroom sh ON sh.studentID = sr.studentID AND sh.endDate IS NULL
LEFT JOIN Homeroom h ON h.homeroomID = sh.homeroomID
WHERE sr.termID = @termID
ORDER BY FIELD(riskLevel,'High','Medium','Low','Insufficient data'), attendancePct ASC;

-- 10. Daily attendance register
SET @sessionDate := @today;
SET @homeroom := '10-A';
SELECT vs.periodNumber, TIME_FORMAT(vs.startTime,'%H:%i') AS startTime, vs.subjectCode, vs.roomNumber,
       CONCAT(p.firstName,' ',p.lastName) AS studentName, stu.studentNumber,
       COALESCE(ast.statusName, 'NOT MARKED') AS attendanceStatus
FROM v_ClassSessions vs
JOIN StudentHomeroom sh ON sh.homeroomID = vs.homeroomID AND sh.startDate <= vs.calendarDate
     AND (sh.endDate IS NULL OR sh.endDate >= vs.calendarDate)
JOIN Student stu ON stu.studentID = sh.studentID
JOIN Person p ON p.personID = stu.studentID
LEFT JOIN Attendance a ON a.studentID = sh.studentID AND a.scheduleID = vs.scheduleID AND a.attendanceDate = vs.calendarDate
LEFT JOIN AttendanceStatus ast ON ast.attendanceStatusID = a.attendanceStatusID
WHERE vs.calendarDate = @sessionDate AND vs.sectionName = @homeroom
ORDER BY vs.periodNumber, studentName;