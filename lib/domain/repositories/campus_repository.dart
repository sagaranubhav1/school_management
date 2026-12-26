import '../entities/enums.dart';
import '../entities/models.dart';

abstract class CampusReader {
  List<Student> students();
  List<Student> studentsFor(AppUser user);
  Student studentById(String id);
  Student? findStudent(String id);
  List<StaffMember> staff();
  List<AdmissionApplication> admissions();
  List<AttendanceRecord> attendance();
  List<TimetableSlot> timetable();
  List<Course> courses();
  List<Assignment> assignments();
  List<GradeEntry> grades();
  List<Exam> exams();
  List<FeeInvoice> invoices();
  List<LibraryBook> books();
  List<LibraryLoan> loans();
  List<TransportRoute> routes();
  List<HostelRoom> rooms();
  List<HealthRecord> health();
  List<BehaviorIncident> incidents();
  List<Notice> notices();
  List<CampusMessage> messages();
  List<CalendarEvent> events();
  List<LeaveRequest> leaves();
  List<InventoryItem> inventory();
  List<VisitorLog> visitors();
  List<Placement> placements();
  List<AlumniProfile> alumni();
  List<PayrollRecord> payroll();
  List<AuditEntry> audit();
  List<ConsentForm> consents();
  List<MeetingSlot> meetings();
  List<MealItem> meals();
  List<CampusNotification> notifications();
  List<EarlyWarning> warnings();
  List<String> registeredCourses(String studentId);
}

abstract class CampusWriter {
  void markAttendance({
    required String studentId,
    required AttendanceStatus status,
    required String actor,
  });
  void recordPayment({
    required String invoiceId,
    required double amount,
    required String actor,
  });
  void submitAssignment(String assignmentId, String studentId, String actor);
  void gradeAssignment(
    String assignmentId,
    String studentId,
    int marks,
    String actor,
  );
  void updateGrade(String gradeId, double marks, String actor);
  void publishGrades(String actor);
  void issueBook(String bookId, String borrower, String actor);
  void returnLoan(String loanId, String actor);
  void updateAdmission(String id, AdmissionStatus status, String actor);
  void addNotice(String title, String body, String audience, String actor);
  void sendMessage({
    required String from,
    required String to,
    required String body,
  });
  void applyLeave({
    required String requester,
    required String role,
    required DateTime from,
    required DateTime to,
    required String reason,
  });
  void decideLeave(String id, LeaveStatus status, String actor);
  void registerCourse(String studentId, String courseId, String actor);
  void allocateHostel(String roomId, String studentName, String actor);
  void checkInVisitor(String name, String purpose, String host, String actor);
  void checkOutVisitor(String id, String actor);
  void answerConsent(String id, bool granted, String actor);
  void bookMeeting(String id, String parentName, String actor);
  void addIncident({
    required String studentId,
    required String category,
    required int points,
    required String note,
    required String actor,
  });
  void adjustInventory(String itemId, int delta, String actor);
  void processPayroll(String payrollId, String actor);
  void applyPlacement(String placementId, String actor);
  bool hasAppliedPlacement(String placementId, String actor);
  void addAssignment({
    required String title,
    required String subject,
    required String program,
    required String section,
    required DateTime dueOn,
    required int maxMarks,
    required String description,
    required String actor,
  });
  void markNotificationsRead(Iterable<String> ids);
}

abstract class CampusRepository implements CampusReader, CampusWriter {}
