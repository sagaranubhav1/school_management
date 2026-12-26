import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import '../../domain/repositories/campus_repository.dart';

class CampusAccess {
  const CampusAccess._();

  static List<Student> students(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final linked = repo.studentsFor(user);
    if (user.role == UserRole.parent && childId != null) {
      final selected =
          linked.where((student) => student.id == childId).toList();
      return selected.isEmpty ? linked : selected;
    }
    return linked;
  }

  static Set<String> studentIds(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    return students(
      repo,
      user,
      childId: childId,
    ).map((student) => student.id).toSet();
  }

  static bool canOpenStudent(
    CampusRepository repo,
    AppUser user,
    String studentId,
  ) {
    if (repo.findStudent(studentId) == null) return false;
    if (user.role == UserRole.student || user.role == UserRole.parent) {
      return repo.studentsFor(user).any((student) => student.id == studentId);
    }
    return true;
  }

  static bool canSeeSensitiveRecord(AppUser user) {
    return user.role != UserRole.accountant && user.role != UserRole.librarian;
  }

  static List<HealthRecord> health(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final ids = studentIds(repo, user, childId: childId);
    return repo
        .health()
        .where((record) => ids.contains(record.studentId))
        .toList();
  }

  static List<BehaviorIncident> incidents(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final ids = studentIds(repo, user, childId: childId);
    return repo
        .incidents()
        .where((incident) => ids.contains(incident.studentId))
        .toList();
  }

  static List<CampusMessage> messages(CampusRepository repo, AppUser user) {
    return repo
        .messages()
        .where(
          (message) => message.from == user.name || message.to == user.name,
        )
        .toList();
  }

  static List<LeaveRequest> leaves(CampusRepository repo, AppUser user) {
    if (user.role == UserRole.admin || user.role == UserRole.teacher) {
      return repo.leaves();
    }
    return repo
        .leaves()
        .where((leave) => leave.requester == user.name)
        .toList();
  }

  static List<Assignment> assignments(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final all = repo.assignments();
    if (user.role == UserRole.admin || user.role == UserRole.teacher) {
      if (user.role == UserRole.teacher) {
        final classes =
            repo
                .studentsFor(user)
                .map((s) => '${s.program}|${s.section}')
                .toSet();
        return all
            .where(
              (item) => classes.contains('${item.program}|${item.section}'),
            )
            .toList();
      }
      return all;
    }
    final visible = students(repo, user, childId: childId);
    return all
        .where(
          (item) => visible.any(
            (student) =>
                student.program == item.program &&
                student.section == item.section,
          ),
        )
        .toList();
  }

  static List<Exam> exams(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    if (user.role == UserRole.admin || user.role == UserRole.teacher) {
      return repo.exams();
    }
    final programs =
        students(repo, user, childId: childId).map((s) => s.program).toSet();
    return repo
        .exams()
        .where((exam) => programs.contains(exam.program))
        .toList();
  }

  static List<String> classLabels(CampusRepository repo, AppUser user) {
    final source =
        user.role == UserRole.admin ? repo.students() : repo.studentsFor(user);
    final labels =
        source.map((student) => student.classLabel).toSet().toList()..sort();
    return labels;
  }

  static List<TimetableSlot> timetable(
    CampusRepository repo, {
    required String program,
    required String section,
  }) {
    return repo
        .timetable()
        .where((slot) => slot.program == program && slot.section == section)
        .toList();
  }

  static List<Notice> notices(CampusRepository repo, AppUser user) {
    return repo.notices().where((notice) {
      final audience = notice.audience.toLowerCase();
      if (audience == 'everyone') return true;
      if (audience == 'parents') {
        return user.role == UserRole.parent ||
            user.role == UserRole.admin ||
            user.role == UserRole.teacher;
      }
      if (audience == 'students') {
        return user.role == UserRole.student ||
            user.role == UserRole.admin ||
            user.role == UserRole.teacher;
      }
      if (audience == 'staff') {
        return user.role != UserRole.student && user.role != UserRole.parent;
      }
      return true;
    }).toList();
  }

  static List<FeeInvoice> invoices(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final all = repo.invoices();
    if (user.role == UserRole.student || user.role == UserRole.parent) {
      final ids = studentIds(repo, user, childId: childId);
      return all.where((invoice) => ids.contains(invoice.studentId)).toList();
    }
    return all;
  }

  static List<GradeEntry> grades(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final canEdit =
        user.role == UserRole.teacher || user.role == UserRole.admin;
    return repo.grades().where((grade) {
      if (canEdit) {
        if (user.role == UserRole.teacher) {
          return repo
              .studentsFor(user)
              .any((student) => student.id == grade.studentId);
        }
        return true;
      }
      if (!grade.published) return false;
      if (user.role == UserRole.student) {
        return grade.studentId == user.studentId;
      }
      if (user.role == UserRole.parent) {
        final ids = studentIds(repo, user, childId: childId);
        return ids.contains(grade.studentId);
      }
      return grade.published;
    }).toList();
  }

  static List<CampusNotification> notifications(
    CampusRepository repo,
    AppUser user,
  ) {
    return repo.notifications().where((note) {
      final title = note.title.toLowerCase();
      if (user.role == UserRole.admin) return true;
      if (user.role == UserRole.librarian) return title.contains('library');
      if (user.role == UserRole.accountant) return title.contains('fee');
      if (user.role == UserRole.teacher) return title.contains('attendance');
      if (user.role == UserRole.parent || user.role == UserRole.student) {
        final names = students(repo, user).map((student) => student.name);
        return names.any(note.body.contains);
      }
      return true;
    }).toList();
  }

  static List<Course> courses(CampusRepository repo, AppUser user) {
    if (user.role == UserRole.student && user.studentId != null) {
      final student = repo.findStudent(user.studentId!);
      if (student == null) return const [];
      if (student.program.startsWith('Grade')) return const [];
      return repo
          .courses()
          .where((course) => course.program == student.program)
          .toList();
    }
    return repo.courses();
  }

  static List<LibraryLoan> loans(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    final active = repo.loans().where((loan) => !loan.returned);
    if (user.role == UserRole.admin || user.role == UserRole.librarian) {
      return active.toList();
    }
    final names =
        students(
          repo,
          user,
          childId: childId,
        ).map((student) => student.name).toSet();
    if (user.role == UserRole.teacher) names.add(user.name);
    return active.where((loan) => names.contains(loan.borrower)).toList();
  }

  static String? profileStudentId(
    CampusRepository repo,
    AppUser user, {
    String? childId,
  }) {
    if (user.role == UserRole.student) return user.studentId;
    if (user.role == UserRole.parent) {
      final linked = students(repo, user, childId: childId);
      return linked.isEmpty ? null : linked.first.id;
    }
    return null;
  }

  static List<String> messageRecipients(CampusRepository repo, AppUser user) {
    final names = <String>{
      ...repo.staff().map((member) => member.name),
      'Front Office',
      'Meera Kapoor',
    };
    if (user.role == UserRole.admin || user.role == UserRole.teacher) {
      names.addAll(
        repo.studentsFor(user).map((student) => student.guardianName),
      );
      names.addAll(repo.studentsFor(user).map((student) => student.name));
    }
    if (user.role == UserRole.parent) {
      names.addAll(
        repo.staff().where((s) => s.role == 'Teacher').map((s) => s.name),
      );
    }
    names.remove(user.name);
    final list = names.toList()..sort();
    return list;
  }

  static String? defaultRecipient(CampusRepository repo, AppUser user) {
    final recipients = messageRecipients(repo, user);
    if (recipients.isEmpty) return null;
    final preferred = switch (user.role) {
      UserRole.parent || UserRole.student => 'Arjun Sen',
      UserRole.admin => 'Front Office',
      UserRole.teacher => 'Priya Rao',
      UserRole.accountant => 'Meera Kapoor',
      UserRole.librarian => 'Ananya Rao',
    };
    return recipients.contains(preferred) ? preferred : recipients.first;
  }
}
