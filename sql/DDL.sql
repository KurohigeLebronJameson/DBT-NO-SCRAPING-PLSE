CREATE DATABASE IF NOT EXISTS nexussis_sql CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nexussis_sql;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
DROP VIEW IF EXISTS v_ClassFinalGrades, v_CurrentAcademicYear, v_CurrentTerm, v_ClassSessions;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS Result, Assessment, ClassRecord, StudentRecord, Attendance,
AttendanceStatus, Schedule, Period, Room, StudentHomeroom, ClassSubject,
Subject, Homeroom, AcademicCalendar, Term, AcademicYear, Teacher, Student, Person;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE Person (
personID INT AUTO_INCREMENT PRIMARY KEY,
firstName VARCHAR(100) NOT NULL,
lastName VARCHAR(100) NOT NULL,
email VARCHAR(255) NULL,
phone VARCHAR(30) NULL,
dateOfBirth DATE NOT NULL,
gender VARCHAR(20) NULL,
CONSTRAINT UQ_person_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE Student (
studentID INT PRIMARY KEY,
studentNumber VARCHAR(30) NOT NULL,
enrollmentDate DATE NOT NULL,
currentStatus VARCHAR(20) NOT NULL DEFAULT 'Active',
CONSTRAINT UQ_student_number UNIQUE (studentNumber),
CONSTRAINT FK_student_person FOREIGN KEY (studentID) REFERENCES Person(personID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Teacher (
teacherID INT PRIMARY KEY,
employeeNumber VARCHAR(30) NOT NULL,
hireDate DATE NOT NULL,
specialization VARCHAR(100) NOT NULL,
CONSTRAINT UQ_teacher_employee UNIQUE (employeeNumber),
CONSTRAINT FK_teacher_person FOREIGN KEY (teacherID) REFERENCES Person(personID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE AcademicYear (
academicYearID INT AUTO_INCREMENT PRIMARY KEY,
yearLabel VARCHAR(20) NOT NULL,
startDate DATE NOT NULL,
endDate DATE NOT NULL,
isCurrent BOOLEAN NOT NULL DEFAULT FALSE,
CONSTRAINT UQ_year_label UNIQUE (yearLabel),
CONSTRAINT CK_year_dates CHECK (endDate > startDate)
) ENGINE=InnoDB;

CREATE TABLE Term (
termID INT AUTO_INCREMENT PRIMARY KEY,
academicYearID INT NOT NULL,
termNumber INT NOT NULL,
termName VARCHAR(50) NOT NULL,
startDate DATE NOT NULL,
endDate DATE NOT NULL,
CONSTRAINT UQ_year_termnumber UNIQUE (academicYearID, termNumber),
CONSTRAINT FK_term_year FOREIGN KEY (academicYearID) REFERENCES AcademicYear(academicYearID) ON DELETE RESTRICT,
CONSTRAINT CK_term_number CHECK (termNumber BETWEEN 1 AND 4),
CONSTRAINT CK_term_dates CHECK (endDate > startDate)
) ENGINE=InnoDB;

CREATE TABLE AcademicCalendar (
calendarID INT AUTO_INCREMENT PRIMARY KEY,
academicYearID INT NOT NULL,
termID INT NULL,
calendarDate DATE NOT NULL,
eventTitle VARCHAR(100) NULL,
eventType VARCHAR(30) NOT NULL DEFAULT 'School Day',
isSchoolDay BOOLEAN NOT NULL DEFAULT TRUE,
CONSTRAINT UQ_calendar_date UNIQUE (calendarDate),
CONSTRAINT FK_calendar_year FOREIGN KEY (academicYearID) REFERENCES AcademicYear(academicYearID) ON DELETE RESTRICT,
CONSTRAINT FK_calendar_term FOREIGN KEY (termID) REFERENCES Term(termID) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Homeroom (
homeroomID INT AUTO_INCREMENT PRIMARY KEY,
academicYearID INT NOT NULL,
homeroomTeacherID INT NOT NULL,
gradeLevel INT NOT NULL,
sectionName VARCHAR(20) NOT NULL,
maxCapacity INT NOT NULL DEFAULT 30,
CONSTRAINT UQ_year_grade_section UNIQUE (academicYearID, gradeLevel, sectionName),
CONSTRAINT UQ_year_teacher UNIQUE (academicYearID, homeroomTeacherID),
CONSTRAINT FK_homeroom_year FOREIGN KEY (academicYearID) REFERENCES AcademicYear(academicYearID) ON DELETE RESTRICT,
CONSTRAINT FK_homeroom_teacher FOREIGN KEY (homeroomTeacherID) REFERENCES Teacher(teacherID) ON DELETE RESTRICT,
CONSTRAINT CK_homeroom_capacity CHECK (maxCapacity > 0)
) ENGINE=InnoDB;

CREATE TABLE StudentHomeroom (
studentHomeroomID INT AUTO_INCREMENT PRIMARY KEY,
studentID INT NOT NULL,
homeroomID INT NOT NULL,
startDate DATE NOT NULL,
endDate DATE NULL,
assignmentStatus VARCHAR(20) NOT NULL DEFAULT 'Active',
CONSTRAINT UQ_sh_placement UNIQUE (studentID, homeroomID, startDate),
CONSTRAINT FK_sh_student FOREIGN KEY (studentID) REFERENCES Student(studentID) ON DELETE RESTRICT,
CONSTRAINT FK_sh_homeroom FOREIGN KEY (homeroomID) REFERENCES Homeroom(homeroomID) ON DELETE RESTRICT,
CONSTRAINT CK_sh_dates CHECK (endDate IS NULL OR endDate >= startDate)
) ENGINE=InnoDB;

CREATE TABLE Subject (
subjectID INT AUTO_INCREMENT PRIMARY KEY,
subjectCode VARCHAR(20) NOT NULL,
subjectName VARCHAR(100) NOT NULL,
gradeLevel INT NOT NULL,
creditHours INT NOT NULL DEFAULT 4,
CONSTRAINT UQ_subject_code UNIQUE (subjectCode)
) ENGINE=InnoDB;

CREATE TABLE ClassSubject (
classSubjectID INT AUTO_INCREMENT PRIMARY KEY,
homeroomID INT NOT NULL,
subjectID INT NOT NULL,
teacherID INT NOT NULL,
CONSTRAINT UQ_homeroom_subject UNIQUE (homeroomID, subjectID),
CONSTRAINT FK_cs_homeroom FOREIGN KEY (homeroomID) REFERENCES Homeroom(homeroomID) ON DELETE RESTRICT,
CONSTRAINT FK_cs_subject FOREIGN KEY (subjectID) REFERENCES Subject(subjectID) ON DELETE RESTRICT,
CONSTRAINT FK_cs_teacher FOREIGN KEY (teacherID) REFERENCES Teacher(teacherID) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Room (
roomID INT AUTO_INCREMENT PRIMARY KEY,
roomNumber VARCHAR(20) NOT NULL,
building VARCHAR(50) NOT NULL,
capacity INT NOT NULL,
roomType VARCHAR(30) NOT NULL,
CONSTRAINT UQ_room_building_number UNIQUE (building, roomNumber)
) ENGINE=InnoDB;

CREATE TABLE Period (
periodID INT AUTO_INCREMENT PRIMARY KEY,
periodNumber INT NOT NULL,
startTime TIME NOT NULL,
endTime TIME NOT NULL,
CONSTRAINT UQ_period_number UNIQUE (periodNumber),
CONSTRAINT CK_period_times CHECK (endTime > startTime)
) ENGINE=InnoDB;

CREATE TABLE Schedule (
scheduleID INT AUTO_INCREMENT PRIMARY KEY,
classSubjectID INT NOT NULL,
termID INT NOT NULL,
roomID INT NOT NULL,
periodID INT NOT NULL,
dayOfWeek INT NOT NULL,
CONSTRAINT UQ_term_room_day_period UNIQUE (termID, roomID, dayOfWeek, periodID),
CONSTRAINT FK_sch_classsubject FOREIGN KEY (classSubjectID) REFERENCES ClassSubject(classSubjectID) ON DELETE RESTRICT,
CONSTRAINT FK_sch_term FOREIGN KEY (termID) REFERENCES Term(termID) ON DELETE RESTRICT,
CONSTRAINT FK_sch_room FOREIGN KEY (roomID) REFERENCES Room(roomID) ON DELETE RESTRICT,
CONSTRAINT FK_sch_period FOREIGN KEY (periodID) REFERENCES Period(periodID) ON DELETE RESTRICT,
CONSTRAINT CK_sch_day CHECK (dayOfWeek BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE INDEX idx_schedule_term_day_period ON Schedule(termID, dayOfWeek, periodID);
CREATE INDEX idx_classsubject_teacher ON ClassSubject(classSubjectID, teacherID);

CREATE TABLE AttendanceStatus (
attendanceStatusID INT AUTO_INCREMENT PRIMARY KEY,
statusName VARCHAR(30) NOT NULL,
CONSTRAINT UQ_status_name UNIQUE (statusName)
) ENGINE=InnoDB;

CREATE TABLE Attendance (
attendanceID INT AUTO_INCREMENT PRIMARY KEY,
studentID INT NOT NULL,
scheduleID INT NOT NULL,
attendanceStatusID INT NOT NULL,
calendarID INT NOT NULL,
attendanceDate DATE NOT NULL,
CONSTRAINT UQ_student_schedule_date UNIQUE (studentID, scheduleID, attendanceDate),
CONSTRAINT FK_att_student FOREIGN KEY (studentID) REFERENCES Student(studentID) ON DELETE RESTRICT,
CONSTRAINT FK_att_schedule FOREIGN KEY (scheduleID) REFERENCES Schedule(scheduleID) ON DELETE RESTRICT,
CONSTRAINT FK_att_status FOREIGN KEY (attendanceStatusID) REFERENCES AttendanceStatus(attendanceStatusID) ON DELETE RESTRICT,
CONSTRAINT FK_att_calendar FOREIGN KEY (calendarID) REFERENCES AcademicCalendar(calendarID) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE StudentRecord (
studentRecordID INT AUTO_INCREMENT PRIMARY KEY,
studentID INT NOT NULL,
termID INT NOT NULL,
academicStanding VARCHAR(30) NOT NULL DEFAULT 'Good Standing',
homeroomRemarks VARCHAR(500) NULL,
CONSTRAINT UQ_student_term UNIQUE (studentID, termID),
CONSTRAINT FK_sr_student FOREIGN KEY (studentID) REFERENCES Student(studentID) ON DELETE RESTRICT,
CONSTRAINT FK_sr_term FOREIGN KEY (termID) REFERENCES Term(termID) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE ClassRecord (
classRecordID INT AUTO_INCREMENT PRIMARY KEY,
studentRecordID INT NOT NULL,
classSubjectID INT NOT NULL,
teacherComment VARCHAR(500) NULL,
CONSTRAINT UQ_record_classsubject UNIQUE (studentRecordID, classSubjectID),
CONSTRAINT UQ_cr_classsubject UNIQUE (classRecordID, classSubjectID),
CONSTRAINT FK_cr_studentrecord FOREIGN KEY (studentRecordID) REFERENCES StudentRecord(studentRecordID) ON DELETE RESTRICT,
CONSTRAINT FK_cr_classsubject FOREIGN KEY (classSubjectID) REFERENCES ClassSubject(classSubjectID) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Assessment (
assessmentID INT AUTO_INCREMENT PRIMARY KEY,
classSubjectID INT NOT NULL,
termID INT NOT NULL,
title VARCHAR(100) NOT NULL,
assessmentType VARCHAR(30) NOT NULL,
maxScore DECIMAL(5,2) NOT NULL,
weight DECIMAL(5,2) NOT NULL,
dueDate DATE NOT NULL,
CONSTRAINT UQ_assessment_title UNIQUE (classSubjectID, termID, title),
CONSTRAINT UQ_ass_classsubject UNIQUE (assessmentID, classSubjectID),
CONSTRAINT FK_ass_classsubject FOREIGN KEY (classSubjectID) REFERENCES ClassSubject(classSubjectID) ON DELETE RESTRICT,
CONSTRAINT FK_ass_term FOREIGN KEY (termID) REFERENCES Term(termID) ON DELETE RESTRICT,
CONSTRAINT CK_ass_maxscore CHECK (maxScore > 0),
CONSTRAINT CK_ass_weight CHECK (weight BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE Result (
assessmentID INT NOT NULL,
classRecordID INT NOT NULL,
classSubjectID INT NOT NULL,
score DECIMAL(5,2) NOT NULL,
submittedDate DATE NOT NULL,
CONSTRAINT PK_result PRIMARY KEY (assessmentID, classRecordID),
CONSTRAINT FK_res_assessment FOREIGN KEY (assessmentID, classSubjectID) REFERENCES Assessment(assessmentID, classSubjectID) ON DELETE RESTRICT,
CONSTRAINT FK_res_classrecord FOREIGN KEY (classRecordID, classSubjectID) REFERENCES ClassRecord(classRecordID, classSubjectID) ON DELETE RESTRICT,
CONSTRAINT CK_res_score CHECK (score >= 0)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER trg_prevent_teacher_double_booking_ins BEFORE INSERT ON Schedule FOR EACH ROW
BEGIN
DECLARE v_teacher INT; DECLARE v_conflict INT;
SELECT teacherID INTO v_teacher FROM ClassSubject WHERE classSubjectID = NEW.classSubjectID;
SELECT COUNT(*) INTO v_conflict FROM Schedule s JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID
WHERE s.termID = NEW.termID AND s.dayOfWeek = NEW.dayOfWeek AND s.periodID = NEW.periodID AND cs.teacherID = v_teacher;
IF v_conflict > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teacher already teaching in this slot'; END IF;
END//

CREATE TRIGGER trg_prevent_teacher_double_booking_upd BEFORE UPDATE ON Schedule FOR EACH ROW
BEGIN
DECLARE v_teacher INT; DECLARE v_conflict INT;
SELECT teacherID INTO v_teacher FROM ClassSubject WHERE classSubjectID = NEW.classSubjectID;
SELECT COUNT(*) INTO v_conflict FROM Schedule s JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID
WHERE s.termID = NEW.termID AND s.dayOfWeek = NEW.dayOfWeek AND s.periodID = NEW.periodID AND cs.teacherID = v_teacher AND s.scheduleID <> NEW.scheduleID;
IF v_conflict > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teacher already teaching in this slot'; END IF;
END//

CREATE TRIGGER trg_period_no_overlap_ins BEFORE INSERT ON Period FOR EACH ROW
BEGIN
DECLARE v_conflict INT;
SELECT COUNT(*) INTO v_conflict FROM Period WHERE startTime < NEW.endTime AND endTime > NEW.startTime;
IF v_conflict > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Period time range overlaps an existing period'; END IF;
END//

CREATE TRIGGER trg_period_no_overlap_upd BEFORE UPDATE ON Period FOR EACH ROW
BEGIN
DECLARE v_conflict INT;
SELECT COUNT(*) INTO v_conflict FROM Period WHERE periodID <> NEW.periodID AND startTime < NEW.endTime AND endTime > NEW.startTime;
IF v_conflict > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Period time range overlaps an existing period'; END IF;
END//

CREATE TRIGGER trg_term_within_year_ins BEFORE INSERT ON Term FOR EACH ROW
BEGIN
DECLARE v_conflict INT;
SELECT COUNT(*) INTO v_conflict FROM AcademicYear WHERE academicYearID = NEW.academicYearID AND (NEW.startDate < startDate OR NEW.endDate > endDate);
IF v_conflict > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Term dates fall outside the Academic Year'; END IF;
END//

CREATE TRIGGER trg_term_within_year_upd BEFORE UPDATE ON Term FOR EACH ROW
BEGIN
DECLARE v_conflict INT;
SELECT COUNT(*) INTO v_conflict FROM AcademicYear WHERE academicYearID = NEW.academicYearID AND (NEW.startDate < startDate OR NEW.endDate > endDate);
IF v_conflict > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Term dates fall outside the Academic Year'; END IF;
END//

CREATE TRIGGER trg_attendance_school_day_and_date_ins BEFORE INSERT ON Attendance FOR EACH ROW
BEGIN
DECLARE v_is_school_day BOOLEAN; DECLARE v_cal_date DATE;
SELECT isSchoolDay, calendarDate INTO v_is_school_day, v_cal_date FROM AcademicCalendar WHERE calendarID = NEW.calendarID;
IF v_is_school_day = FALSE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance cannot be recorded on a non-school day'; END IF;
IF NEW.attendanceDate <> v_cal_date THEN SET NEW.attendanceDate = v_cal_date; END IF;
END//

CREATE TRIGGER trg_attendance_school_day_and_date_upd BEFORE UPDATE ON Attendance FOR EACH ROW
BEGIN
DECLARE v_is_school_day BOOLEAN; DECLARE v_cal_date DATE;
SELECT isSchoolDay, calendarDate INTO v_is_school_day, v_cal_date FROM AcademicCalendar WHERE calendarID = NEW.calendarID;
IF v_is_school_day = FALSE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance cannot be recorded on a non-school day'; END IF;
IF NEW.attendanceDate <> v_cal_date THEN SET NEW.attendanceDate = v_cal_date; END IF;
END//

CREATE TRIGGER trg_validate_classrecord_homeroom_ins BEFORE INSERT ON ClassRecord FOR EACH ROW
BEGIN
DECLARE v_valid INT DEFAULT 0;
SELECT COUNT(*) INTO v_valid FROM StudentRecord sr JOIN Term t ON t.termID = sr.termID JOIN ClassSubject cs ON cs.classSubjectID = NEW.classSubjectID
JOIN Homeroom h ON h.homeroomID = cs.homeroomID JOIN StudentHomeroom sh ON sh.studentID = sr.studentID AND sh.homeroomID = cs.homeroomID
WHERE sr.studentRecordID = NEW.studentRecordID AND h.academicYearID = t.academicYearID AND sh.startDate <= t.endDate AND (sh.endDate IS NULL OR sh.endDate >= t.startDate);
IF v_valid = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Enrollment rejected: no placement in this class homeroom during that term'; END IF;
END//

CREATE TRIGGER trg_validate_classrecord_homeroom_upd BEFORE UPDATE ON ClassRecord FOR EACH ROW
BEGIN
DECLARE v_valid INT DEFAULT 0;
SELECT COUNT(*) INTO v_valid FROM StudentRecord sr JOIN Term t ON t.termID = sr.termID JOIN ClassSubject cs ON cs.classSubjectID = NEW.classSubjectID
JOIN Homeroom h ON h.homeroomID = cs.homeroomID JOIN StudentHomeroom sh ON sh.studentID = sr.studentID AND sh.homeroomID = cs.homeroomID
WHERE sr.studentRecordID = NEW.studentRecordID AND h.academicYearID = t.academicYearID AND sh.startDate <= t.endDate AND (sh.endDate IS NULL OR sh.endDate >= t.startDate);
IF v_valid = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Update rejected: no placement in this class homeroom during that term'; END IF;
END//

CREATE TRIGGER trg_validate_attendance_enrollment_ins BEFORE INSERT ON Attendance FOR EACH ROW
BEGIN
DECLARE v_valid INT DEFAULT 0;
SELECT COUNT(*) INTO v_valid FROM Schedule s JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID JOIN StudentHomeroom sh ON sh.studentID = NEW.studentID AND sh.homeroomID = cs.homeroomID
WHERE s.scheduleID = NEW.scheduleID AND sh.startDate <= NEW.attendanceDate AND (sh.endDate IS NULL OR sh.endDate >= NEW.attendanceDate);
IF v_valid = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance rejected: student not placed in this class homeroom on that date'; END IF;
END//

CREATE TRIGGER trg_validate_attendance_enrollment_upd BEFORE UPDATE ON Attendance FOR EACH ROW
BEGIN
DECLARE v_valid INT DEFAULT 0;
SELECT COUNT(*) INTO v_valid FROM Schedule s JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID JOIN StudentHomeroom sh ON sh.studentID = NEW.studentID AND sh.homeroomID = cs.homeroomID
WHERE s.scheduleID = NEW.scheduleID AND sh.startDate <= NEW.attendanceDate AND (sh.endDate IS NULL OR sh.endDate >= NEW.attendanceDate);
IF v_valid = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance rejected: student not placed in this class homeroom on that date'; END IF;
END//

CREATE TRIGGER trg_classsubject_grade_match_ins BEFORE INSERT ON ClassSubject FOR EACH ROW
BEGIN
DECLARE v_hr_grade INT; DECLARE v_sub_grade INT;
SELECT gradeLevel INTO v_hr_grade FROM Homeroom WHERE homeroomID = NEW.homeroomID;
SELECT gradeLevel INTO v_sub_grade FROM Subject WHERE subjectID = NEW.subjectID;
IF v_hr_grade <> v_sub_grade THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grade level mismatch: subject grade does not match homeroom grade'; END IF;
END//

CREATE TRIGGER trg_classsubject_grade_match_upd BEFORE UPDATE ON ClassSubject FOR EACH ROW
BEGIN
DECLARE v_hr_grade INT; DECLARE v_sub_grade INT;
SELECT gradeLevel INTO v_hr_grade FROM Homeroom WHERE homeroomID = NEW.homeroomID;
SELECT gradeLevel INTO v_sub_grade FROM Subject WHERE subjectID = NEW.subjectID;
IF v_hr_grade <> v_sub_grade THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grade level mismatch: subject grade does not match homeroom grade'; END IF;
END//

CREATE TRIGGER trg_year_current_calendar_ins BEFORE INSERT ON AcademicYear FOR EACH ROW
BEGIN
IF NEW.isCurrent = TRUE THEN
IF CURDATE() < NEW.startDate OR CURDATE() > NEW.endDate THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot mark a past or future academic year as current'; END IF;
END IF;
END//

CREATE TRIGGER trg_year_current_calendar_upd BEFORE UPDATE ON AcademicYear FOR EACH ROW
BEGIN
IF NEW.isCurrent = TRUE THEN
IF CURDATE() < NEW.startDate OR CURDATE() > NEW.endDate THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot mark a past or future academic year as current'; END IF;
END IF;
END//

CREATE TRIGGER trg_result_score_within_max_ins BEFORE INSERT ON Result FOR EACH ROW
BEGIN
DECLARE v_max DECIMAL(5,2);
SELECT maxScore INTO v_max FROM Assessment WHERE assessmentID = NEW.assessmentID;
IF NEW.score > v_max THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Score exceeds the assessment max score'; END IF;
END//

CREATE TRIGGER trg_result_score_within_max_upd BEFORE UPDATE ON Result FOR EACH ROW
BEGIN
DECLARE v_max DECIMAL(5,2);
SELECT maxScore INTO v_max FROM Assessment WHERE assessmentID = NEW.assessmentID;
IF NEW.score > v_max THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Score exceeds the assessment max score'; END IF;
END//

CREATE TRIGGER trg_sh_single_active_placement_ins BEFORE INSERT ON StudentHomeroom FOR EACH ROW
BEGIN
DECLARE v_active INT DEFAULT 0;
IF NEW.endDate IS NULL THEN
SELECT COUNT(*) INTO v_active FROM StudentHomeroom WHERE studentID = NEW.studentID AND endDate IS NULL;
IF v_active > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student already has an active homeroom placement'; END IF;
END IF;
END//

CREATE TRIGGER trg_sh_single_active_placement_upd BEFORE UPDATE ON StudentHomeroom FOR EACH ROW
BEGIN
DECLARE v_active INT DEFAULT 0;
IF NEW.endDate IS NULL THEN
SELECT COUNT(*) INTO v_active FROM StudentHomeroom WHERE studentID = NEW.studentID AND endDate IS NULL AND studentHomeroomID <> NEW.studentHomeroomID;
IF v_active > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student already has an active homeroom placement'; END IF;
END IF;
END//

CREATE TRIGGER trg_assessment_due_within_term_ins BEFORE INSERT ON Assessment FOR EACH ROW
BEGIN
DECLARE v_start DATE; DECLARE v_end DATE;
SELECT startDate, endDate INTO v_start, v_end FROM Term WHERE termID = NEW.termID;
IF NEW.dueDate < v_start OR NEW.dueDate > v_end THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Assessment due date falls outside the term'; END IF;
END//

CREATE TRIGGER trg_assessment_due_within_term_upd BEFORE UPDATE ON Assessment FOR EACH ROW
BEGIN
DECLARE v_start DATE; DECLARE v_end DATE;
SELECT startDate, endDate INTO v_start, v_end FROM Term WHERE termID = NEW.termID;
IF NEW.dueDate < v_start OR NEW.dueDate > v_end THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Assessment due date falls outside the term'; END IF;
END//

CREATE TRIGGER trg_calendar_consistency_ins BEFORE INSERT ON AcademicCalendar FOR EACH ROW
BEGIN
DECLARE v_ty INT; DECLARE v_ts DATE; DECLARE v_te DATE; DECLARE v_ys DATE; DECLARE v_ye DATE;
SELECT startDate, endDate INTO v_ys, v_ye FROM AcademicYear WHERE academicYearID = NEW.academicYearID;
IF NEW.calendarDate < v_ys OR NEW.calendarDate > v_ye THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Calendar date outside its academic year'; END IF;
IF NEW.termID IS NOT NULL THEN
SELECT academicYearID, startDate, endDate INTO v_ty, v_ts, v_te FROM Term WHERE termID = NEW.termID;
IF v_ty <> NEW.academicYearID THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Calendar term belongs to a different academic year'; END IF;
IF NEW.calendarDate < v_ts OR NEW.calendarDate > v_te THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Calendar date outside the term it is tagged to'; END IF;
END IF;
END//

CREATE TRIGGER trg_calendar_consistency_upd BEFORE UPDATE ON AcademicCalendar FOR EACH ROW
BEGIN
DECLARE v_ty INT; DECLARE v_ts DATE; DECLARE v_te DATE; DECLARE v_ys DATE; DECLARE v_ye DATE;
SELECT startDate, endDate INTO v_ys, v_ye FROM AcademicYear WHERE academicYearID = NEW.academicYearID;
IF NEW.calendarDate < v_ys OR NEW.calendarDate > v_ye THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Calendar date outside its academic year'; END IF;
IF NEW.termID IS NOT NULL THEN
SELECT academicYearID, startDate, endDate INTO v_ty, v_ts, v_te FROM Term WHERE termID = NEW.termID;
IF v_ty <> NEW.academicYearID THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Calendar term belongs to a different academic year'; END IF;
IF NEW.calendarDate < v_ts OR NEW.calendarDate > v_te THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Calendar date outside the term it is tagged to'; END IF;
END IF;
END//

CREATE TRIGGER trg_year_single_current_ins BEFORE INSERT ON AcademicYear FOR EACH ROW
BEGIN
DECLARE v_n INT;
IF NEW.isCurrent = TRUE THEN
SELECT COUNT(*) INTO v_n FROM AcademicYear WHERE isCurrent = TRUE AND academicYearID <> NEW.academicYearID;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Another academic year is already flagged as current'; END IF;
END IF;
END//

CREATE TRIGGER trg_year_single_current_upd BEFORE UPDATE ON AcademicYear FOR EACH ROW
BEGIN
DECLARE v_n INT;
IF NEW.isCurrent = TRUE THEN
SELECT COUNT(*) INTO v_n FROM AcademicYear WHERE isCurrent = TRUE AND academicYearID <> NEW.academicYearID;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Another academic year is already flagged as current'; END IF;
END IF;
END//

CREATE TRIGGER trg_term_no_overlap_ins BEFORE INSERT ON Term FOR EACH ROW
BEGIN
DECLARE v_n INT;
SELECT COUNT(*) INTO v_n FROM Term WHERE academicYearID = NEW.academicYearID AND termID <> NEW.termID AND startDate <= NEW.endDate AND endDate >= NEW.startDate;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Term dates overlap another term in the same year'; END IF;
END//

CREATE TRIGGER trg_term_no_overlap_upd BEFORE UPDATE ON Term FOR EACH ROW
BEGIN
DECLARE v_n INT;
SELECT COUNT(*) INTO v_n FROM Term WHERE academicYearID = NEW.academicYearID AND termID <> NEW.termID AND startDate <= NEW.endDate AND endDate >= NEW.startDate;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Term dates overlap another term in the same year'; END IF;
END//

CREATE TRIGGER trg_sh_coherence_ins BEFORE INSERT ON StudentHomeroom FOR EACH ROW
BEGIN
DECLARE v_ys DATE; DECLARE v_ye DATE; DECLARE v_n INT;
IF NEW.assignmentStatus NOT IN ('Active','Completed','Transferred','Withdrawn') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid assignmentStatus value'; END IF;
IF (NEW.assignmentStatus = 'Active' AND NEW.endDate IS NOT NULL) OR (NEW.assignmentStatus <> 'Active' AND NEW.endDate IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Active placements must be open-ended; closed placements must not be Active'; END IF;
SELECT ay.startDate, ay.endDate INTO v_ys, v_ye FROM Homeroom h JOIN AcademicYear ay ON ay.academicYearID = h.academicYearID WHERE h.homeroomID = NEW.homeroomID;
IF NEW.startDate < v_ys OR NEW.startDate > v_ye OR (NEW.endDate IS NOT NULL AND (NEW.endDate < v_ys OR NEW.endDate > v_ye)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Placement dates outside the homeroom academic year'; END IF;
SELECT COUNT(*) INTO v_n FROM StudentHomeroom WHERE studentID = NEW.studentID AND studentHomeroomID <> NEW.studentHomeroomID AND startDate <= COALESCE(NEW.endDate,'9999-12-31') AND COALESCE(endDate,'9999-12-31') >= NEW.startDate;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Placement overlaps an existing placement for this student'; END IF;
END//

CREATE TRIGGER trg_sh_coherence_upd BEFORE UPDATE ON StudentHomeroom FOR EACH ROW
BEGIN
DECLARE v_ys DATE; DECLARE v_ye DATE; DECLARE v_n INT;
IF NEW.assignmentStatus NOT IN ('Active','Completed','Transferred','Withdrawn') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid assignmentStatus value'; END IF;
IF (NEW.assignmentStatus = 'Active' AND NEW.endDate IS NOT NULL) OR (NEW.assignmentStatus <> 'Active' AND NEW.endDate IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Active placements must be open-ended; closed placements must not be Active'; END IF;
SELECT ay.startDate, ay.endDate INTO v_ys, v_ye FROM Homeroom h JOIN AcademicYear ay ON ay.academicYearID = h.academicYearID WHERE h.homeroomID = NEW.homeroomID;
IF NEW.startDate < v_ys OR NEW.startDate > v_ye OR (NEW.endDate IS NOT NULL AND (NEW.endDate < v_ys OR NEW.endDate > v_ye)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Placement dates outside the homeroom academic year'; END IF;
SELECT COUNT(*) INTO v_n FROM StudentHomeroom WHERE studentID = NEW.studentID AND studentHomeroomID <> NEW.studentHomeroomID AND startDate <= COALESCE(NEW.endDate,'9999-12-31') AND COALESCE(endDate,'9999-12-31') >= NEW.startDate;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Placement overlaps an existing placement for this student'; END IF;
END//

CREATE TRIGGER trg_schedule_consistency_ins BEFORE INSERT ON Schedule FOR EACH ROW
BEGIN
DECLARE v_hr INT; DECLARE v_hy INT; DECLARE v_ty INT; DECLARE v_n INT;
SELECT homeroomID INTO v_hr FROM ClassSubject WHERE classSubjectID = NEW.classSubjectID;
SELECT academicYearID INTO v_hy FROM Homeroom WHERE homeroomID = v_hr;
SELECT academicYearID INTO v_ty FROM Term WHERE termID = NEW.termID;
IF v_hy <> v_ty THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Scheduled term belongs to a different year than the class homeroom'; END IF;
SELECT COUNT(*) INTO v_n FROM Schedule s JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID
WHERE s.termID = NEW.termID AND s.dayOfWeek = NEW.dayOfWeek AND s.periodID = NEW.periodID AND cs.homeroomID = v_hr AND s.scheduleID <> NEW.scheduleID;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Homeroom already has a class in this slot'; END IF;
END//

CREATE TRIGGER trg_schedule_consistency_upd BEFORE UPDATE ON Schedule FOR EACH ROW
BEGIN
DECLARE v_hr INT; DECLARE v_hy INT; DECLARE v_ty INT; DECLARE v_n INT;
SELECT homeroomID INTO v_hr FROM ClassSubject WHERE classSubjectID = NEW.classSubjectID;
SELECT academicYearID INTO v_hy FROM Homeroom WHERE homeroomID = v_hr;
SELECT academicYearID INTO v_ty FROM Term WHERE termID = NEW.termID;
IF v_hy <> v_ty THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Scheduled term belongs to a different year than the class homeroom'; END IF;
SELECT COUNT(*) INTO v_n FROM Schedule s JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID
WHERE s.termID = NEW.termID AND s.dayOfWeek = NEW.dayOfWeek AND s.periodID = NEW.periodID AND cs.homeroomID = v_hr AND s.scheduleID <> NEW.scheduleID;
IF v_n > 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Homeroom already has a class in this slot'; END IF;
END//

CREATE TRIGGER trg_assessment_year_match_ins BEFORE INSERT ON Assessment FOR EACH ROW
BEGIN
DECLARE v_hy INT; DECLARE v_ty INT;
SELECT h.academicYearID INTO v_hy FROM ClassSubject cs JOIN Homeroom h ON h.homeroomID = cs.homeroomID WHERE cs.classSubjectID = NEW.classSubjectID;
SELECT academicYearID INTO v_ty FROM Term WHERE termID = NEW.termID;
IF v_hy <> v_ty THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Assessment term belongs to a different year than the class homeroom'; END IF;
END//

CREATE TRIGGER trg_assessment_year_match_upd BEFORE UPDATE ON Assessment FOR EACH ROW
BEGIN
DECLARE v_hy INT; DECLARE v_ty INT;
SELECT h.academicYearID INTO v_hy FROM ClassSubject cs JOIN Homeroom h ON h.homeroomID = cs.homeroomID WHERE cs.classSubjectID = NEW.classSubjectID;
SELECT academicYearID INTO v_ty FROM Term WHERE termID = NEW.termID;
IF v_hy <> v_ty THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Assessment term belongs to a different year than the class homeroom'; END IF;
END//

CREATE TRIGGER trg_attendance_session_consistency_ins BEFORE INSERT ON Attendance FOR EACH ROW
FOLLOWS trg_attendance_school_day_and_date_ins
BEGIN
DECLARE v_sd INT; DECLARE v_st INT; DECLARE v_ct INT; DECLARE v_ts DATE; DECLARE v_te DATE;
SELECT dayOfWeek, termID INTO v_sd, v_st FROM Schedule WHERE scheduleID = NEW.scheduleID;
SELECT termID INTO v_ct FROM AcademicCalendar WHERE calendarID = NEW.calendarID;
IF v_ct IS NULL OR v_ct <> v_st THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance date belongs to a different term than the scheduled class'; END IF;
IF WEEKDAY(NEW.attendanceDate) + 1 <> v_sd THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance weekday does not match the scheduled day of week'; END IF;
SELECT startDate, endDate INTO v_ts, v_te FROM Term WHERE termID = v_st;
IF NEW.attendanceDate < v_ts OR NEW.attendanceDate > v_te THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance date outside the term of the scheduled class'; END IF;
END//

CREATE TRIGGER trg_attendance_session_consistency_upd BEFORE UPDATE ON Attendance FOR EACH ROW
FOLLOWS trg_attendance_school_day_and_date_upd
BEGIN
DECLARE v_sd INT; DECLARE v_st INT; DECLARE v_ct INT; DECLARE v_ts DATE; DECLARE v_te DATE;
SELECT dayOfWeek, termID INTO v_sd, v_st FROM Schedule WHERE scheduleID = NEW.scheduleID;
SELECT termID INTO v_ct FROM AcademicCalendar WHERE calendarID = NEW.calendarID;
IF v_ct IS NULL OR v_ct <> v_st THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance date belongs to a different term than the scheduled class'; END IF;
IF WEEKDAY(NEW.attendanceDate) + 1 <> v_sd THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance weekday does not match the scheduled day of week'; END IF;
SELECT startDate, endDate INTO v_ts, v_te FROM Term WHERE termID = v_st;
IF NEW.attendanceDate < v_ts OR NEW.attendanceDate > v_te THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance date outside the term of the scheduled class'; END IF;
END//

DELIMITER ;

CREATE OR REPLACE VIEW v_ClassFinalGrades AS
SELECT cr.classRecordID, sr.studentID, CONCAT(p.firstName, ' ', p.lastName) AS studentName, stu.studentNumber, h.sectionName AS homeroom,
sub.subjectCode, sub.subjectName, t.termName AS term, COUNT(a.assessmentID) AS totalAssessments, COUNT(r.score) AS gradedCount,
ROUND(SUM(COALESCE(r.score, 0) / a.maxScore * a.weight) / NULLIF(SUM(a.weight), 0) * 100, 2) AS finalGrade
FROM ClassRecord cr JOIN StudentRecord sr ON sr.studentRecordID = cr.studentRecordID JOIN Student stu ON stu.studentID = sr.studentID
JOIN Person p ON p.personID = stu.studentID JOIN ClassSubject cs ON cs.classSubjectID = cr.classSubjectID
JOIN Homeroom h ON h.homeroomID = cs.homeroomID JOIN Subject sub ON sub.subjectID = cs.subjectID JOIN Term t ON t.termID = sr.termID
LEFT JOIN Assessment a ON a.classSubjectID = cs.classSubjectID AND a.termID = sr.termID
LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
GROUP BY cr.classRecordID, sr.studentID, p.firstName, p.lastName, stu.studentNumber, h.sectionName, sub.subjectCode, sub.subjectName, t.termName;

CREATE OR REPLACE VIEW v_CurrentAcademicYear AS SELECT * FROM AcademicYear WHERE CURDATE() BETWEEN startDate AND endDate;

CREATE OR REPLACE VIEW v_CurrentTerm AS SELECT t.* FROM Term t WHERE CURDATE() BETWEEN t.startDate AND t.endDate;

CREATE OR REPLACE VIEW v_ClassSessions AS
SELECT c.calendarDate, c.calendarID, c.eventTitle AS calendarEvent, c.eventType, s.scheduleID, s.dayOfWeek, s.periodID, p.periodNumber,
p.startTime, p.endTime, s.classSubjectID, sub.subjectCode, sub.subjectName, cs.teacherID, h.homeroomID, h.sectionName,
s.roomID, r.roomNumber, r.building, s.termID, t.termName
FROM Schedule s JOIN Term t ON t.termID = s.termID JOIN ClassSubject cs ON cs.classSubjectID = s.classSubjectID
JOIN Subject sub ON sub.subjectID = cs.subjectID JOIN Homeroom h ON h.homeroomID = cs.homeroomID
JOIN Room r ON r.roomID = s.roomID JOIN Period p ON p.periodID = s.periodID
JOIN AcademicCalendar c ON c.academicYearID = t.academicYearID AND c.isSchoolDay = TRUE AND c.calendarDate BETWEEN t.startDate AND t.endDate
WHERE (WEEKDAY(c.calendarDate) + 1) = s.dayOfWeek;