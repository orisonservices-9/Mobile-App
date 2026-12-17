# Orison apps vs website — handover check (11 Dec 2026)

Scope: the Flutter app (`orison_parent_app`, one app for Parent, Teacher and Principal/Director) compared with
the website roles. Checked from the code and in the iPhone 17 Pro simulator. The website's own state is in
`docs/WEB_FEATURE_AUDIT.md`; server instructions are in `docs/API_SPEC_connected_flows.md`.

## 0. The one thing to know first
**The app runs entirely on built-in sample data.** `DemoOrisonRepository` is the only data source
(`lib/main.dart`). No screen calls a server yet. Connecting the app means writing a live repository that
implements `OrisonRepository` and calls the addresses in section 2.

Look: the app has one look, **Classic**. The App look option was removed on 11 Dec (the website keeps Minimal,
Classic and Custom).

## 1. Screens per role (all built, all on sample data)

**Parent (26 features)** — Academics, Attendance, Homework (with photo proof), Class diary, Timetable, Exams,
Compare exams, Action required, School calendar, Book PTM slot, Consent & safety, Contact school (messages),
Hall tickets, Fees and receipts, Apply leave, Transport, Notices, Help desk, Parent profile, APAAR ID,
Digital ID card, Certificates (request), Library, Hostel (room, outpass), Events & gallery, Surveys.

**Teacher (21 features)** — Attendance, Homework, Check homework, Gradebook, Timetable, Student leave,
Parent help desk, Pick-up check, Student insights, Staff notices, Lesson plans, Staff leave, Parent messages,
Interventions, Help desk, Classroom diary (class / subject / date, shared with parents), Behaviour,
Resources, PTM slots, School duties, Development, My analytics.

**Principal / Director (17 features)** — Approvals, Branches, Announcement, Finance, Attendance, Admissions,
Staff & HR, Transport, Calendar, Action centre, Admission CRM, Attendance control, Executive reports,
Payroll oversight, Stock & purchase, Safety & visitors, Escalations.

## 2. Server addresses the app expects

| App side | Addresses in the app | Exist on the server | Written in the spec | Missing everywhere |
|---|---|---|---|---|
| Parent (`parent_api_contract.dart`) | 33 | 21 | 7 | 5 |
| Teacher (`teacher_api_contract.dart`) | 26 | 3 | 3 | 20 |
| Director (`director_api_contract.dart`) | 26 | 0 | 1 | 25 |
| Login + teacher/leadership (`school_api_contract.dart`) | 28 | 0 | 0 | 28 |

**Parent addresses missing everywhere:** `/parent/students/{id}/action-center`, `/calendar`,
`/consents/{id}/decision`, `/authorized-pickup`, `/notification-preferences`. (Consents are now in spec §20 as
`POST /api/parent/students/{id}/consents/{consent_id}`; use one name.)

**Teacher and Director are not ready on the server.**
- The app has two different naming styles for the same things: `/api/mobile/teacher/...` and
  `/api/mobile/leadership/...` in `school_api_contract.dart`, and `/api/teachers/{id}/...` and
  `/api/v1/director/...` in the other two files. Pick one style before building.
- Staff log in to the website by role, not as a person. The app needs to know *which* teacher is signed in,
  so per-person staff login (mobile number + OTP) must come first.
- The app login (`/mobile/auth/request-otp`, `/verify-otp`) does not exist; the app accepts three fixed
  preview numbers with OTP 1234.

**Same feature, different address on website and app:**
| Feature | Website calls | App expects |
|---|---|---|
| Class diary | `GET/POST /api/class-diary` | `/api/teachers/{id}/classes/{id}/diary` |
| PTM slots | `/api/ptm-slots` | `/api/teachers/{id}/ptm` |
| Parent ↔ school messages | `/api/parent-center/messages` | `/api/teachers/{id}/students/{id}/conversations` |
| Teacher leave | `/api/leaves` | `/api/teachers/{id}/leave` |
| Help desk (school) | `/api/parent-center/help-requests` | `/api/teachers/{id}/help-requests` |
| Director approvals | `/api/director-approvals` | `/api/v1/director/approvals/evidence` |

Recommendation: the app should call the same endpoints as the website (filtered to the signed-in person),
so the school sees one set of data.

## 3. Website features with no app screen yet
| Website feature (built 2–10 Dec) | Who should see it in the app | Status in app |
|---|---|---|
| Payslips (HR & Payroll) | Teacher: More › My pay | **Added 11 Dec** (sample data) |
| Salary advances and loans | Teacher: More › My pay (request → Director Approvals) | **Added 11 Dec** (sample data) |
| Biometric attendance and alerts | Teacher: More › My attendance (late alerts, ask for correction); Parent: More › Arrival alerts + notification | **Added 11 Dec** (sample data) |
| Raise a request (Approvals) | Teacher: More › My requests; shows in Director › Approvals, decision returns to the teacher | **Added 11 Dec** (sample data) |
| Question Bank | Teacher (optional on phone) | **Missing** (web only is fine) |
| Expenses, Stock, Library desk, Hostel rooms, Certificates register, Compliance | Office staff | Web only (correct) |

Everything else on the website that a parent, teacher or director needs has a matching app screen (section 1).

## 4. Small things seen in the simulator
- Parent > More: the grey descriptions under each tile are cut off ("Student ID & co…", "Books & due dat…").
- Two app tests fail on the saved code (before today's changes): `test/leadership_bloc_test.dart` expects 5
  pending approvals and the sample data has 7. Update the test or the sample.
- Leftover folders in the app project (`_to_delete/`, `_claude_backup_*`) cause ~1,800 analyzer errors when
  running `flutter analyze` on the whole folder. Delete them, or analyze only `lib` and `test` (clean).
- The app project sits in an iCloud-synced folder; Xcode refuses to sign builds from there. Move it to a
  normal folder (for example `~/Developer`) before building.

## 5. Order of work for the developer
1. Per-person staff login (mobile + OTP) on the server, and the app login endpoints.
2. Live repository for **Parent** (most endpoints already exist).
3. Agree one address style for Teacher/Director; reuse the website's endpoints.
4. Teacher screens: payslips, advances, own biometric attendance, raise a request.
5. Parent biometric arrival/leave notifications (needs the device server, see `docs/biometric-attendance-report.md`).

## 6. Added on 11 Dec (Teacher/Parent app, sample data)
New repository methods the live adapter must implement: `loadMyPayslips`, `loadMyAdvances`, `requestSalaryAdvance`,
`loadMyPunches`, `loadMyRequests`, `raiseStaffRequest`, `loadGateEvents` (`lib/src/data/orison_repository.dart`).
Suggested server endpoints: `GET /api/hr/payslips?me`, `GET/POST /api/hr/advances?me`, `GET /api/biometric/my-punches`,
`GET/POST /api/director-approvals?raised_by=me` (same as the website's Raise a request), `GET /api/parent/students/{id}/gate-events`.

## 7. To do later (seen 14 Dec, app checked on web build)
Checked and working: My requests list refresh, short in/out times, teacher sees "Approved" after the Director decides.
Left for later:
1. Director Home says "7 approvals waiting" while Approvals says "9 requests waiting": Home does not count teacher requests.
2. Approve confirmation is titled "Approved request?"; should read "Approve request?".
3. The Director's typed decision note is not kept; the teacher always sees a fixed note ("Principal: Approved by the Principal.").
4. The Raise a request form sits partly over the list behind it (minor).
