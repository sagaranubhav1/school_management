enum UserRole { admin, teacher, student, parent, accountant, librarian }

enum AttendanceStatus { present, absent, late, leave, excused }

enum AdmissionStatus {
  enquiry,
  applied,
  interview,
  offered,
  accepted,
  waitlisted,
  rejected,
  enrolled,
}

enum InvoiceStatus { due, partial, paid, overdue }

enum LeaveStatus { pending, approved, rejected }

enum AssignmentStatus { assigned, submitted, graded, missing }

enum BookStatus { available, issued, reserved }

enum RiskLevel { low, medium, high }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'Administrator',
    UserRole.teacher => 'Teacher',
    UserRole.student => 'Student',
    UserRole.parent => 'Parent',
    UserRole.accountant => 'Accountant',
    UserRole.librarian => 'Librarian',
  };
}

extension AttendanceStatusX on AttendanceStatus {
  String get label => switch (this) {
    AttendanceStatus.present => 'Present',
    AttendanceStatus.absent => 'Absent',
    AttendanceStatus.late => 'Late',
    AttendanceStatus.leave => 'Leave',
    AttendanceStatus.excused => 'Excused',
  };

  String get shortLabel => switch (this) {
    AttendanceStatus.present => 'P',
    AttendanceStatus.absent => 'A',
    AttendanceStatus.late => 'Late',
    AttendanceStatus.leave => 'Leave',
    AttendanceStatus.excused => 'E',
  };
}

extension AdmissionStatusX on AdmissionStatus {
  String get label => switch (this) {
    AdmissionStatus.enquiry => 'Enquiry',
    AdmissionStatus.applied => 'Applied',
    AdmissionStatus.interview => 'Interview',
    AdmissionStatus.offered => 'Offered',
    AdmissionStatus.accepted => 'Accepted',
    AdmissionStatus.waitlisted => 'Waitlisted',
    AdmissionStatus.rejected => 'Rejected',
    AdmissionStatus.enrolled => 'Enrolled',
  };
}

extension InvoiceStatusX on InvoiceStatus {
  String get label => switch (this) {
    InvoiceStatus.due => 'Due',
    InvoiceStatus.partial => 'Partial',
    InvoiceStatus.paid => 'Paid',
    InvoiceStatus.overdue => 'Overdue',
  };
}

extension LeaveStatusX on LeaveStatus {
  String get label => switch (this) {
    LeaveStatus.pending => 'Pending',
    LeaveStatus.approved => 'Approved',
    LeaveStatus.rejected => 'Rejected',
  };
}

extension AssignmentStatusX on AssignmentStatus {
  String get label => switch (this) {
    AssignmentStatus.assigned => 'Assigned',
    AssignmentStatus.submitted => 'Submitted',
    AssignmentStatus.graded => 'Graded',
    AssignmentStatus.missing => 'Missing',
  };
}

extension RiskLevelX on RiskLevel {
  String get label => switch (this) {
    RiskLevel.low => 'Low',
    RiskLevel.medium => 'Medium',
    RiskLevel.high => 'High',
  };
}
