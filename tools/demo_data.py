"""Invented demo data for Kitbag's screenshots: a made-up school, generic courses, made-up rooms and people.
Nothing here is real. The dates are worked out from a day, so that the deadlines lie ahead of the screenshots.

  python3 tools/demo_data.py <folder> [YYYY-MM-DD]   # writes timetables.json, deadlines.json, notes.json into <folder>

The day defaults to today; give one to make the same files again later. The files go into the app's folder
(Application Support/Kitbag) in a simulator; tools/capture_screens.sh does that.
"""
import datetime as dt
import json
import os
import sys
import uuid

out = sys.argv[1]
os.makedirs(out, exist_ok=True)
today = dt.date.fromisoformat(sys.argv[2]) if len(sys.argv) > 2 else dt.date.today()


def u():
    return str(uuid.uuid4()).upper()


def day(n):
    return (today + dt.timedelta(days=n)).isoformat()


def course(code, title, color, credits, grade, meetings):
    c = {"id": u(), "code": code, "title": title, "color": color, "credits": credits,
         "meetings": [{"id": u(), **m} for m in meetings]}
    if grade:
        c["grade"] = grade
    return c


# The term in progress: a week that fills the page.
fall = [
    course("MATH 101", "Calculus I", "periwinkle", 3, "A",
           [{"kind": "LEC", "section": "001", "days": ["monday", "wednesday", "friday"], "start": "9:00", "end": "9:50",
             "location": "Hall A 101", "instructor": "Dr. Example"}]),
    course("PHYS 201", "Physics I", "mint", 3, "AB",
           [{"kind": "LEC", "section": "001", "days": ["tuesday", "thursday"], "start": "10:30", "end": "11:45",
             "location": "Science 210", "instructor": "Dr. Sample"},
            {"kind": "LAB", "section": "002", "days": ["wednesday"], "start": "13:00", "end": "15:00",
             "location": "Lab 22", "instructor": "A. Student"}]),
    course("CHEM 110", "General Chemistry", "peach", 4, "B",
           [{"kind": "LEC", "section": "001", "days": ["monday", "wednesday"], "start": "13:00", "end": "14:15",
             "location": "Science 120", "instructor": "Dr. Placeholder"}]),
    course("ENGL 120", "Academic Writing", "rose", 3, "A",
           [{"kind": "LEC", "section": "003", "days": ["tuesday", "thursday"], "start": "14:00", "end": "15:15",
             "location": "Library 3", "instructor": "Prof. Demo"}]),
    course("CS 140", "Introduction to Programming", "sky", 2, None,
           [{"kind": "LAB", "section": "001", "days": ["friday"], "start": "10:30", "end": "12:30",
             "location": "Lab 5", "instructor": "Dr. Example"}]),
    course("STAT 150", "Statistics", "lavender", 3, None,
           [{"kind": "LEC", "section": "001", "days": ["tuesday", "thursday"], "start": "8:30", "end": "9:45",
             "location": "Hall B 12", "instructor": "Dr. Sample"}]),
]
ids = {c["code"]: c["id"] for c in fall}


def term(title, year, season, start, end, courses, grades_only=False):
    t = {"version": 2, "id": u(), "title": title, "year": year, "season": season,
         "startDate": start, "endDate": end, "courses": courses}
    if grades_only:
        t["gradesOnly"] = True
    return t


# Two earlier terms, entered only with their courses, credits and grades (no timetable), so that the GPA page has history.
spring = [
    course("MATH 100", "Pre-calculus", "periwinkle", 3, "A", []),
    course("CHEM 101", "Chemistry Basics", "peach", 4, "AB", []),
    course("ENGL 110", "Composition", "rose", 3, "A", []),
    course("HIST 105", "World History", "mint", 3, "B", []),
]
fall25 = [
    course("PHYS 101", "Foundations of Physics", "mint", 3, "B", []),
    course("MATH 090", "Algebra", "periwinkle", 3, "A", []),
    course("CS 101", "Computing Basics", "sky", 2, "AB", []),
    course("ECON 100", "Introduction to Economics", "lavender", 3, "BC", []),
]
terms = [
    term("Spring 2025", 2025, "spring", "2025-01-13", "2025-05-09", spring, grades_only=True),
    term("Fall 2025", 2025, "fall", "2025-09-02", "2025-12-19", fall25, grades_only=True),
    term("Fall 2026", 2026, "fall", day(-60), day(48), fall),
]
json.dump({"version": 2, "timetables": terms}, open(os.path.join(out, "timetables.json"), "w"), indent=2, sort_keys=True)


def alert(amount, unit):
    return {"id": u(), "amount": amount, "unit": unit}


def dl(title, kind, code, d, time=None, alerts=None, done=False, note=""):
    x = {"id": u(), "title": title, "kind": kind, "courseID": ids[code], "date": d, "isDone": done, "note": note,
         "alerts": alerts if alerts is not None else [alert(1, "days"), alert(3, "hours")]}
    if time:
        x["time"] = time
    return x


deadlines = [
    dl("Problem set 5", "assignment", "MATH 101", day(2), "23:59"),
    dl("Lab report 3", "assignment", "PHYS 201", day(4), "17:00"),
    dl("Essay draft", "assignment", "ENGL 120", day(6), "12:00"),
    dl("Midterm exam", "exam", "CHEM 110", day(9), None, [alert(1, "weeks"), alert(1, "days")]),
    dl("Project proposal", "project", "CS 140", day(12), "23:59"),
    dl("Reading quiz", "quiz", "STAT 150", day(3), "09:00", [alert(1, "hours")]),
    dl("Problem set 4", "assignment", "MATH 101", day(-6), "23:59", [], True),
]
json.dump({"version": 1, "deadlines": deadlines}, open(os.path.join(out, "deadlines.json"), "w"), indent=2, sort_keys=True)

now = dt.datetime.combine(today, dt.time(8, 0)).isoformat() + "Z"


def note(body, pinned, code=None):
    n = {"id": u(), "body": body, "isPinned": pinned, "createdAt": now, "modifiedAt": now, "attachments": []}
    if code:
        n["courseID"] = ids[code]
    return n


notes = [
    note("# Study checklist\n- [x] Read chapter 4\n- [ ] Problem set 5\n- [ ] Lab report outline", True, "MATH 101"),
    note("# Reading list\nChapters 5 to 7 before Thursday", True, "ENGL 120"),
    note("# Lab safety\nGoggles and closed shoes. Bring the signed form on Thursday.", False, "PHYS 201"),
]
json.dump({"version": 1, "notes": notes}, open(os.path.join(out, "notes.json"), "w"), indent=2, sort_keys=True)
print("written to", out, "-", len(terms), "terms,", len(deadlines), "deadlines,", len(notes), "notes, for", today.isoformat())
