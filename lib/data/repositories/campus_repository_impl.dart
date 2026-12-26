import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import '../../domain/repositories/campus_repository.dart';
import '../campus_store.dart';

class CampusRepositoryImpl implements CampusRepository {
  CampusRepositoryImpl(this._store);

  final CampusStore _store;

  @override
  List<Student> students() => List.of(_store.students);

  @override
  List<Student> studentsFor(AppUser user) => _store.studentsFor(user);

  @override
  Student studentById(String id) => _store.studentById(id);

  @override
  Student? findStudent(String id) => _store.findStudent(id);

  @override
  List<StaffMember> staff() => List.of(_store.staff);

  @override
  List<AdmissionApplication> admissions() => List.of(_store.admissions);

  @override
  List<AttendanceRecord> attendance() => List.of(_store.attendance);

  @override
  List<TimetableSlot> timetable() => List.of(_store.timetable);

  @override
  List<Course> courses() => List.of(_store.courses);

  @override
  List<Assignment> assignments() => List.of(_store.assignments);

  @override
  List<GradeEntry> grades() => List.of(_store.grades);

  @override
  List<Exam> exams() => List.of(_store.exams);

  @override
  List<FeeInvoice> invoices() => List.of(_store.invoices);

  @override
  List<LibraryBook> books() => List.of(_store.books);

  @override
  List<LibraryLoan> loans() => List.of(_store.loans);

  @override
  List<TransportRoute> routes() => List.of(_store.routes);

  @override
  List<HostelRoom> rooms() => List.of(_store.rooms);

  @override
  List<HealthRecord> health() => List.of(_store.health);

  @override
  List<BehaviorIncident> incidents() => List.of(_store.incidents);

  @override
  List<Notice> notices() => List.of(_store.notices);

  @override
  List<CampusMessage> messages() => List.of(_store.messages);

  @override
  List<CalendarEvent> events() => List.of(_store.events);

  @override
  List<LeaveRequest> leaves() => List.of(_store.leaves);

  @override
  List<InventoryItem> inventory() => List.of(_store.inventory);

  @override
  List<VisitorLog> visitors() => List.of(_store.visitors);

  @override
  List<Placement> placements() => List.of(_store.placements);

  @override
  List<AlumniProfile> alumni() => List.of(_store.alumni);

  @override
  List<PayrollRecord> payroll() => List.of(_store.payroll);

  @override
  List<AuditEntry> audit() => List.of(_store.audit);

  @override
  List<ConsentForm> consents() => List.of(_store.consents);

  @override
  List<MeetingSlot> meetings() => List.of(_store.meetings);

  @override
  List<MealItem> meals() => List.of(_store.meals);

  @override
  List<CampusNotification> notifications() => List.of(_store.notifications);

  @override
  List<EarlyWarning> warnings() => _store.warnings();

  @override
  List<String> registeredCourses(String studentId) =>
      List.of(_store.registeredCourseIds[studentId] ?? const []);

  @override
  void markAttendance({
    required String studentId,
    required AttendanceStatus status,
    required String actor,
  }) {
    _store.markAttendance(studentId: studentId, status: status, actor: actor);
  }

  @override
  void recordPayment({
    required String invoiceId,
    required double amount,
    required String actor,
  }) {
    _store.recordPayment(invoiceId: invoiceId, amount: amount, actor: actor);
  }

  @override
  void submitAssignment(String assignmentId, String studentId, String actor) {
    _store.submitAssignment(assignmentId, studentId, actor);
  }

  @override
  void gradeAssignment(
    String assignmentId,
    String studentId,
    int marks,
    String actor,
  ) {
    _store.gradeAssignment(assignmentId, studentId, marks, actor);
  }

  @override
  void updateGrade(String gradeId, double marks, String actor) {
    _store.updateGrade(gradeId, marks, actor);
  }

  @override
  void publishGrades(String actor) => _store.publishGrades(actor);

  @override
  void issueBook(String bookId, String borrower, String actor) {
    _store.issueBook(bookId, borrower, actor);
  }

  @override
  void returnLoan(String loanId, String actor) =>
      _store.returnLoan(loanId, actor);

  @override
  void updateAdmission(String id, AdmissionStatus status, String actor) {
    _store.updateAdmission(id, status, actor);
  }

  @override
  void addNotice(String title, String body, String audience, String actor) {
    _store.addNotice(title, body, audience, actor);
  }

  @override
  void sendMessage({
    required String from,
    required String to,
    required String body,
  }) {
    _store.sendMessage(from: from, to: to, body: body);
  }

  @override
  void applyLeave({
    required String requester,
    required String role,
    required DateTime from,
    required DateTime to,
    required String reason,
  }) {
    _store.applyLeave(
      requester: requester,
      role: role,
      from: from,
      to: to,
      reason: reason,
    );
  }

  @override
  void decideLeave(String id, LeaveStatus status, String actor) {
    _store.decideLeave(id, status, actor);
  }

  @override
  void registerCourse(String studentId, String courseId, String actor) {
    _store.registerCourse(studentId, courseId, actor);
  }

  @override
  void allocateHostel(String roomId, String studentName, String actor) {
    _store.allocateHostel(roomId, studentName, actor);
  }

  @override
  void checkInVisitor(String name, String purpose, String host, String actor) {
    _store.checkInVisitor(name, purpose, host, actor);
  }

  @override
  void checkOutVisitor(String id, String actor) =>
      _store.checkOutVisitor(id, actor);

  @override
  void answerConsent(String id, bool granted, String actor) {
    _store.answerConsent(id, granted, actor);
  }

  @override
  void bookMeeting(String id, String parentName, String actor) {
    _store.bookMeeting(id, parentName, actor);
  }

  @override
  void markNotificationsRead(Iterable<String> ids) =>
      _store.markNotificationsRead(ids);

  @override
  void addIncident({
    required String studentId,
    required String category,
    required int points,
    required String note,
    required String actor,
  }) {
    _store.addIncident(
      studentId: studentId,
      category: category,
      points: points,
      note: note,
      actor: actor,
    );
  }

  @override
  void adjustInventory(String itemId, int delta, String actor) {
    _store.adjustInventory(itemId, delta, actor);
  }

  @override
  void processPayroll(String payrollId, String actor) {
    _store.processPayroll(payrollId, actor);
  }

  @override
  void applyPlacement(String placementId, String actor) {
    _store.applyPlacement(placementId, actor);
  }

  @override
  bool hasAppliedPlacement(String placementId, String actor) {
    return _store.hasAppliedPlacement(placementId, actor);
  }

  @override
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
    _store.addAssignment(
      title: title,
      subject: subject,
      program: program,
      section: section,
      dueOn: dueOn,
      maxMarks: maxMarks,
      description: description,
      actor: actor,
    );
  }
}
