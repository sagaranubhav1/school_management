# Atrium

Atrium is a next-generation campus operating system for schools and colleges. One Flutter codebase runs on **web, Android, iOS, macOS, Windows, and Linux**.

It combines the workflows found in products such as PowerSchool, Infinite Campus, Classter, Fedena, and Blackbaud into a single student record, with role-specific experiences for administrators, teachers, students, parents, finance, and library staff.

## Run

```bash
flutter pub get
flutter run -d chrome
flutter run -d android
flutter run -d ios
flutter run -d macos
flutter run -d windows
flutter run -d linux
```

## Demo accounts

Password for every account: `atrium`

| Role | Email |
| --- | --- |
| Administrator | `admin@atrium.campus` |
| Teacher | `teacher@atrium.campus` |
| Student | `student@atrium.campus` |
| Parent | `parent@atrium.campus` |
| Accountant | `accounts@atrium.campus` |
| Librarian | `library@atrium.campus` |

## Architecture

The app follows **Clean Architecture**, **SOLID**, and **Riverpod** state management.

```
lib/
  core/          theme, routing, widgets, DI
  domain/        entities, repository contracts, use cases
  data/          local campus store and repository implementations
  features/      role-aware screens
```

- **Domain** has no Flutter imports.
- **Presentation** depends on use cases and repository abstractions.
- **Riverpod** wires implementations at the edges.
- A local in-memory store powers the demo. Swap `CampusRepositoryImpl` for an API client without rewriting screens.

## Modules

- Role dashboards and early-warning scores
- Student and staff records, admissions pipeline
- Attendance, timetable, courses, assignments, gradebook, exams
- Fees, receipts, and family payments
- Library, transport, hostel, health, canteen
- Behaviour, leave, notices, messages, calendar, meetings, consents
- Inventory, gate/visitors, HR & payroll
- Placements, alumni, reports, and audit trail

## Design

Each role sees only the modules it needs. Teachers get fast attendance, parents get a family overview, and administrators get dense operational views. The layout adapts from a mobile bottom bar to a desktop sidebar.

Typography uses **Inter** for UI text and **Plus Jakarta Sans** for headings, both SIL Open Font License fonts bundled in `assets/fonts`. Icons are **Material Symbols** from Google Fonts, Apache License 2.0. Fonts ship with the app so web, Android, and iOS render the same without a network fetch.
