import datetime
import json
import logging
from decimal import Decimal
from functools import wraps

from django.core.serializers.json import DjangoJSONEncoder
from django.db import IntegrityError, OperationalError, connection, transaction
from django.http import HttpResponse, JsonResponse
from django.shortcuts import render

log = logging.getLogger("nexus")

TABLES = [
    "Person", "Student", "Teacher",
    "AcademicYear", "Term", "AcademicCalendar",
    "Homeroom", "StudentHomeroom",
    "Subject", "ClassSubject",
    "Room", "Period", "Schedule",
    "AttendanceStatus", "Attendance",
    "StudentRecord", "ClassRecord",
    "Assessment", "Result",
]

_META = {}


def meta(table):
    if table not in _META:
        with connection.cursor() as cur:
            cur.execute("SHOW COLUMNS FROM `{}`".format(table))
            rows = cur.fetchall()
        _META[table] = {
            "cols": [r[0] for r in rows],
            "pks": [r[0] for r in rows if r[3] == "PRI"],
            "auto": {r[0] for r in rows if "auto_increment" in (r[5] or "")},
            "in": {r[0].lower(): r[0] for r in rows},
        }
    return _META[table]


def cols(table):
    return meta(table)["cols"]


def norm(v):
    if isinstance(v, datetime.timedelta):
        total = int(v.total_seconds())
        h, rem = divmod(total, 3600)
        m, s = divmod(rem, 60)
        return "{:02d}:{:02d}:{:02d}".format(h, m, s)
    if isinstance(v, Decimal):
        return float(v)
    return v


def fetch_all(cur):
    names = [c[0] for c in cur.description]
    return [{k: norm(v) for k, v in zip(names, row)} for row in cur.fetchall()]


def fetch_one(cur):
    row = cur.fetchone()
    if row is None:
        return None
    names = [c[0] for c in cur.description]
    return {k: norm(v) for k, v in zip(names, row)}


def select_sql(table):
    return "SELECT {} FROM `{}`".format(", ".join("`{}`".format(c) for c in cols(table)), table)


def rows_of(table):
    with connection.cursor() as cur:
        cur.execute(select_sql(table))
        return fetch_all(cur)


def one(table, pk_value):
    pks = meta(table)["pks"]
    if len(pks) != 1:
        return None
    with connection.cursor() as cur:
        cur.execute(select_sql(table) + " WHERE `{}` = %s LIMIT 1".format(pks[0]), [pk_value])
        return fetch_one(cur)


def scalar(sql, params=None):
    with connection.cursor() as cur:
        cur.execute(sql, params or [])
        row = cur.fetchone()
        return row[0] if row else None


def jok(data, status=200):
    return JsonResponse(data, encoder=DjangoJSONEncoder, safe=False, status=status)


def jerr(msg, status=400):
    return JsonResponse({"detail": msg}, status=status)


def db_error(exc):
    code = exc.args[0] if exc.args else None
    if code == 1205:
        return jerr("Lock wait timeout. Commit or roll back open MySQL transactions and retry.", 503)
    if code == 1644:
        return jerr(str(exc.args[1]), 400)
    if code == 1062:
        return jerr("Duplicate entry.", 409)
    if code in (1451, 1452):
        return jerr("Referential integrity rejected this change.", 409)
    log.exception("database error")
    return jerr(str(exc), 400)


def api(methods):
    def deco(fn):
        @wraps(fn)
        def inner(request, *args, **kwargs):
            if request.method not in methods:
                return jerr("Method not allowed.", 405)
            if request.method in ("POST", "PUT", "PATCH"):
                try:
                    request.payload = json.loads(request.body or b"{}")
                except ValueError:
                    return jerr("Invalid JSON.")
                if not isinstance(request.payload, dict):
                    return jerr("JSON object required.")
            else:
                request.payload = {}
            try:
                return fn(request, *args, **kwargs)
            except (IntegrityError, OperationalError) as exc:
                return db_error(exc)
        return inner
    return deco


def map_in(table, data):
    m = meta(table)
    out, unknown = {}, []
    for k, v in data.items():
        col = m["in"].get(str(k).lower())
        if col is None:
            unknown.append(k)
            continue
        if col in m["auto"] or col in m["pks"]:
            continue
        out[col] = v
    if unknown:
        raise KeyError("Unknown field(s): {}".format(", ".join(sorted(unknown))))
    return out


def as_date(value, field):
    if isinstance(value, datetime.date):
        return value
    try:
        return datetime.date.fromisoformat(str(value))
    except (TypeError, ValueError):
        raise ValueError("{} must be YYYY-MM-DD.".format(field))


def number(value, field):
    try:
        d = Decimal(str(value))
    except Exception:
        raise ValueError("{} must be a number.".format(field))
    if not d.is_finite():
        raise ValueError("{} must be finite.".format(field))
    return d


def resolve_active(cur):
    cur.execute("SELECT * FROM AcademicYear WHERE isCurrent = TRUE ORDER BY startDate DESC LIMIT 1")
    year = fetch_one(cur)
    if year is None:
        cur.execute("SELECT * FROM AcademicYear WHERE CURDATE() BETWEEN startDate AND endDate ORDER BY startDate DESC LIMIT 1")
        year = fetch_one(cur)
    if year is None:
        cur.execute("SELECT * FROM AcademicYear ORDER BY startDate DESC LIMIT 1")
        year = fetch_one(cur)
    if year is None:
        return None, None
    yid = year["academicYearID"]
    cur.execute("SELECT * FROM Term WHERE academicYearID = %s AND CURDATE() BETWEEN startDate AND endDate ORDER BY startDate LIMIT 1", [yid])
    term = fetch_one(cur)
    if term is None:
        cur.execute("SELECT * FROM Term WHERE academicYearID = %s AND startDate <= CURDATE() ORDER BY startDate DESC LIMIT 1", [yid])
        term = fetch_one(cur)
    if term is None:
        cur.execute("SELECT * FROM Term WHERE academicYearID = %s ORDER BY startDate LIMIT 1", [yid])
        term = fetch_one(cur)
    return year, term


WEIGHT_CTE = """
SELECT cr.classRecordID,
       SUM(a.weight) AS totalWeight,
       SUM(CASE WHEN r.score IS NOT NULL THEN a.weight ELSE 0 END) AS gradedWeight,
       SUM(CASE WHEN r.score IS NOT NULL THEN r.score / a.maxScore * a.weight ELSE 0 END) AS earnedWeight,
       SUM(CASE WHEN a.assessmentID IS NOT NULL AND r.score IS NULL THEN 1 ELSE 0 END) AS missingCount
FROM ClassRecord cr
JOIN StudentRecord sr ON sr.studentRecordID = cr.studentRecordID
LEFT JOIN Assessment a ON a.classSubjectID = cr.classSubjectID AND a.termID = sr.termID
LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
GROUP BY cr.classRecordID
"""

SQL_GRADEBOOK = """
SELECT cr.classRecordID, sr.studentID, sr.termID, cr.classSubjectID,
       fg.totalAssessments, fg.gradedCount, fg.finalGrade AS projectedGrade,
       COALESCE(w.totalWeight, 0) AS totalWeight,
       COALESCE(w.gradedWeight, 0) AS gradedWeight,
       COALESCE(w.earnedWeight, 0) AS earnedWeight,
       COALESCE(w.missingCount, 0) AS missingCount,
       ROUND(w.earnedWeight / NULLIF(w.gradedWeight, 0) * 100, 2) AS currentAverage,
       CASE WHEN fg.gradedCount = 0 THEN 'No graded work'
            WHEN fg.gradedCount < fg.totalAssessments THEN 'Provisional'
            ELSE 'Complete' END AS gradeStatus,
       CASE WHEN w.gradedWeight IS NULL OR w.gradedWeight = 0 THEN 'N/A'
            WHEN w.earnedWeight / w.gradedWeight * 100 >= 90 THEN 'A'
            WHEN w.earnedWeight / w.gradedWeight * 100 >= 80 THEN 'B'
            WHEN w.earnedWeight / w.gradedWeight * 100 >= 70 THEN 'C'
            WHEN w.earnedWeight / w.gradedWeight * 100 >= 60 THEN 'D'
            ELSE 'F' END AS letterGrade
FROM ClassRecord cr
JOIN StudentRecord sr ON sr.studentRecordID = cr.studentRecordID
JOIN v_ClassFinalGrades fg ON fg.classRecordID = cr.classRecordID
LEFT JOIN ({}) w ON w.classRecordID = cr.classRecordID
""".format(WEIGHT_CTE)

SQL_ATT_SUMMARY = """
SELECT stu.studentID, stu.studentNumber, CONCAT(p.firstName, ' ', p.lastName) AS studentName, h.sectionName AS homeroom,
       COALESCE(SUM(CASE WHEN ast.statusName = 'Present' THEN 1 ELSE 0 END), 0) AS presentCount,
       COALESCE(SUM(CASE WHEN ast.statusName = 'Late' THEN 1 ELSE 0 END), 0) AS lateCount,
       COALESCE(SUM(CASE WHEN ast.statusName = 'Excused Absence' THEN 1 ELSE 0 END), 0) AS excusedCount,
       COALESCE(SUM(CASE WHEN ast.statusName = 'Unexcused Absence' THEN 1 ELSE 0 END), 0) AS unexcusedCount,
       COUNT(a.attendanceID) AS sessionsLogged,
       ROUND(SUM(CASE WHEN ast.statusName IN ('Present','Late') THEN 1 ELSE 0 END) / NULLIF(COUNT(a.attendanceID), 0) * 100, 1) AS attendancePct
FROM Student stu
JOIN Person p ON p.personID = stu.studentID
LEFT JOIN Attendance a ON a.studentID = stu.studentID AND a.attendanceDate BETWEEN %s AND %s
LEFT JOIN AttendanceStatus ast ON ast.attendanceStatusID = a.attendanceStatusID
LEFT JOIN StudentHomeroom sh ON sh.studentID = stu.studentID AND sh.endDate IS NULL
LEFT JOIN Homeroom h ON h.homeroomID = sh.homeroomID
GROUP BY stu.studentID, stu.studentNumber, p.firstName, p.lastName, h.sectionName
"""

SQL_MISSING_WORK = """
WITH expected AS (
    SELECT sh.studentID, cs.classSubjectID, cs.homeroomID, t.termID
    FROM StudentHomeroom sh
    JOIN Homeroom h ON h.homeroomID = sh.homeroomID
    JOIN Term t ON t.academicYearID = h.academicYearID
    JOIN ClassSubject cs ON cs.homeroomID = h.homeroomID
    WHERE t.termID = %s AND sh.startDate <= t.endDate AND (sh.endDate IS NULL OR sh.endDate >= t.startDate)
)
SELECT e.studentID, e.classSubjectID, a.assessmentID, CONCAT(p.firstName, ' ', p.lastName) AS studentName,
       h.sectionName AS homeroom, sub.subjectCode, sub.subjectName, a.title, a.dueDate,
       CASE WHEN a.dueDate < CURDATE() THEN 'Overdue' ELSE 'Upcoming' END AS dueState,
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
WHERE r.assessmentID IS NULL
ORDER BY a.dueDate, h.sectionName, studentName
"""

SQL_AT_RISK = """
WITH cw AS (
    SELECT cr.classRecordID, sr.studentID,
           SUM(CASE WHEN r.score IS NOT NULL THEN a.weight ELSE 0 END) AS gradedWeight,
           SUM(CASE WHEN r.score IS NOT NULL THEN r.score / a.maxScore * a.weight ELSE 0 END) AS earnedWeight,
           SUM(CASE WHEN a.assessmentID IS NOT NULL AND r.score IS NULL THEN 1 ELSE 0 END) AS missing
    FROM ClassRecord cr
    JOIN StudentRecord sr ON sr.studentRecordID = cr.studentRecordID
    LEFT JOIN Assessment a ON a.classSubjectID = cr.classSubjectID AND a.termID = sr.termID
    LEFT JOIN Result r ON r.assessmentID = a.assessmentID AND r.classRecordID = cr.classRecordID
    WHERE sr.termID = %s
    GROUP BY cr.classRecordID, sr.studentID
),
grd AS (
    SELECT studentID, ROUND(AVG(earnedWeight / NULLIF(gradedWeight, 0) * 100), 1) AS avgScorePct,
           COALESCE(SUM(missing), 0) AS missingWork
    FROM cw GROUP BY studentID
),
att AS (
    SELECT a.studentID, COUNT(*) AS logged,
           SUM(CASE WHEN ast.statusName IN ('Present','Late') THEN 1 ELSE 0 END) AS attended
    FROM Attendance a
    JOIN AttendanceStatus ast ON ast.attendanceStatusID = a.attendanceStatusID
    WHERE a.attendanceDate BETWEEN %s AND %s
    GROUP BY a.studentID
)
SELECT sr.studentID, CONCAT(p.firstName, ' ', p.lastName) AS studentName, stu.studentNumber, h.sectionName AS homeroom,
       sr.academicStanding, ROUND(att.attended / NULLIF(att.logged, 0) * 100, 1) AS attendancePct,
       grd.avgScorePct, COALESCE(grd.missingWork, 0) AS missingWork,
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
WHERE sr.termID = %s
ORDER BY FIELD(riskLevel, 'High', 'Medium', 'Low', 'Insufficient data'), attendancePct
"""

SQL_CAPACITY = """
SELECT h.homeroomID, h.gradeLevel, h.sectionName, CONCAT(p.firstName, ' ', p.lastName) AS advisor,
       COUNT(stu.studentID) AS activeStudents, h.maxCapacity,
       h.maxCapacity - COUNT(stu.studentID) AS seatsRemaining,
       ROUND(COUNT(stu.studentID) / h.maxCapacity * 100, 1) AS fillRate,
       CASE WHEN COUNT(stu.studentID) > h.maxCapacity THEN 'Over capacity' ELSE 'OK' END AS capacityStatus
FROM Homeroom h
JOIN Person p ON p.personID = h.homeroomTeacherID
LEFT JOIN StudentHomeroom sh ON sh.homeroomID = h.homeroomID AND sh.endDate IS NULL AND sh.assignmentStatus = 'Active'
LEFT JOIN Student stu ON stu.studentID = sh.studentID AND stu.currentStatus = 'Active'
WHERE h.academicYearID = %s
GROUP BY h.homeroomID, h.gradeLevel, h.sectionName, p.firstName, p.lastName, h.maxCapacity
ORDER BY h.gradeLevel, h.sectionName
"""


def home(request):
    return render(request, "index.html")


@api(["GET"])
def bootstrap(request):
    dump = {}
    with connection.cursor() as cur:
        for t in TABLES:
            cur.execute(select_sql(t))
            dump[t] = fetch_all(cur)
        year, term = resolve_active(cur)
        dump["ActiveYear"] = year
        dump["ActiveTerm"] = term
        cur.execute("SELECT * FROM v_ClassFinalGrades")
        dump["FinalGrades"] = fetch_all(cur)
        cur.execute(SQL_GRADEBOOK)
        dump["GradeBook"] = fetch_all(cur)
        if term and year:
            span = [term["startDate"], term["endDate"]]
            cur.execute(SQL_ATT_SUMMARY, span)
            dump["AttendanceSummary"] = fetch_all(cur)
            cur.execute(SQL_MISSING_WORK, [term["termID"]])
            dump["MissingWork"] = fetch_all(cur)
            cur.execute(SQL_AT_RISK, [term["termID"]] + span + [term["termID"]])
            dump["AtRisk"] = fetch_all(cur)
            cur.execute(SQL_CAPACITY, [year["academicYearID"]])
            dump["Capacity"] = fetch_all(cur)
            cur.execute("SELECT * FROM v_ClassSessions WHERE termID = %s ORDER BY calendarDate, periodNumber", [term["termID"]])
            dump["Sessions"] = fetch_all(cur)
        else:
            dump["AttendanceSummary"] = []
            dump["MissingWork"] = []
            dump["AtRisk"] = []
            dump["Capacity"] = []
            dump["Sessions"] = []
    return jok(dump)


@api(["POST"])
def assessments(request):
    try:
        data = map_in("Assessment", request.payload)
    except KeyError as exc:
        return jerr(str(exc))
    required = ["classSubjectID", "termID", "title", "assessmentType", "maxScore", "weight", "dueDate"]
    missing = [k for k in required if data.get(k) in (None, "")]
    if missing:
        return jerr("Missing field(s): {}.".format(", ".join(missing)))
    try:
        data["maxScore"] = number(data["maxScore"], "maxScore")
        data["weight"] = number(data["weight"], "weight")
        data["dueDate"] = as_date(data["dueDate"], "dueDate")
    except ValueError as exc:
        return jerr(str(exc))
    data["title"] = str(data["title"]).strip()[:100]
    if not data["title"]:
        return jerr("Title cannot be empty.")
    names = list(data.keys())
    sql = "INSERT INTO Assessment ({}) VALUES ({})".format(
        ", ".join("`{}`".format(n) for n in names), ", ".join(["%s"] * len(names)))
    with transaction.atomic():
        with connection.cursor() as cur:
            cur.execute(sql, [data[n] for n in names])
            new_id = cur.lastrowid
    return jok(one("Assessment", new_id), 201)


@api(["POST"])
def results(request):
    raw = request.payload
    try:
        aid = int(raw.get("assessmentid"))
        crid = int(raw.get("classrecordid"))
    except (TypeError, ValueError):
        return jerr("assessmentid and classrecordid are required integers.")
    if raw.get("score") in (None, ""):
        return jerr("score is required.")
    try:
        score = number(raw["score"], "score")
        submitted = as_date(raw.get("submitteddate") or datetime.date.today(), "submitteddate")
    except ValueError as exc:
        return jerr(str(exc))
    a = one("Assessment", aid)
    if not a:
        return jerr("Assessment does not exist.", 404)
    cr = one("ClassRecord", crid)
    if not cr:
        return jerr("Class record does not exist.", 404)
    if cr["classSubjectID"] != a["classSubjectID"]:
        return jerr("Student is not enrolled in this assessment's subject.")
    sr = one("StudentRecord", cr["studentRecordID"])
    if sr and sr["termID"] != a["termID"]:
        return jerr("Enrolment belongs to a different term.")
    with transaction.atomic():
        with connection.cursor() as cur:
            cur.execute("SELECT score FROM Result WHERE assessmentID = %s AND classRecordID = %s FOR UPDATE", [aid, crid])
            exists = cur.fetchone()
            if exists:
                cur.execute("UPDATE Result SET score = %s, submittedDate = %s WHERE assessmentID = %s AND classRecordID = %s",
                            [score, submitted, aid, crid])
            else:
                cur.execute("INSERT INTO Result (assessmentID, classRecordID, classSubjectID, score, submittedDate) VALUES (%s, %s, %s, %s, %s)",
                            [aid, crid, a["classSubjectID"], score, submitted])
    with connection.cursor() as cur:
        cur.execute(select_sql("Result") + " WHERE assessmentID = %s AND classRecordID = %s", [aid, crid])
        return jok(fetch_one(cur), 200 if exists else 201)


def validate_attendance(payload, existing=None):
    m = meta("Attendance")["in"]

    def val(key):
        for k, v in payload.items():
            if str(k).lower() == key and v is not None:
                return v
        col = m[key]
        return existing.get(col) if existing else None

    sid, schid, calid = val("studentid"), val("scheduleid"), val("calendarid")
    raw_date = val("attendancedate")
    status = val("attendancestatusid")
    if not all([sid, schid, calid, status]):
        return "studentid, scheduleid, calendarid and attendancestatusid are required."
    sch = one("Schedule", schid)
    cal = one("AcademicCalendar", calid)
    if not sch:
        return "Timetable slot does not exist."
    if not cal:
        return "Calendar day does not exist."
    try:
        att_date = as_date(raw_date or cal["calendarDate"], "attendancedate")
    except ValueError as exc:
        return str(exc)
    if not cal["isSchoolDay"]:
        return "Attendance cannot be recorded on a non-school day."
    if cal["calendarDate"] != att_date:
        return "Calendar date does not match attendance date."
    days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    if att_date.weekday() + 1 != sch["dayOfWeek"]:
        return "{} is a {}; this slot meets on {}.".format(att_date, days[att_date.weekday()], days[sch["dayOfWeek"] - 1])
    if cal.get("termID") and cal["termID"] != sch["termID"]:
        return "Calendar day belongs to a different term."
    n = scalar(
        "SELECT COUNT(*) FROM ClassSubject cs "
        "JOIN StudentHomeroom sh ON sh.homeroomID = cs.homeroomID "
        "WHERE cs.classSubjectID = %s AND sh.studentID = %s "
        "AND sh.startDate <= %s AND (sh.endDate IS NULL OR sh.endDate >= %s)",
        [sch["classSubjectID"], sid, att_date, att_date])
    if not n:
        return "Student was not placed in this class's homeroom on that date."
    return None


def attendance_row(student_id, schedule_id, att_date):
    with connection.cursor() as cur:
        cur.execute(select_sql("Attendance") + " WHERE studentID = %s AND scheduleID = %s AND attendanceDate = %s LIMIT 1",
                    [student_id, schedule_id, att_date])
        return fetch_one(cur)


@api(["POST"])
def attendance(request):
    err = validate_attendance(request.payload)
    if err:
        return jerr(err)
    try:
        data = map_in("Attendance", request.payload)
    except KeyError as exc:
        return jerr(str(exc))
    cal = one("AcademicCalendar", data["calendarID"])
    data["attendanceDate"] = cal["calendarDate"]
    existing = attendance_row(data["studentID"], data["scheduleID"], data["attendanceDate"])
    if existing:
        with transaction.atomic():
            with connection.cursor() as cur:
                cur.execute("UPDATE Attendance SET attendanceStatusID = %s, calendarID = %s WHERE attendanceID = %s",
                            [data["attendanceStatusID"], data["calendarID"], existing["attendanceID"]])
        return jok(one("Attendance", existing["attendanceID"]), 200)
    names = list(data.keys())
    with transaction.atomic():
        with connection.cursor() as cur:
            cur.execute("INSERT INTO Attendance ({}) VALUES ({})".format(
                ", ".join("`{}`".format(n) for n in names), ", ".join(["%s"] * len(names))),
                [data[n] for n in names])
            new_id = cur.lastrowid
    return jok(one("Attendance", new_id), 201)


@api(["PATCH"])
def attendance_detail(request, attendance_id):
    existing = one("Attendance", attendance_id)
    if not existing:
        return jerr("Attendance record not found.", 404)
    merged = dict(existing)
    merged.update(request.payload)
    err = validate_attendance(merged, existing)
    if err:
        return jerr(err)
    try:
        data = map_in("Attendance", request.payload)
    except KeyError as exc:
        return jerr(str(exc))
    if not data:
        return jerr("No recognised fields.")
    if "calendarID" in data:
        cal = one("AcademicCalendar", data["calendarID"])
        if not cal:
            return jerr("Calendar day does not exist.")
        data["attendanceDate"] = cal["calendarDate"]
    names = list(data.keys())
    with transaction.atomic():
        with connection.cursor() as cur:
            cur.execute("UPDATE Attendance SET {} WHERE attendanceID = %s".format(
                ", ".join("`{}` = %s".format(n) for n in names)),
                [data[n] for n in names] + [attendance_id])
    return jok(one("Attendance", attendance_id))