import 'package:equatable/equatable.dart';

import 'enums.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.title,
    this.linkedStudentIds = const [],
    this.staffId,
    this.studentId,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String title;
  final List<String> linkedStudentIds;
  final String? staffId;
  final String? studentId;

  @override
  List<Object?> get props => [id, email, role];
}

class Student extends Equatable {
  const Student({
    required this.id,
    required this.admissionNo,
    required this.name,
    required this.program,
    required this.section,
    required this.rollNo,
    required this.guardianName,
    required this.guardianPhone,
    required this.email,
    required this.house,
    required this.gpa,
    required this.attendancePct,
    required this.feeDue,
    required this.bloodGroup,
    required this.medicalAlert,
    this.hostelRoom,
    this.busRoute,
    this.creditsEarned = 0,
    this.creditsRequired = 0,
    this.status = 'Active',
  });

  final String id;
  final String admissionNo;
  final String name;
  final String program;
  final String section;
  final String rollNo;
  final String guardianName;
  final String guardianPhone;
  final String email;
  final String house;
  final double gpa;
  final double attendancePct;
  final double feeDue;
  final String bloodGroup;
  final String medicalAlert;
  final String? hostelRoom;
  final String? busRoute;
  final int creditsEarned;
  final int creditsRequired;
  final String status;

  String get classLabel => '$program · $section';

  Student copyWith({
    double? attendancePct,
    double? feeDue,
    double? gpa,
    String? hostelRoom,
    String? status,
  }) {
    return Student(
      id: id,
      admissionNo: admissionNo,
      name: name,
      program: program,
      section: section,
      rollNo: rollNo,
      guardianName: guardianName,
      guardianPhone: guardianPhone,
      email: email,
      house: house,
      gpa: gpa ?? this.gpa,
      attendancePct: attendancePct ?? this.attendancePct,
      feeDue: feeDue ?? this.feeDue,
      bloodGroup: bloodGroup,
      medicalAlert: medicalAlert,
      hostelRoom: hostelRoom ?? this.hostelRoom,
      busRoute: busRoute,
      creditsEarned: creditsEarned,
      creditsRequired: creditsRequired,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id];
}

class StaffMember extends Equatable {
  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.email,
    required this.phone,
    required this.subjects,
    required this.workloadHours,
  });

  final String id;
  final String name;
  final String role;
  final String department;
  final String email;
  final String phone;
  final List<String> subjects;
  final int workloadHours;

  @override
  List<Object?> get props => [id];
}

class AdmissionApplication extends Equatable {
  const AdmissionApplication({
    required this.id,
    required this.applicantName,
    required this.program,
    required this.guardianName,
    required this.phone,
    required this.status,
    required this.score,
    required this.appliedOn,
    required this.notes,
  });

  final String id;
  final String applicantName;
  final String program;
  final String guardianName;
  final String phone;
  final AdmissionStatus status;
  final int score;
  final DateTime appliedOn;
  final String notes;

  AdmissionApplication copyWith({AdmissionStatus? status, String? notes}) {
    return AdmissionApplication(
      id: id,
      applicantName: applicantName,
      program: program,
      guardianName: guardianName,
      phone: phone,
      status: status ?? this.status,
      score: score,
      appliedOn: appliedOn,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [id, status];
}

class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.period,
    required this.subject,
    required this.status,
    this.note = '',
  });

  final String id;
  final String studentId;
  final DateTime date;
  final String period;
  final String subject;
  final AttendanceStatus status;
  final String note;

  AttendanceRecord copyWith({AttendanceStatus? status, String? note}) {
    return AttendanceRecord(
      id: id,
      studentId: studentId,
      date: date,
      period: period,
      subject: subject,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [id, status];
}

class TimetableSlot extends Equatable {
  const TimetableSlot({
    required this.id,
    required this.weekday,
    required this.period,
    required this.start,
    required this.end,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.program,
    required this.section,
  });

  final String id;
  final int weekday;
  final String period;
  final String start;
  final String end;
  final String subject;
  final String teacher;
  final String room;
  final String program;
  final String section;

  @override
  List<Object?> get props => [id];
}

class Course extends Equatable {
  const Course({
    required this.id,
    required this.code,
    required this.title,
    required this.program,
    required this.credits,
    required this.teacher,
    required this.seats,
    required this.enrolled,
    required this.prerequisite,
  });

  final String id;
  final String code;
  final String title;
  final String program;
  final int credits;
  final String teacher;
  final int seats;
  final int enrolled;
  final String prerequisite;

  Course copyWith({int? enrolled}) {
    return Course(
      id: id,
      code: code,
      title: title,
      program: program,
      credits: credits,
      teacher: teacher,
      seats: seats,
      enrolled: enrolled ?? this.enrolled,
      prerequisite: prerequisite,
    );
  }

  @override
  List<Object?> get props => [id, enrolled];
}

class Assignment extends Equatable {
  const Assignment({
    required this.id,
    required this.title,
    required this.subject,
    required this.program,
    required this.section,
    required this.dueOn,
    required this.maxMarks,
    required this.status,
    required this.description,
    this.submittedBy = const [],
    this.marks = const {},
  });

  final String id;
  final String title;
  final String subject;
  final String program;
  final String section;
  final DateTime dueOn;
  final int maxMarks;
  final AssignmentStatus status;
  final String description;
  final List<String> submittedBy;
  final Map<String, int> marks;

  Assignment copyWith({
    AssignmentStatus? status,
    List<String>? submittedBy,
    Map<String, int>? marks,
  }) {
    return Assignment(
      id: id,
      title: title,
      subject: subject,
      program: program,
      section: section,
      dueOn: dueOn,
      maxMarks: maxMarks,
      status: status ?? this.status,
      description: description,
      submittedBy: submittedBy ?? this.submittedBy,
      marks: marks ?? this.marks,
    );
  }

  @override
  List<Object?> get props => [id, submittedBy, marks];
}

class GradeEntry extends Equatable {
  const GradeEntry({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.assessment,
    required this.marks,
    required this.maxMarks,
    required this.published,
  });

  final String id;
  final String studentId;
  final String subject;
  final String assessment;
  final double marks;
  final double maxMarks;
  final bool published;

  GradeEntry copyWith({double? marks, bool? published}) {
    return GradeEntry(
      id: id,
      studentId: studentId,
      subject: subject,
      assessment: assessment,
      marks: marks ?? this.marks,
      maxMarks: maxMarks,
      published: published ?? this.published,
    );
  }

  @override
  List<Object?> get props => [id, marks, published];
}

class Exam extends Equatable {
  const Exam({
    required this.id,
    required this.title,
    required this.subject,
    required this.program,
    required this.date,
    required this.room,
    required this.durationMins,
  });

  final String id;
  final String title;
  final String subject;
  final String program;
  final DateTime date;
  final String room;
  final int durationMins;

  @override
  List<Object?> get props => [id];
}

class FeeInvoice extends Equatable {
  const FeeInvoice({
    required this.id,
    required this.studentId,
    required this.title,
    required this.amount,
    required this.paid,
    required this.dueOn,
    required this.status,
    required this.head,
  });

  final String id;
  final String studentId;
  final String title;
  final double amount;
  final double paid;
  final DateTime dueOn;
  final InvoiceStatus status;
  final String head;

  double get balance => amount - paid;

  FeeInvoice copyWith({double? paid, InvoiceStatus? status}) {
    return FeeInvoice(
      id: id,
      studentId: studentId,
      title: title,
      amount: amount,
      paid: paid ?? this.paid,
      dueOn: dueOn,
      status: status ?? this.status,
      head: head,
    );
  }

  @override
  List<Object?> get props => [id, paid, status];
}

class LibraryBook extends Equatable {
  const LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.copies,
    required this.available,
    required this.status,
  });

  final String id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final int copies;
  final int available;
  final BookStatus status;

  LibraryBook copyWith({int? available, BookStatus? status}) {
    return LibraryBook(
      id: id,
      title: title,
      author: author,
      isbn: isbn,
      category: category,
      copies: copies,
      available: available ?? this.available,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, available];
}

class LibraryLoan extends Equatable {
  const LibraryLoan({
    required this.id,
    required this.bookId,
    required this.borrower,
    required this.issuedOn,
    required this.dueOn,
    required this.returned,
  });

  final String id;
  final String bookId;
  final String borrower;
  final DateTime issuedOn;
  final DateTime dueOn;
  final bool returned;

  LibraryLoan copyWith({bool? returned}) {
    return LibraryLoan(
      id: id,
      bookId: bookId,
      borrower: borrower,
      issuedOn: issuedOn,
      dueOn: dueOn,
      returned: returned ?? this.returned,
    );
  }

  @override
  List<Object?> get props => [id, returned];
}

class TransportRoute extends Equatable {
  const TransportRoute({
    required this.id,
    required this.name,
    required this.vehicle,
    required this.driver,
    required this.phone,
    required this.stops,
    required this.riders,
    required this.capacity,
    required this.eta,
  });

  final String id;
  final String name;
  final String vehicle;
  final String driver;
  final String phone;
  final List<String> stops;
  final int riders;
  final int capacity;
  final String eta;

  @override
  List<Object?> get props => [id];
}

class HostelRoom extends Equatable {
  const HostelRoom({
    required this.id,
    required this.block,
    required this.number,
    required this.capacity,
    required this.occupants,
    required this.warden,
  });

  final String id;
  final String block;
  final String number;
  final int capacity;
  final List<String> occupants;
  final String warden;

  HostelRoom copyWith({List<String>? occupants}) {
    return HostelRoom(
      id: id,
      block: block,
      number: number,
      capacity: capacity,
      occupants: occupants ?? this.occupants,
      warden: warden,
    );
  }

  @override
  List<Object?> get props => [id, occupants];
}

class HealthRecord extends Equatable {
  const HealthRecord({
    required this.id,
    required this.studentId,
    required this.condition,
    required this.allergies,
    required this.lastVisit,
    required this.nurseNote,
    required this.immunizations,
  });

  final String id;
  final String studentId;
  final String condition;
  final String allergies;
  final DateTime lastVisit;
  final String nurseNote;
  final List<String> immunizations;

  @override
  List<Object?> get props => [id];
}

class BehaviorIncident extends Equatable {
  const BehaviorIncident({
    required this.id,
    required this.studentId,
    required this.category,
    required this.points,
    required this.note,
    required this.date,
    required this.reportedBy,
  });

  final String id;
  final String studentId;
  final String category;
  final int points;
  final String note;
  final DateTime date;
  final String reportedBy;

  @override
  List<Object?> get props => [id];
}

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.postedOn,
    required this.pinned,
  });

  final String id;
  final String title;
  final String body;
  final String audience;
  final DateTime postedOn;
  final bool pinned;

  @override
  List<Object?> get props => [id];
}

class CampusMessage extends Equatable {
  const CampusMessage({
    required this.id,
    required this.threadId,
    required this.from,
    required this.to,
    required this.body,
    required this.sentAt,
    required this.unread,
  });

  final String id;
  final String threadId;
  final String from;
  final String to;
  final String body;
  final DateTime sentAt;
  final bool unread;

  CampusMessage copyWith({bool? unread}) {
    return CampusMessage(
      id: id,
      threadId: threadId,
      from: from,
      to: to,
      body: body,
      sentAt: sentAt,
      unread: unread ?? this.unread,
    );
  }

  @override
  List<Object?> get props => [id, unread];
}

class CalendarEvent extends Equatable {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.kind,
    required this.location,
  });

  final String id;
  final String title;
  final DateTime date;
  final String kind;
  final String location;

  @override
  List<Object?> get props => [id];
}

class LeaveRequest extends Equatable {
  const LeaveRequest({
    required this.id,
    required this.requester,
    required this.role,
    required this.from,
    required this.to,
    required this.reason,
    required this.status,
  });

  final String id;
  final String requester;
  final String role;
  final DateTime from;
  final DateTime to;
  final String reason;
  final LeaveStatus status;

  LeaveRequest copyWith({LeaveStatus? status}) {
    return LeaveRequest(
      id: id,
      requester: requester,
      role: role,
      from: from,
      to: to,
      reason: reason,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, status];
}

class InventoryItem extends Equatable {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.location,
    required this.reorderAt,
  });

  final String id;
  final String name;
  final String category;
  final int quantity;
  final String location;
  final int reorderAt;

  InventoryItem copyWith({int? quantity}) {
    return InventoryItem(
      id: id,
      name: name,
      category: category,
      quantity: quantity ?? this.quantity,
      location: location,
      reorderAt: reorderAt,
    );
  }

  @override
  List<Object?> get props => [id, quantity];
}

class VisitorLog extends Equatable {
  const VisitorLog({
    required this.id,
    required this.name,
    required this.purpose,
    required this.host,
    required this.inTime,
    this.outTime,
  });

  final String id;
  final String name;
  final String purpose;
  final String host;
  final DateTime inTime;
  final DateTime? outTime;

  VisitorLog copyWith({DateTime? outTime}) {
    return VisitorLog(
      id: id,
      name: name,
      purpose: purpose,
      host: host,
      inTime: inTime,
      outTime: outTime ?? this.outTime,
    );
  }

  @override
  List<Object?> get props => [id, outTime];
}

class Placement extends Equatable {
  const Placement({
    required this.id,
    required this.company,
    required this.role,
    required this.packageLpa,
    required this.status,
    required this.applicants,
  });

  final String id;
  final String company;
  final String role;
  final double packageLpa;
  final String status;
  final int applicants;

  Placement copyWith({int? applicants, String? status}) {
    return Placement(
      id: id,
      company: company,
      role: role,
      packageLpa: packageLpa,
      status: status ?? this.status,
      applicants: applicants ?? this.applicants,
    );
  }

  @override
  List<Object?> get props => [id, applicants, status];
}

class AlumniProfile extends Equatable {
  const AlumniProfile({
    required this.id,
    required this.name,
    required this.batch,
    required this.program,
    required this.currentRole,
    required this.city,
  });

  final String id;
  final String name;
  final String batch;
  final String program;
  final String currentRole;
  final String city;

  @override
  List<Object?> get props => [id];
}

class PayrollRecord extends Equatable {
  const PayrollRecord({
    required this.id,
    required this.staffId,
    required this.month,
    required this.gross,
    required this.deductions,
    required this.status,
  });

  final String id;
  final String staffId;
  final String month;
  final double gross;
  final double deductions;
  final String status;

  double get net => gross - deductions;

  PayrollRecord copyWith({String? status}) {
    return PayrollRecord(
      id: id,
      staffId: staffId,
      month: month,
      gross: gross,
      deductions: deductions,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, status];
}

class AuditEntry extends Equatable {
  const AuditEntry({
    required this.id,
    required this.actor,
    required this.action,
    required this.at,
  });

  final String id;
  final String actor;
  final String action;
  final DateTime at;

  @override
  List<Object?> get props => [id];
}

class ConsentForm extends Equatable {
  const ConsentForm({
    required this.id,
    required this.title,
    required this.studentId,
    required this.answered,
    required this.granted,
  });

  final String id;
  final String title;
  final String studentId;
  final bool answered;
  final bool granted;

  ConsentForm copyWith({bool? answered, bool? granted}) {
    return ConsentForm(
      id: id,
      title: title,
      studentId: studentId,
      answered: answered ?? this.answered,
      granted: granted ?? this.granted,
    );
  }

  @override
  List<Object?> get props => [id, answered, granted];
}

class MeetingSlot extends Equatable {
  const MeetingSlot({
    required this.id,
    required this.teacher,
    required this.when,
    required this.mode,
    required this.bookedBy,
  });

  final String id;
  final String teacher;
  final DateTime when;
  final String mode;
  final String? bookedBy;

  MeetingSlot copyWith({String? bookedBy}) {
    return MeetingSlot(
      id: id,
      teacher: teacher,
      when: when,
      mode: mode,
      bookedBy: bookedBy ?? this.bookedBy,
    );
  }

  @override
  List<Object?> get props => [id, bookedBy];
}

class EarlyWarning extends Equatable {
  const EarlyWarning({
    required this.studentId,
    required this.score,
    required this.level,
    required this.reasons,
  });

  final String studentId;
  final int score;
  final RiskLevel level;
  final List<String> reasons;

  @override
  List<Object?> get props => [studentId, score];
}

class MealItem extends Equatable {
  const MealItem({
    required this.day,
    required this.breakfast,
    required this.lunch,
    required this.snack,
  });

  final String day;
  final String breakfast;
  final String lunch;
  final String snack;

  @override
  List<Object?> get props => [day];
}

class CampusNotification extends Equatable {
  const CampusNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.unread,
  });

  final String id;
  final String title;
  final String body;
  final DateTime at;
  final bool unread;

  CampusNotification copyWith({bool? unread}) {
    return CampusNotification(
      id: id,
      title: title,
      body: body,
      at: at,
      unread: unread ?? this.unread,
    );
  }

  @override
  List<Object?> get props => [id, unread];
}
