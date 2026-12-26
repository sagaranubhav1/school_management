import 'package:uuid/uuid.dart';

import '../domain/entities/enums.dart';
import '../domain/entities/models.dart';

class CampusStore {
  CampusStore.seeded() {
    _seed();
  }

  static const institution = 'Northbridge Academy & College';
  static const academicYear = '2026–27';

  final _uuid = const Uuid();
  final users = <AppUser>[];
  final students = <Student>[];
  final staff = <StaffMember>[];
  final admissions = <AdmissionApplication>[];
  final attendance = <AttendanceRecord>[];
  final timetable = <TimetableSlot>[];
  final courses = <Course>[];
  final assignments = <Assignment>[];
  final grades = <GradeEntry>[];
  final exams = <Exam>[];
  final invoices = <FeeInvoice>[];
  final books = <LibraryBook>[];
  final loans = <LibraryLoan>[];
  final routes = <TransportRoute>[];
  final rooms = <HostelRoom>[];
  final health = <HealthRecord>[];
  final incidents = <BehaviorIncident>[];
  final notices = <Notice>[];
  final messages = <CampusMessage>[];
  final events = <CalendarEvent>[];
  final leaves = <LeaveRequest>[];
  final inventory = <InventoryItem>[];
  final visitors = <VisitorLog>[];
  final placements = <Placement>[];
  final alumni = <AlumniProfile>[];
  final payroll = <PayrollRecord>[];
  final audit = <AuditEntry>[];
  final consents = <ConsentForm>[];
  final meetings = <MeetingSlot>[];
  final meals = <MealItem>[];
  final notifications = <CampusNotification>[];
  final registeredCourseIds = <String, List<String>>{};
  final appliedPlacements = <String, Set<String>>{};

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  AppUser? authenticate(String email, String password) {
    for (final user in users) {
      if (user.email.toLowerCase() == email.trim().toLowerCase() &&
          user.password == password) {
        return user;
      }
    }
    return null;
  }

  Student studentById(String id) => students.firstWhere((s) => s.id == id);

  Student? findStudent(String id) {
    for (final student in students) {
      if (student.id == id) return student;
    }
    return null;
  }

  List<Student> studentsFor(AppUser user) {
    if (user.role == UserRole.student && user.studentId != null) {
      return students.where((s) => s.id == user.studentId).toList();
    }
    if (user.role == UserRole.parent) {
      return students
          .where((s) => user.linkedStudentIds.contains(s.id))
          .toList();
    }
    if (user.role == UserRole.teacher) {
      return students
          .where(
            (s) =>
                s.program == 'Grade 10' || s.program == 'B.Sc Computer Science',
          )
          .toList();
    }
    return List.of(students);
  }

  void markAttendance({
    required String studentId,
    required AttendanceStatus status,
    required String actor,
    String period = 'Homeroom',
    String subject = 'Homeroom',
  }) {
    final existing = attendance.indexWhere(
      (r) =>
          r.studentId == studentId &&
          r.period == period &&
          r.date.year == today.year &&
          r.date.month == today.month &&
          r.date.day == today.day,
    );
    if (existing >= 0) {
      attendance[existing] = attendance[existing].copyWith(status: status);
    } else {
      attendance.add(
        AttendanceRecord(
          id: _uuid.v4(),
          studentId: studentId,
          date: today,
          period: period,
          subject: subject,
          status: status,
        ),
      );
    }
    _refreshAttendance(studentId);
    log(
      actor,
      'Marked $period attendance for ${studentById(studentId).name} as ${status.name}',
    );
  }

  void recordPayment({
    required String invoiceId,
    required double amount,
    required String actor,
  }) {
    final index = invoices.indexWhere((i) => i.id == invoiceId);
    if (index < 0) return;
    final invoice = invoices[index];
    final paid = (invoice.paid + amount).clamp(0, invoice.amount).toDouble();
    final status =
        paid >= invoice.amount
            ? InvoiceStatus.paid
            : paid > 0
            ? InvoiceStatus.partial
            : invoice.status;
    invoices[index] = invoice.copyWith(paid: paid, status: status);
    _refreshFeeDue(invoice.studentId);
    log(
      actor,
      'Recorded payment of ₹${amount.toStringAsFixed(0)} on ${invoice.title}',
    );
  }

  void submitAssignment(String assignmentId, String studentId, String actor) {
    final index = assignments.indexWhere((a) => a.id == assignmentId);
    if (index < 0) return;
    final assignment = assignments[index];
    if (assignment.submittedBy.contains(studentId)) return;
    assignments[index] = assignment.copyWith(
      submittedBy: [...assignment.submittedBy, studentId],
      status: AssignmentStatus.submitted,
    );
    log(actor, 'Submitted ${assignment.title}');
  }

  void gradeAssignment(
    String assignmentId,
    String studentId,
    int marks,
    String actor,
  ) {
    final index = assignments.indexWhere((a) => a.id == assignmentId);
    if (index < 0) return;
    final assignment = assignments[index];
    assignments[index] = assignment.copyWith(
      marks: {...assignment.marks, studentId: marks},
      status: AssignmentStatus.graded,
    );
    log(actor, 'Graded ${assignment.title} for ${studentById(studentId).name}');
  }

  void updateGrade(String gradeId, double marks, String actor) {
    final index = grades.indexWhere((g) => g.id == gradeId);
    if (index < 0) return;
    grades[index] = grades[index].copyWith(marks: marks);
    log(actor, 'Updated ${grades[index].assessment} marks');
  }

  void publishGrades(String actor) {
    for (var i = 0; i < grades.length; i++) {
      grades[i] = grades[i].copyWith(published: true);
    }
    log(actor, 'Published gradebook to students and families');
  }

  void issueBook(String bookId, String borrower, String actor) {
    final index = books.indexWhere((b) => b.id == bookId);
    if (index < 0 || books[index].available <= 0) return;
    final book = books[index];
    books[index] = book.copyWith(
      available: book.available - 1,
      status:
          book.available - 1 == 0 ? BookStatus.issued : BookStatus.available,
    );
    loans.add(
      LibraryLoan(
        id: _uuid.v4(),
        bookId: bookId,
        borrower: borrower,
        issuedOn: today,
        dueOn: today.add(const Duration(days: 14)),
        returned: false,
      ),
    );
    log(actor, 'Issued ${book.title} to $borrower');
  }

  void returnLoan(String loanId, String actor) {
    final index = loans.indexWhere((l) => l.id == loanId);
    if (index < 0 || loans[index].returned) return;
    loans[index] = loans[index].copyWith(returned: true);
    final bookIndex = books.indexWhere((b) => b.id == loans[index].bookId);
    if (bookIndex >= 0) {
      final book = books[bookIndex];
      books[bookIndex] = book.copyWith(
        available: book.available + 1,
        status: BookStatus.available,
      );
    }
    log(actor, 'Returned library loan $loanId');
  }

  void updateAdmission(String id, AdmissionStatus status, String actor) {
    final index = admissions.indexWhere((a) => a.id == id);
    if (index < 0) return;
    admissions[index] = admissions[index].copyWith(status: status);
    log(actor, 'Moved ${admissions[index].applicantName} to ${status.name}');
  }

  void addNotice(String title, String body, String audience, String actor) {
    notices.insert(
      0,
      Notice(
        id: _uuid.v4(),
        title: title,
        body: body,
        audience: audience,
        postedOn: DateTime.now(),
        pinned: false,
      ),
    );
    log(actor, 'Published notice: $title');
  }

  void sendMessage({
    required String from,
    required String to,
    required String body,
  }) {
    messages.add(
      CampusMessage(
        id: _uuid.v4(),
        threadId: '$from::$to',
        from: from,
        to: to,
        body: body,
        sentAt: DateTime.now(),
        unread: true,
      ),
    );
    log(from, 'Sent a message to $to');
  }

  void applyLeave({
    required String requester,
    required String role,
    required DateTime from,
    required DateTime to,
    required String reason,
  }) {
    leaves.insert(
      0,
      LeaveRequest(
        id: _uuid.v4(),
        requester: requester,
        role: role,
        from: from,
        to: to,
        reason: reason,
        status: LeaveStatus.pending,
      ),
    );
    log(requester, 'Applied for leave');
  }

  void decideLeave(String id, LeaveStatus status, String actor) {
    final index = leaves.indexWhere((l) => l.id == id);
    if (index < 0) return;
    leaves[index] = leaves[index].copyWith(status: status);
    log(actor, '${status.name} leave for ${leaves[index].requester}');
  }

  void registerCourse(String studentId, String courseId, String actor) {
    final current = registeredCourseIds.putIfAbsent(studentId, () => []);
    if (current.contains(courseId)) return;
    final index = courses.indexWhere((c) => c.id == courseId);
    if (index < 0 || courses[index].enrolled >= courses[index].seats) return;
    current.add(courseId);
    courses[index] = courses[index].copyWith(
      enrolled: courses[index].enrolled + 1,
    );
    log(actor, 'Registered for ${courses[index].title}');
  }

  void allocateHostel(String roomId, String studentName, String actor) {
    final index = rooms.indexWhere((r) => r.id == roomId);
    if (index < 0) return;
    final room = rooms[index];
    if (room.occupants.length >= room.capacity ||
        room.occupants.contains(studentName)) {
      return;
    }
    rooms[index] = room.copyWith(occupants: [...room.occupants, studentName]);
    final studentIndex = students.indexWhere((s) => s.name == studentName);
    if (studentIndex >= 0) {
      students[studentIndex] = students[studentIndex].copyWith(
        hostelRoom: '${room.block}-${room.number}',
      );
    }
    log(actor, 'Allocated ${room.block} ${room.number} to $studentName');
  }

  void checkInVisitor(String name, String purpose, String host, String actor) {
    visitors.insert(
      0,
      VisitorLog(
        id: _uuid.v4(),
        name: name,
        purpose: purpose,
        host: host,
        inTime: DateTime.now(),
      ),
    );
    log(actor, 'Checked in visitor $name');
  }

  void checkOutVisitor(String id, String actor) {
    final index = visitors.indexWhere((v) => v.id == id);
    if (index < 0) return;
    visitors[index] = visitors[index].copyWith(outTime: DateTime.now());
    log(actor, 'Checked out visitor ${visitors[index].name}');
  }

  void answerConsent(String id, bool granted, String actor) {
    final index = consents.indexWhere((c) => c.id == id);
    if (index < 0) return;
    consents[index] = consents[index].copyWith(
      answered: true,
      granted: granted,
    );
    log(actor, 'Answered consent ${consents[index].title}');
  }

  void bookMeeting(String id, String parentName, String actor) {
    final index = meetings.indexWhere((m) => m.id == id);
    if (index < 0 || meetings[index].bookedBy != null) return;
    meetings[index] = meetings[index].copyWith(bookedBy: parentName);
    log(actor, 'Booked meeting with ${meetings[index].teacher}');
  }

  void markNotificationsRead([Iterable<String>? ids]) {
    final selected = ids?.toSet();
    for (var i = 0; i < notifications.length; i++) {
      if (selected != null && !selected.contains(notifications[i].id)) continue;
      notifications[i] = notifications[i].copyWith(unread: false);
    }
  }

  void addIncident({
    required String studentId,
    required String category,
    required int points,
    required String note,
    required String actor,
  }) {
    incidents.insert(
      0,
      BehaviorIncident(
        id: _uuid.v4(),
        studentId: studentId,
        category: category,
        points: points,
        note: note,
        date: today,
        reportedBy: actor,
      ),
    );
    log(actor, 'Logged $category for ${studentById(studentId).name}');
  }

  void adjustInventory(String itemId, int delta, String actor) {
    final index = inventory.indexWhere((item) => item.id == itemId);
    if (index < 0) return;
    final item = inventory[index];
    final next = (item.quantity + delta).clamp(0, 9999);
    inventory[index] = item.copyWith(quantity: next);
    log(actor, 'Adjusted ${item.name} stock to $next');
  }

  void processPayroll(String payrollId, String actor) {
    final index = payroll.indexWhere((record) => record.id == payrollId);
    if (index < 0) return;
    payroll[index] = payroll[index].copyWith(status: 'Processed');
    log(actor, 'Processed payroll ${payroll[index].month}');
  }

  void applyPlacement(String placementId, String actor) {
    final index = placements.indexWhere((item) => item.id == placementId);
    if (index < 0 || placements[index].status == 'Closed') return;
    final applied = appliedPlacements.putIfAbsent(
      placementId,
      () => <String>{},
    );
    if (!applied.add(actor)) return;
    placements[index] = placements[index].copyWith(
      applicants: placements[index].applicants + 1,
    );
    log(actor, 'Applied to ${placements[index].company}');
  }

  bool hasAppliedPlacement(String placementId, String actor) {
    return appliedPlacements[placementId]?.contains(actor) ?? false;
  }

  void addAssignment({
    required String title,
    required String subject,
    required String program,
    required String section,
    required DateTime dueOn,
    required int maxMarks,
    required String description,
    required String actor,
  }) {
    assignments.insert(
      0,
      Assignment(
        id: _uuid.v4(),
        title: title,
        subject: subject,
        program: program,
        section: section,
        dueOn: dueOn,
        maxMarks: maxMarks,
        status: AssignmentStatus.assigned,
        description: description,
      ),
    );
    log(actor, 'Published assignment $title');
  }

  List<EarlyWarning> warnings() {
    return students.map((student) {
        final reasons = <String>[];
        var score = 12;
        if (student.attendancePct < 85) {
          score += 28;
          reasons.add('Attendance below 85%');
        }
        if (student.gpa < 6.5) {
          score += 24;
          reasons.add('GPA below 6.5');
        }
        if (student.feeDue > 20000) {
          score += 16;
          reasons.add('Fee balance overdue');
        }
        if (student.medicalAlert.isNotEmpty) {
          score += 8;
          reasons.add('Active medical alert');
        }
        final missing = assignments.where(
          (a) =>
              a.program == student.program &&
              a.section == student.section &&
              !a.submittedBy.contains(student.id) &&
              a.dueOn.isBefore(today),
        );
        if (missing.isNotEmpty) {
          score += 18;
          reasons.add('${missing.length} missing assignment(s)');
        }
        if (reasons.isEmpty) reasons.add('On track this term');
        final level =
            score >= 60
                ? RiskLevel.high
                : score >= 35
                ? RiskLevel.medium
                : RiskLevel.low;
        return EarlyWarning(
          studentId: student.id,
          score: score.clamp(0, 100),
          level: level,
          reasons: reasons,
        );
      }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
  }

  void log(String actor, String action) {
    audit.insert(
      0,
      AuditEntry(
        id: _uuid.v4(),
        actor: actor,
        action: action,
        at: DateTime.now(),
      ),
    );
  }

  void _refreshAttendance(String studentId) {
    final records = attendance.where((r) => r.studentId == studentId).toList();
    if (records.isEmpty) return;
    final present =
        records
            .where(
              (r) =>
                  r.status == AttendanceStatus.present ||
                  r.status == AttendanceStatus.late,
            )
            .length;
    final pct = present / records.length * 100;
    final index = students.indexWhere((s) => s.id == studentId);
    students[index] = students[index].copyWith(
      attendancePct: double.parse(pct.toStringAsFixed(1)),
    );
  }

  void _refreshFeeDue(String studentId) {
    final due = invoices
        .where((i) => i.studentId == studentId)
        .fold<double>(0, (sum, i) => sum + i.balance);
    final index = students.indexWhere((s) => s.id == studentId);
    students[index] = students[index].copyWith(feeDue: due);
  }

  void _seed() {
    users.addAll(const [
      AppUser(
        id: 'u-admin',
        name: 'Meera Kapoor',
        email: 'admin@atrium.campus',
        password: 'atrium',
        role: UserRole.admin,
        title: 'Principal',
      ),
      AppUser(
        id: 'u-teacher',
        name: 'Arjun Sen',
        email: 'teacher@atrium.campus',
        password: 'atrium',
        role: UserRole.teacher,
        title: 'Mathematics Faculty',
        staffId: 'stf-1',
      ),
      AppUser(
        id: 'u-student',
        name: 'Ananya Rao',
        email: 'student@atrium.campus',
        password: 'atrium',
        role: UserRole.student,
        title: 'Grade 10 A',
        studentId: 'stu-1',
      ),
      AppUser(
        id: 'u-parent',
        name: 'Priya Rao',
        email: 'parent@atrium.campus',
        password: 'atrium',
        role: UserRole.parent,
        title: 'Parent of Ananya & Kabir',
        linkedStudentIds: ['stu-1', 'stu-2'],
      ),
      AppUser(
        id: 'u-accounts',
        name: 'Rohit Malhotra',
        email: 'accounts@atrium.campus',
        password: 'atrium',
        role: UserRole.accountant,
        title: 'Finance Officer',
        staffId: 'stf-6',
      ),
      AppUser(
        id: 'u-library',
        name: 'Nisha Iyer',
        email: 'library@atrium.campus',
        password: 'atrium',
        role: UserRole.librarian,
        title: 'Head Librarian',
        staffId: 'stf-7',
      ),
    ]);

    students.addAll(const [
      Student(
        id: 'stu-1',
        admissionNo: 'NBA-24101',
        name: 'Ananya Rao',
        program: 'Grade 10',
        section: 'A',
        rollNo: '12',
        guardianName: 'Priya Rao',
        guardianPhone: '+91 98100 11001',
        email: 'ananya.rao@northbridge.edu',
        house: 'Sapphire',
        gpa: 8.7,
        attendancePct: 94.2,
        feeDue: 18500,
        bloodGroup: 'B+',
        medicalAlert: '',
        busRoute: 'Route 4 · Lakeview',
      ),
      Student(
        id: 'stu-2',
        admissionNo: 'NBA-24118',
        name: 'Kabir Rao',
        program: 'Grade 7',
        section: 'B',
        rollNo: '08',
        guardianName: 'Priya Rao',
        guardianPhone: '+91 98100 11001',
        email: 'kabir.rao@northbridge.edu',
        house: 'Sapphire',
        gpa: 7.9,
        attendancePct: 91.0,
        feeDue: 0,
        bloodGroup: 'O+',
        medicalAlert: 'Peanut allergy',
        busRoute: 'Route 4 · Lakeview',
      ),
      Student(
        id: 'stu-3',
        admissionNo: 'NBA-24044',
        name: 'Ishaan Mehta',
        program: 'Grade 10',
        section: 'A',
        rollNo: '04',
        guardianName: 'Neel Mehta',
        guardianPhone: '+91 98200 22002',
        email: 'ishaan.mehta@northbridge.edu',
        house: 'Emerald',
        gpa: 6.1,
        attendancePct: 78.4,
        feeDue: 42000,
        bloodGroup: 'A+',
        medicalAlert: '',
        hostelRoom: 'A-204',
      ),
      Student(
        id: 'stu-4',
        admissionNo: 'NBA-24051',
        name: 'Sara Khan',
        program: 'Grade 10',
        section: 'A',
        rollNo: '19',
        guardianName: 'Imran Khan',
        guardianPhone: '+91 98300 33003',
        email: 'sara.khan@northbridge.edu',
        house: 'Ruby',
        gpa: 9.1,
        attendancePct: 97.5,
        feeDue: 0,
        bloodGroup: 'AB+',
        medicalAlert: '',
      ),
      Student(
        id: 'stu-5',
        admissionNo: 'NBC-23012',
        name: 'Dev Patel',
        program: 'B.Sc Computer Science',
        section: 'Sem 3',
        rollNo: 'CS-12',
        guardianName: 'Hema Patel',
        guardianPhone: '+91 98400 44004',
        email: 'dev.patel@northbridge.edu',
        house: 'College',
        gpa: 7.4,
        attendancePct: 86.0,
        feeDue: 26000,
        bloodGroup: 'B-',
        medicalAlert: '',
        hostelRoom: 'C-110',
        creditsEarned: 48,
        creditsRequired: 120,
      ),
      Student(
        id: 'stu-6',
        admissionNo: 'NBC-23028',
        name: 'Myra Joshi',
        program: 'B.Sc Computer Science',
        section: 'Sem 3',
        rollNo: 'CS-21',
        guardianName: 'Amit Joshi',
        guardianPhone: '+91 98500 55005',
        email: 'myra.joshi@northbridge.edu',
        house: 'College',
        gpa: 8.9,
        attendancePct: 93.1,
        feeDue: 0,
        bloodGroup: 'O-',
        medicalAlert: '',
        creditsEarned: 52,
        creditsRequired: 120,
      ),
      Student(
        id: 'stu-7',
        admissionNo: 'NBC-23041',
        name: 'Rehan Ali',
        program: 'BBA',
        section: 'Sem 5',
        rollNo: 'BBA-07',
        guardianName: 'Farah Ali',
        guardianPhone: '+91 98600 66006',
        email: 'rehan.ali@northbridge.edu',
        house: 'College',
        gpa: 6.8,
        attendancePct: 81.2,
        feeDue: 15000,
        bloodGroup: 'A-',
        medicalAlert: 'Asthma',
        busRoute: 'Route 2 · City Center',
        creditsEarned: 78,
        creditsRequired: 132,
      ),
      Student(
        id: 'stu-8',
        admissionNo: 'NBA-24102',
        name: 'Tara Bose',
        program: 'Grade 10',
        section: 'A',
        rollNo: '22',
        guardianName: 'Ritu Bose',
        guardianPhone: '+91 98700 77007',
        email: 'tara.bose@northbridge.edu',
        house: 'Emerald',
        gpa: 8.2,
        attendancePct: 89.6,
        feeDue: 7500,
        bloodGroup: 'B+',
        medicalAlert: '',
      ),
    ]);

    staff.addAll(const [
      StaffMember(
        id: 'stf-1',
        name: 'Arjun Sen',
        role: 'Teacher',
        department: 'Mathematics',
        email: 'arjun.sen@northbridge.edu',
        phone: '+91 99000 10001',
        subjects: ['Mathematics', 'Statistics'],
        workloadHours: 22,
      ),
      StaffMember(
        id: 'stf-2',
        name: 'Leela Nair',
        role: 'Teacher',
        department: 'Sciences',
        email: 'leela.nair@northbridge.edu',
        phone: '+91 99000 10002',
        subjects: ['Physics', 'Computer Science'],
        workloadHours: 20,
      ),
      StaffMember(
        id: 'stf-3',
        name: 'Omar Farouk',
        role: 'Teacher',
        department: 'Humanities',
        email: 'omar.farouk@northbridge.edu',
        phone: '+91 99000 10003',
        subjects: ['English', 'History'],
        workloadHours: 18,
      ),
      StaffMember(
        id: 'stf-4',
        name: 'Kavya Reddy',
        role: 'Counsellor',
        department: 'Student Life',
        email: 'kavya.reddy@northbridge.edu',
        phone: '+91 99000 10004',
        subjects: [],
        workloadHours: 30,
      ),
      StaffMember(
        id: 'stf-5',
        name: 'Vikram Shah',
        role: 'Warden',
        department: 'Hostel',
        email: 'vikram.shah@northbridge.edu',
        phone: '+91 99000 10005',
        subjects: [],
        workloadHours: 40,
      ),
      StaffMember(
        id: 'stf-6',
        name: 'Rohit Malhotra',
        role: 'Accountant',
        department: 'Finance',
        email: 'accounts@atrium.campus',
        phone: '+91 99000 10006',
        subjects: [],
        workloadHours: 40,
      ),
      StaffMember(
        id: 'stf-7',
        name: 'Nisha Iyer',
        role: 'Librarian',
        department: 'Library',
        email: 'library@atrium.campus',
        phone: '+91 99000 10007',
        subjects: [],
        workloadHours: 36,
      ),
    ]);

    admissions.addAll([
      AdmissionApplication(
        id: 'adm-1',
        applicantName: 'Zara Ahmed',
        program: 'Grade 6',
        guardianName: 'Sana Ahmed',
        phone: '+91 98111 00001',
        status: AdmissionStatus.interview,
        score: 82,
        appliedOn: today.subtract(const Duration(days: 9)),
        notes: 'Strong language scores. Interview Friday.',
      ),
      AdmissionApplication(
        id: 'adm-2',
        applicantName: 'Neil Dsouza',
        program: 'B.Sc Computer Science',
        guardianName: 'Maria Dsouza',
        phone: '+91 98111 00002',
        status: AdmissionStatus.applied,
        score: 76,
        appliedOn: today.subtract(const Duration(days: 4)),
        notes: 'Documents pending verification.',
      ),
      AdmissionApplication(
        id: 'adm-3',
        applicantName: 'Aanya Gupta',
        program: 'Grade 11 Science',
        guardianName: 'Pooja Gupta',
        phone: '+91 98111 00003',
        status: AdmissionStatus.offered,
        score: 91,
        appliedOn: today.subtract(const Duration(days: 16)),
        notes: 'Offer valid until month end.',
      ),
      AdmissionApplication(
        id: 'adm-4',
        applicantName: 'Yusuf Ali',
        program: 'BBA',
        guardianName: 'Imtiaz Ali',
        phone: '+91 98111 00004',
        status: AdmissionStatus.enquiry,
        score: 0,
        appliedOn: today.subtract(const Duration(days: 1)),
        notes: 'Campus tour requested.',
      ),
      AdmissionApplication(
        id: 'adm-5',
        applicantName: 'Kiara Menon',
        program: 'Grade 9',
        guardianName: 'Lakshmi Menon',
        phone: '+91 98111 00005',
        status: AdmissionStatus.waitlisted,
        score: 79,
        appliedOn: today.subtract(const Duration(days: 12)),
        notes: 'Waitlist position 2.',
      ),
    ]);

    for (final student in students) {
      for (var i = 1; i <= 8; i++) {
        final date = today.subtract(Duration(days: i));
        if (date.weekday >= 6) continue;
        final status =
            student.attendancePct < 80 && i.isEven
                ? AttendanceStatus.absent
                : student.attendancePct < 90 && i == 3
                ? AttendanceStatus.late
                : AttendanceStatus.present;
        attendance.add(
          AttendanceRecord(
            id: 'att-${student.id}-$i',
            studentId: student.id,
            date: date,
            period: 'Homeroom',
            subject: 'Homeroom',
            status: status,
          ),
        );
      }
    }

    const days = [1, 2, 3, 4, 5];
    const schedules = <
      (String, String, List<(String, String, String, String, String, String)>)
    >[
      (
        'Grade 10',
        'A',
        [
          ('P1', '08:30', '09:15', 'Mathematics', 'Arjun Sen', 'B-12'),
          ('P2', '09:20', '10:05', 'Physics', 'Leela Nair', 'Lab 2'),
          ('P3', '10:20', '11:05', 'English', 'Omar Farouk', 'A-04'),
          ('P4', '11:10', '11:55', 'Computer Science', 'Leela Nair', 'Lab 1'),
          ('P5', '12:40', '13:25', 'History', 'Omar Farouk', 'A-07'),
        ],
      ),
      (
        'Grade 7',
        'B',
        [
          ('P1', '08:30', '09:15', 'English', 'Omar Farouk', 'C-02'),
          ('P2', '09:20', '10:05', 'Mathematics', 'Arjun Sen', 'C-02'),
          ('P3', '10:20', '11:05', 'Science', 'Leela Nair', 'Lab 3'),
          ('P4', '11:10', '11:55', 'Social Studies', 'Omar Farouk', 'C-02'),
          (
            'P5',
            '12:40',
            '13:25',
            'Physical Education',
            'Kavya Reddy',
            'Ground',
          ),
        ],
      ),
      (
        'B.Sc Computer Science',
        'Sem 3',
        [
          ('P1', '09:00', '10:00', 'Data Structures', 'Leela Nair', 'Lab 1'),
          ('P2', '10:10', '11:10', 'Discrete Mathematics', 'Arjun Sen', 'D-11'),
          ('P3', '11:20', '12:20', 'Database Systems', 'Leela Nair', 'Lab 1'),
          ('P4', '13:10', '14:10', 'Seminar', 'Leela Nair', 'D-04'),
        ],
      ),
      (
        'BBA',
        'Sem 5',
        [
          (
            'P1',
            '09:00',
            '10:00',
            'Strategic Management',
            'Omar Farouk',
            'E-03',
          ),
          ('P2', '10:10', '11:10', 'Business Analytics', 'Arjun Sen', 'E-03'),
          ('P3', '11:20', '12:20', 'Marketing', 'Omar Farouk', 'E-05'),
        ],
      ),
    ];
    for (final schedule in schedules) {
      for (final day in days) {
        for (final period in schedule.$3) {
          timetable.add(
            TimetableSlot(
              id: 'tt-${schedule.$1}-${schedule.$2}-$day-${period.$1}',
              weekday: day,
              period: period.$1,
              start: period.$2,
              end: period.$3,
              subject: period.$4,
              teacher: period.$5,
              room: period.$6,
              program: schedule.$1,
              section: schedule.$2,
            ),
          );
        }
      }
    }

    courses.addAll(const [
      Course(
        id: 'crs-1',
        code: 'CS301',
        title: 'Data Structures',
        program: 'B.Sc Computer Science',
        credits: 4,
        teacher: 'Leela Nair',
        seats: 40,
        enrolled: 36,
        prerequisite: 'CS201',
      ),
      Course(
        id: 'crs-2',
        code: 'CS314',
        title: 'Database Systems',
        program: 'B.Sc Computer Science',
        credits: 4,
        teacher: 'Leela Nair',
        seats: 40,
        enrolled: 40,
        prerequisite: 'CS210',
      ),
      Course(
        id: 'crs-3',
        code: 'MA220',
        title: 'Discrete Mathematics',
        program: 'B.Sc Computer Science',
        credits: 3,
        teacher: 'Arjun Sen',
        seats: 45,
        enrolled: 38,
        prerequisite: 'None',
      ),
      Course(
        id: 'crs-4',
        code: 'BB510',
        title: 'Strategic Management',
        program: 'BBA',
        credits: 3,
        teacher: 'Omar Farouk',
        seats: 50,
        enrolled: 41,
        prerequisite: 'BB310',
      ),
    ]);
    registeredCourseIds['stu-5'] = ['crs-1', 'crs-3'];
    registeredCourseIds['stu-6'] = ['crs-1', 'crs-2', 'crs-3'];

    assignments.addAll([
      Assignment(
        id: 'asg-1',
        title: 'Quadratic equations problem set',
        subject: 'Mathematics',
        program: 'Grade 10',
        section: 'A',
        dueOn: today.add(const Duration(days: 2)),
        maxMarks: 20,
        status: AssignmentStatus.assigned,
        description: 'Complete exercises 4.1 to 4.4 and show working.',
        submittedBy: const ['stu-4'],
      ),
      Assignment(
        id: 'asg-2',
        title: 'Lab report: refraction',
        subject: 'Physics',
        program: 'Grade 10',
        section: 'A',
        dueOn: today.subtract(const Duration(days: 1)),
        maxMarks: 25,
        status: AssignmentStatus.submitted,
        description: 'Submit the lab notebook scan and conclusion.',
        submittedBy: const ['stu-1', 'stu-4', 'stu-8'],
      ),
      Assignment(
        id: 'asg-3',
        title: 'Normalisation worksheet',
        subject: 'Database Systems',
        program: 'B.Sc Computer Science',
        section: 'Sem 3',
        dueOn: today.add(const Duration(days: 4)),
        maxMarks: 30,
        status: AssignmentStatus.assigned,
        description: 'Normalise the given schema to 3NF.',
        submittedBy: const ['stu-6'],
      ),
    ]);

    grades.addAll(const [
      GradeEntry(
        id: 'gr-1',
        studentId: 'stu-1',
        subject: 'Mathematics',
        assessment: 'Unit Test 2',
        marks: 42,
        maxMarks: 50,
        published: true,
      ),
      GradeEntry(
        id: 'gr-2',
        studentId: 'stu-1',
        subject: 'Physics',
        assessment: 'Unit Test 2',
        marks: 39,
        maxMarks: 50,
        published: true,
      ),
      GradeEntry(
        id: 'gr-3',
        studentId: 'stu-1',
        subject: 'English',
        assessment: 'Essay',
        marks: 18,
        maxMarks: 20,
        published: true,
      ),
      GradeEntry(
        id: 'gr-4',
        studentId: 'stu-3',
        subject: 'Mathematics',
        assessment: 'Unit Test 2',
        marks: 24,
        maxMarks: 50,
        published: true,
      ),
      GradeEntry(
        id: 'gr-5',
        studentId: 'stu-4',
        subject: 'Mathematics',
        assessment: 'Unit Test 2',
        marks: 48,
        maxMarks: 50,
        published: true,
      ),
      GradeEntry(
        id: 'gr-6',
        studentId: 'stu-5',
        subject: 'Data Structures',
        assessment: 'Midterm',
        marks: 31,
        maxMarks: 50,
        published: false,
      ),
      GradeEntry(
        id: 'gr-7',
        studentId: 'stu-8',
        subject: 'Mathematics',
        assessment: 'Unit Test 2',
        marks: 36,
        maxMarks: 50,
        published: true,
      ),
    ]);

    exams.addAll([
      Exam(
        id: 'ex-1',
        title: 'Midterm',
        subject: 'Mathematics',
        program: 'Grade 10',
        date: today.add(const Duration(days: 8)),
        room: 'Hall A',
        durationMins: 90,
      ),
      Exam(
        id: 'ex-2',
        title: 'Midterm',
        subject: 'Physics',
        program: 'Grade 10',
        date: today.add(const Duration(days: 10)),
        room: 'Hall A',
        durationMins: 90,
      ),
      Exam(
        id: 'ex-3',
        title: 'End Semester',
        subject: 'Data Structures',
        program: 'B.Sc Computer Science',
        date: today.add(const Duration(days: 21)),
        room: 'Lab 1',
        durationMins: 180,
      ),
    ]);

    invoices.addAll([
      FeeInvoice(
        id: 'inv-1',
        studentId: 'stu-1',
        title: 'Term 2 tuition',
        amount: 45000,
        paid: 26500,
        dueOn: today.add(const Duration(days: 6)),
        status: InvoiceStatus.partial,
        head: 'Tuition',
      ),
      FeeInvoice(
        id: 'inv-2',
        studentId: 'stu-2',
        title: 'Term 2 tuition',
        amount: 38000,
        paid: 38000,
        dueOn: today.subtract(const Duration(days: 10)),
        status: InvoiceStatus.paid,
        head: 'Tuition',
      ),
      FeeInvoice(
        id: 'inv-3',
        studentId: 'stu-3',
        title: 'Term 2 tuition + hostel',
        amount: 72000,
        paid: 30000,
        dueOn: today.subtract(const Duration(days: 3)),
        status: InvoiceStatus.overdue,
        head: 'Tuition',
      ),
      FeeInvoice(
        id: 'inv-4',
        studentId: 'stu-5',
        title: 'Semester 3 fees',
        amount: 86000,
        paid: 60000,
        dueOn: today.add(const Duration(days: 12)),
        status: InvoiceStatus.partial,
        head: 'Tuition',
      ),
      FeeInvoice(
        id: 'inv-5',
        studentId: 'stu-7',
        title: 'Semester 5 fees',
        amount: 64000,
        paid: 49000,
        dueOn: today.add(const Duration(days: 2)),
        status: InvoiceStatus.due,
        head: 'Tuition',
      ),
      FeeInvoice(
        id: 'inv-6',
        studentId: 'stu-8',
        title: 'Transport Term 2',
        amount: 7500,
        paid: 0,
        dueOn: today.add(const Duration(days: 5)),
        status: InvoiceStatus.due,
        head: 'Transport',
      ),
    ]);

    books.addAll(const [
      LibraryBook(
        id: 'bk-1',
        title: 'A Brief History of Time',
        author: 'Stephen Hawking',
        isbn: '9780553380163',
        category: 'Science',
        copies: 4,
        available: 2,
        status: BookStatus.available,
      ),
      LibraryBook(
        id: 'bk-2',
        title: 'Clean Architecture',
        author: 'Robert C. Martin',
        isbn: '9780134494166',
        category: 'Computing',
        copies: 3,
        available: 1,
        status: BookStatus.available,
      ),
      LibraryBook(
        id: 'bk-3',
        title: 'The Namesake',
        author: 'Jhumpa Lahiri',
        isbn: '9780618485222',
        category: 'Fiction',
        copies: 5,
        available: 5,
        status: BookStatus.available,
      ),
      LibraryBook(
        id: 'bk-4',
        title: 'NCERT Mathematics X',
        author: 'NCERT',
        isbn: '9788174506344',
        category: 'Textbook',
        copies: 40,
        available: 11,
        status: BookStatus.available,
      ),
      LibraryBook(
        id: 'bk-5',
        title: 'Sapiens',
        author: 'Yuval Noah Harari',
        isbn: '9780062316097',
        category: 'History',
        copies: 2,
        available: 0,
        status: BookStatus.issued,
      ),
    ]);

    loans.addAll([
      LibraryLoan(
        id: 'ln-1',
        bookId: 'bk-2',
        borrower: 'Dev Patel',
        issuedOn: today.subtract(const Duration(days: 6)),
        dueOn: today.add(const Duration(days: 8)),
        returned: false,
      ),
      LibraryLoan(
        id: 'ln-2',
        bookId: 'bk-5',
        borrower: 'Ananya Rao',
        issuedOn: today.subtract(const Duration(days: 16)),
        dueOn: today.subtract(const Duration(days: 2)),
        returned: false,
      ),
    ]);

    routes.addAll(const [
      TransportRoute(
        id: 'rt-1',
        name: 'Route 4 · Lakeview',
        vehicle: 'NB-04',
        driver: 'Suresh Pal',
        phone: '+91 90000 40004',
        stops: ['Lakeview Gate', 'Maple Cross', 'Campus North'],
        riders: 28,
        capacity: 36,
        eta: '07:42',
      ),
      TransportRoute(
        id: 'rt-2',
        name: 'Route 2 · City Center',
        vehicle: 'NB-02',
        driver: 'Imran Qureshi',
        phone: '+91 90000 40002',
        stops: ['City Center', 'Metro Plaza', 'Campus East'],
        riders: 31,
        capacity: 36,
        eta: '07:55',
      ),
    ]);

    rooms.addAll([
      const HostelRoom(
        id: 'hr-1',
        block: 'A',
        number: '204',
        capacity: 2,
        occupants: ['Ishaan Mehta'],
        warden: 'Vikram Shah',
      ),
      const HostelRoom(
        id: 'hr-2',
        block: 'A',
        number: '210',
        capacity: 2,
        occupants: [],
        warden: 'Vikram Shah',
      ),
      const HostelRoom(
        id: 'hr-3',
        block: 'C',
        number: '110',
        capacity: 3,
        occupants: ['Dev Patel'],
        warden: 'Vikram Shah',
      ),
    ]);

    health.addAll([
      HealthRecord(
        id: 'hl-1',
        studentId: 'stu-2',
        condition: 'Peanut allergy',
        allergies: 'Peanuts, tree nuts',
        lastVisit: today.subtract(const Duration(days: 20)),
        nurseNote: 'EpiPen in clinic. Teachers notified.',
        immunizations: const ['MMR', 'Tdap', 'Hepatitis B'],
      ),
      HealthRecord(
        id: 'hl-2',
        studentId: 'stu-7',
        condition: 'Asthma',
        allergies: 'Dust',
        lastVisit: today.subtract(const Duration(days: 11)),
        nurseNote: 'Inhaler with student. Avoid dusty labs.',
        immunizations: const ['MMR', 'COVID booster'],
      ),
      HealthRecord(
        id: 'hl-3',
        studentId: 'stu-1',
        condition: 'None',
        allergies: 'None',
        lastVisit: today.subtract(const Duration(days: 40)),
        nurseNote: 'Annual screening complete.',
        immunizations: const ['MMR', 'Tdap', 'HPV 1'],
      ),
      HealthRecord(
        id: 'hl-4',
        studentId: 'stu-3',
        condition: 'None',
        allergies: 'None',
        lastVisit: today.subtract(const Duration(days: 18)),
        nurseNote: 'Hostel resident screening complete.',
        immunizations: const ['MMR', 'Tdap'],
      ),
      HealthRecord(
        id: 'hl-5',
        studentId: 'stu-4',
        condition: 'None',
        allergies: 'None',
        lastVisit: today.subtract(const Duration(days: 22)),
        nurseNote: 'Vision screening normal.',
        immunizations: const ['MMR', 'HPV 1'],
      ),
    ]);

    incidents.addAll([
      BehaviorIncident(
        id: 'bh-1',
        studentId: 'stu-3',
        category: 'Late to class',
        points: -2,
        note: 'Arrived 12 minutes late to Physics.',
        date: today.subtract(const Duration(days: 2)),
        reportedBy: 'Leela Nair',
      ),
      BehaviorIncident(
        id: 'bh-2',
        studentId: 'stu-4',
        category: 'Peer mentoring',
        points: 5,
        note: 'Supported classmates during lab.',
        date: today.subtract(const Duration(days: 3)),
        reportedBy: 'Arjun Sen',
      ),
      BehaviorIncident(
        id: 'bh-3',
        studentId: 'stu-1',
        category: 'House captaincy',
        points: 4,
        note: 'Led Sapphire assembly.',
        date: today.subtract(const Duration(days: 6)),
        reportedBy: 'Kavya Reddy',
      ),
    ]);

    notices.addAll([
      Notice(
        id: 'nt-1',
        title: 'Midterm timetable published',
        body:
            'Grade 10 midterms begin next week. Hall tickets are available on the exams page.',
        audience: 'Everyone',
        postedOn: today.subtract(const Duration(days: 1)),
        pinned: true,
      ),
      Notice(
        id: 'nt-2',
        title: 'Fee reminder for Term 2',
        body:
            'Please clear outstanding balances before the 5th to avoid late fees.',
        audience: 'Parents',
        postedOn: today.subtract(const Duration(days: 2)),
        pinned: false,
      ),
      Notice(
        id: 'nt-3',
        title: 'Library extended hours',
        body: 'The library will stay open until 8 pm during exam fortnight.',
        audience: 'Students',
        postedOn: today.subtract(const Duration(days: 3)),
        pinned: false,
      ),
    ]);

    messages.addAll([
      CampusMessage(
        id: 'msg-1',
        threadId: 't1',
        from: 'Arjun Sen',
        to: 'Priya Rao',
        body:
            'Ananya did well in the unit test. Please review the quadratic set this weekend.',
        sentAt: DateTime.now().subtract(const Duration(hours: 5)),
        unread: true,
      ),
      CampusMessage(
        id: 'msg-2',
        threadId: 't2',
        from: 'Front Office',
        to: 'Meera Kapoor',
        body: 'Two admission interviews confirmed for Friday.',
        sentAt: DateTime.now().subtract(const Duration(hours: 9)),
        unread: true,
      ),
      CampusMessage(
        id: 'msg-3',
        threadId: 't1',
        from: 'Priya Rao',
        to: 'Arjun Sen',
        body: 'Thank you. We will go through the quadratic set on Saturday.',
        sentAt: DateTime.now().subtract(const Duration(hours: 3)),
        unread: true,
      ),
      CampusMessage(
        id: 'msg-4',
        threadId: 't3',
        from: 'Nisha Iyer',
        to: 'Ananya Rao',
        body: 'Sapiens is overdue. Please return it to the library desk.',
        sentAt: DateTime.now().subtract(const Duration(hours: 7)),
        unread: true,
      ),
      CampusMessage(
        id: 'msg-5',
        threadId: 't4',
        from: 'Rohit Malhotra',
        to: 'Priya Rao',
        body: 'Term 2 tuition for Ananya still has an open balance of ₹18,500.',
        sentAt: DateTime.now().subtract(const Duration(hours: 11)),
        unread: true,
      ),
      CampusMessage(
        id: 'msg-6',
        threadId: 't5',
        from: 'Meera Kapoor',
        to: 'Rohit Malhotra',
        body:
            'Please share the overdue fee list before Friday’s leadership review.',
        sentAt: DateTime.now().subtract(const Duration(hours: 4)),
        unread: true,
      ),
    ]);

    events.addAll([
      CalendarEvent(
        id: 'ev-1',
        title: 'Parent-teacher meetings',
        date: today.add(const Duration(days: 5)),
        kind: 'Meeting',
        location: 'Seminar Hall',
      ),
      CalendarEvent(
        id: 'ev-2',
        title: 'Science exhibition',
        date: today.add(const Duration(days: 12)),
        kind: 'Event',
        location: 'Atrium Lawn',
      ),
      CalendarEvent(
        id: 'ev-3',
        title: 'Midterm Mathematics',
        date: today.add(const Duration(days: 8)),
        kind: 'Exam',
        location: 'Hall A',
      ),
      CalendarEvent(
        id: 'ev-4',
        title: 'Founders Day',
        date: today.add(const Duration(days: 18)),
        kind: 'Holiday',
        location: 'Campus',
      ),
    ]);

    leaves.addAll([
      LeaveRequest(
        id: 'lv-1',
        requester: 'Omar Farouk',
        role: 'Teacher',
        from: today.add(const Duration(days: 3)),
        to: today.add(const Duration(days: 3)),
        reason: 'Medical appointment',
        status: LeaveStatus.pending,
      ),
      LeaveRequest(
        id: 'lv-2',
        requester: 'Ananya Rao',
        role: 'Student',
        from: today.add(const Duration(days: 1)),
        to: today.add(const Duration(days: 1)),
        reason: 'Family function',
        status: LeaveStatus.pending,
      ),
    ]);

    inventory.addAll(const [
      InventoryItem(
        id: 'invt-1',
        name: 'Lab coats',
        category: 'Science',
        quantity: 18,
        location: 'Lab store',
        reorderAt: 20,
      ),
      InventoryItem(
        id: 'invt-2',
        name: 'A4 paper reams',
        category: 'Office',
        quantity: 64,
        location: 'Admin store',
        reorderAt: 20,
      ),
      InventoryItem(
        id: 'invt-3',
        name: 'Football kits',
        category: 'Sports',
        quantity: 9,
        location: 'Sports room',
        reorderAt: 8,
      ),
      InventoryItem(
        id: 'invt-4',
        name: 'Projectors',
        category: 'IT',
        quantity: 3,
        location: 'IT cage',
        reorderAt: 2,
      ),
    ]);

    visitors.addAll([
      VisitorLog(
        id: 'vs-1',
        name: 'Rakesh Jain',
        purpose: 'Vendor meeting',
        host: 'Rohit Malhotra',
        inTime: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      VisitorLog(
        id: 'vs-2',
        name: 'Sana Ahmed',
        purpose: 'Admission interview',
        host: 'Front Office',
        inTime: DateTime.now().subtract(const Duration(hours: 3)),
        outTime: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ]);

    placements.addAll(const [
      Placement(
        id: 'pl-1',
        company: 'Nimbus Labs',
        role: 'Software Engineer Intern',
        packageLpa: 8.5,
        status: 'Open',
        applicants: 42,
      ),
      Placement(
        id: 'pl-2',
        company: 'Harbor & Co',
        role: 'Business Analyst',
        packageLpa: 7.2,
        status: 'Interviewing',
        applicants: 28,
      ),
      Placement(
        id: 'pl-3',
        company: 'Northwind Health',
        role: 'Data Analyst',
        packageLpa: 9.0,
        status: 'Closed',
        applicants: 51,
      ),
    ]);

    alumni.addAll(const [
      AlumniProfile(
        id: 'al-1',
        name: 'Aditi Sharma',
        batch: '2022',
        program: 'B.Sc Computer Science',
        currentRole: 'SDE, Helio',
        city: 'Bengaluru',
      ),
      AlumniProfile(
        id: 'al-2',
        name: 'Kunal Verma',
        batch: '2021',
        program: 'BBA',
        currentRole: 'Consultant, Meridian',
        city: 'Mumbai',
      ),
      AlumniProfile(
        id: 'al-3',
        name: 'Hana Iqbal',
        batch: '2020',
        program: 'Grade 12',
        currentRole: 'Medical student',
        city: 'Hyderabad',
      ),
    ]);

    payroll.addAll(const [
      PayrollRecord(
        id: 'pay-1',
        staffId: 'stf-1',
        month: 'December 2026',
        gross: 92000,
        deductions: 8400,
        status: 'Processed',
      ),
      PayrollRecord(
        id: 'pay-2',
        staffId: 'stf-2',
        month: 'December 2026',
        gross: 88000,
        deductions: 7900,
        status: 'Processed',
      ),
      PayrollRecord(
        id: 'pay-3',
        staffId: 'stf-6',
        month: 'December 2026',
        gross: 76000,
        deductions: 6800,
        status: 'Pending',
      ),
    ]);

    consents.addAll(const [
      ConsentForm(
        id: 'cn-1',
        title: 'Science exhibition photo consent',
        studentId: 'stu-1',
        answered: false,
        granted: false,
      ),
      ConsentForm(
        id: 'cn-2',
        title: 'Local field trip · Grade 7',
        studentId: 'stu-2',
        answered: true,
        granted: true,
      ),
    ]);

    meetings.addAll([
      MeetingSlot(
        id: 'mt-1',
        teacher: 'Arjun Sen',
        when: today.add(const Duration(days: 5, hours: 16)),
        mode: 'In person',
        bookedBy: null,
      ),
      MeetingSlot(
        id: 'mt-2',
        teacher: 'Leela Nair',
        when: today.add(const Duration(days: 5, hours: 17)),
        mode: 'Online',
        bookedBy: 'Priya Rao',
      ),
      MeetingSlot(
        id: 'mt-3',
        teacher: 'Omar Farouk',
        when: today.add(const Duration(days: 6, hours: 15)),
        mode: 'In person',
        bookedBy: null,
      ),
    ]);

    meals.addAll(const [
      MealItem(
        day: 'Monday',
        breakfast: 'Poha & fruit',
        lunch: 'Dal, rice, sabzi',
        snack: 'Sprouts chaat',
      ),
      MealItem(
        day: 'Tuesday',
        breakfast: 'Idli sambar',
        lunch: 'Rajma chawal',
        snack: 'Banana bread',
      ),
      MealItem(
        day: 'Wednesday',
        breakfast: 'Vegetable upma',
        lunch: 'Paneer, roti, salad',
        snack: 'Corn cups',
      ),
      MealItem(
        day: 'Thursday',
        breakfast: 'Paratha & curd',
        lunch: 'Chole, rice',
        snack: 'Fruit bowl',
      ),
      MealItem(
        day: 'Friday',
        breakfast: 'Oats & eggs',
        lunch: 'Khichdi & kadhi',
        snack: 'Sandwich',
      ),
    ]);

    notifications.addAll([
      CampusNotification(
        id: 'nf-1',
        title: 'Attendance alert',
        body: 'Ishaan Mehta is below the 85% attendance threshold.',
        at: DateTime.now().subtract(const Duration(hours: 2)),
        unread: true,
      ),
      CampusNotification(
        id: 'nf-2',
        title: 'Fee overdue',
        body: 'Term 2 invoice for Ishaan Mehta is overdue.',
        at: DateTime.now().subtract(const Duration(hours: 6)),
        unread: true,
      ),
      CampusNotification(
        id: 'nf-3',
        title: 'Library overdue',
        body: 'Sapiens issued to Ananya Rao is 2 days overdue.',
        at: DateTime.now().subtract(const Duration(hours: 8)),
        unread: true,
      ),
    ]);

    audit.addAll([
      AuditEntry(
        id: 'au-1',
        actor: 'System',
        action: 'Campus data loaded for $academicYear',
        at: DateTime.now().subtract(const Duration(hours: 10)),
      ),
    ]);
  }
}
