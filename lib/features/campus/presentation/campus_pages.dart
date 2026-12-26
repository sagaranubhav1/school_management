import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/access/campus_access.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/models.dart';

class FeesPage extends ConsumerStatefulWidget {
  const FeesPage({super.key});

  @override
  ConsumerState<FeesPage> createState() => _FeesPageState();
}

class _FeesPageState extends ConsumerState<FeesPage> {
  String _status = 'All';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final invoices =
        CampusAccess.invoices(repo, user, childId: selectedId).where((invoice) {
          return _status == 'All' || invoice.status.label == _status;
        }).toList();
    final all = CampusAccess.invoices(repo, user, childId: selectedId);
    final canCollect =
        user.role == UserRole.admin || user.role == UserRole.accountant;
    final canPay =
        user.role == UserRole.parent || user.role == UserRole.student;
    final collected = all.fold<double>(0, (sum, invoice) => sum + invoice.paid);
    final due = all.fold<double>(0, (sum, invoice) => sum + invoice.balance);

    return PageScaffold(
      title: 'Fees & payments',
      subtitle: 'Instalments, receipts, and outstanding balances.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          MetricStrip(
            items: [
              ('Collected', Formatters.money(collected), AppColors.sage),
              ('Outstanding', Formatters.money(due), AppColors.copper),
              (
                'Overdue',
                '${all.where((i) => i.status == InvoiceStatus.overdue).length}',
                AppColors.danger,
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilterChips(
            options: [
              'All',
              ...InvoiceStatus.values.map((status) => status.label),
            ],
            selected: _status,
            onSelected: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: 16),
          if (invoices.isEmpty)
            const EmptyState(
              title: 'No invoices',
              message: 'Nothing matches this fee filter.',
              icon: AppIcons.fees,
            ),
          for (final invoice in invoices)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${repo.studentById(invoice.studentId).name} · ${invoice.title}',
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        StatusChip(
                          label: invoice.status.label,
                          color:
                              invoice.status == InvoiceStatus.paid
                                  ? AppColors.success
                                  : invoice.status == InvoiceStatus.overdue
                                  ? AppColors.danger
                                  : AppColors.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${invoice.head} · due ${Formatters.date(invoice.dueOn)}',
                    ),
                    Text(
                      'Paid ${Formatters.money(invoice.paid)} of ${Formatters.money(invoice.amount)} · balance ${Formatters.money(invoice.balance)}',
                    ),
                    if ((canCollect || canPay) && invoice.balance > 0) ...[
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () => _collect(invoice, user.name, canPay),
                        child: Text(canPay ? 'Pay balance' : 'Record payment'),
                      ),
                    ],
                    if (invoice.status == InvoiceStatus.paid) ...[
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => _showReceipt(invoice, invoice.amount),
                        child: const Text('View receipt'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _collect(FeeInvoice invoice, String actor, bool paying) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(paying ? 'Confirm payment' : 'Record payment'),
            content: Text(
              'Apply ${Formatters.money(invoice.balance)} to ${invoice.title} for ${ref.read(campusRepositoryProvider).studentById(invoice.studentId).name}?',
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirm'),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    final amount = invoice.balance;
    ref
        .read(campusTickProvider.notifier)
        .mutate(
          (r) => r.recordPayment(
            invoiceId: invoice.id,
            amount: amount,
            actor: actor,
          ),
        );
    final updated = ref
        .read(campusRepositoryProvider)
        .invoices()
        .firstWhere((item) => item.id == invoice.id);
    await _showReceipt(updated, amount);
  }

  Future<void> _showReceipt(FeeInvoice invoice, double amount) {
    final student = ref
        .read(campusRepositoryProvider)
        .studentById(invoice.studentId);
    return showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Fee receipt'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(student.admissionNo),
                const SizedBox(height: 8),
                Text(invoice.title),
                Text('Amount ${Formatters.money(amount)}'),
                Text('Date ${Formatters.date(DateTime.now())}'),
                Text('Status ${invoice.status.label}'),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
    );
  }
}

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final canIssue =
        user.role == UserRole.librarian || user.role == UserRole.admin;
    final books =
        repo.books().where((book) {
          final q = _query.toLowerCase();
          return book.title.toLowerCase().contains(q) ||
              book.author.toLowerCase().contains(q) ||
              book.category.toLowerCase().contains(q);
        }).toList();
    final selectedId = ref.watch(selectedChildProvider);
    final loans = CampusAccess.loans(repo, user, childId: selectedId);
    return PageScaffold(
      title: 'Library',
      subtitle: 'Catalogue, lending, and overdue returns.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          MetricStrip(
            items: [
              ('Titles', '${repo.books().length}', AppColors.navy),
              ('On loan', '${loans.length}', AppColors.copper),
              (
                'Overdue',
                '${loans.where((l) => l.dueOn.isBefore(DateTime.now())).length}',
                AppColors.danger,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SearchField(
            hint: 'Search title, author, or category',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Catalogue'),
          if (books.isEmpty)
            const EmptyState(
              title: 'No titles found',
              message: 'Try another search in the catalogue.',
              icon: AppIcons.library,
            ),
          for (final book in books)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: CardActionRow(
                  action:
                      canIssue
                          ? FilledButton(
                            onPressed:
                                book.available <= 0 ? null : () => _issue(book),
                            child: Text(
                              book.available <= 0 ? 'Unavailable' : 'Issue',
                            ),
                          )
                          : StatusChip(
                            label: '${book.available} available',
                            color:
                                book.available == 0
                                    ? AppColors.danger
                                    : AppColors.sage,
                          ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${book.author} · ${book.category} · ${book.available}/${book.copies} available',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const SectionHeader(title: 'Active loans'),
          if (loans.isEmpty)
            const EmptyState(
              title: 'No active loans',
              message:
                  'Issued titles will appear here until they are returned.',
              icon: AppIcons.library,
            ),
          for (final loan in loans)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: RecordTile(
                  title: loan.borrower,
                  subtitle:
                      '${_bookTitle(repo.books(), loan.bookId)} · due ${Formatters.date(loan.dueOn)}',
                  trailing:
                      canIssue
                          ? OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(campusTickProvider.notifier)
                                  .mutate(
                                    (r) => r.returnLoan(loan.id, user.name),
                                  );
                              showAppMessage(
                                context,
                                'Returned ${_bookTitle(repo.books(), loan.bookId)}.',
                              );
                            },
                            child: const Text('Return'),
                          )
                          : StatusChip(
                            label:
                                loan.dueOn.isBefore(DateTime.now())
                                    ? 'Overdue'
                                    : 'On loan',
                            color:
                                loan.dueOn.isBefore(DateTime.now())
                                    ? AppColors.danger
                                    : AppColors.navy,
                          ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _bookTitle(List<LibraryBook> books, String bookId) {
    for (final book in books) {
      if (book.id == bookId) return book.title;
    }
    return 'Library title';
  }

  Future<void> _issue(LibraryBook book) async {
    final repo = ref.read(campusRepositoryProvider);
    final user = ref.read(authProvider).user!;
    var borrower = repo.students().first.name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Issue ${book.title}'),
              content: DropdownButtonFormField<String>(
                value: borrower,
                items: [
                  for (final student in repo.students())
                    DropdownMenuItem(
                      value: student.name,
                      child: Text(student.name),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => borrower = value);
                },
                decoration: const InputDecoration(labelText: 'Borrower'),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Issue'),
                ),
              ],
            );
          },
        );
      },
    );
    if (confirmed != true || !mounted) return;
    ref
        .read(campusTickProvider.notifier)
        .mutate((r) => r.issueBook(book.id, borrower, user.name));
    showAppMessage(context, 'Issued ${book.title} to $borrower.');
  }
}

class TransportPage extends ConsumerWidget {
  const TransportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final family = CampusAccess.students(repo, user, childId: selectedId);
    final assigned = family.map((s) => s.busRoute).whereType<String>().toSet();
    final routes =
        repo.routes().where((route) {
          if (user.role == UserRole.admin) return true;
          return assigned.contains(route.name);
        }).toList();
    return PageScaffold(
      title: 'Transport',
      subtitle: 'Routes, drivers, capacity, and morning ETA.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (routes.isEmpty)
            const EmptyState(
              title: 'No route assigned',
              message:
                  'Transport details appear when a student is mapped to a bus.',
              icon: AppIcons.transport,
            ),
          for (final route in routes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            route.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        StatusChip(
                          label: 'ETA ${route.eta}',
                          color: AppColors.navy,
                        ),
                      ],
                    ),
                    Text('${route.vehicle} · ${route.driver} · ${route.phone}'),
                    Text('Riders ${route.riders}/${route.capacity}'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value:
                          route.capacity == 0
                              ? 0
                              : route.riders / route.capacity,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final stop in route.stops) Chip(label: Text(stop)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HostelPage extends ConsumerStatefulWidget {
  const HostelPage({super.key});

  @override
  ConsumerState<HostelPage> createState() => _HostelPageState();
}

class _HostelPageState extends ConsumerState<HostelPage> {
  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final rooms = repo.rooms();
    final occupied = rooms.fold<int>(
      0,
      (sum, room) => sum + room.occupants.length,
    );
    final capacity = rooms.fold<int>(0, (sum, room) => sum + room.capacity);
    return PageScaffold(
      title: 'Hostel',
      subtitle: 'Blocks, occupancy, and room allocation.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              ('Occupied beds', '$occupied', AppColors.navy),
              ('Capacity', '$capacity', AppColors.sage),
              (
                'Vacant rooms',
                '${rooms.where((r) => r.occupants.isEmpty).length}',
                AppColors.copper,
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final room in rooms)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: CardActionRow(
                  action:
                      user.role == UserRole.admin
                          ? FilledButton(
                            onPressed:
                                room.occupants.length >= room.capacity
                                    ? null
                                    : () => _allocate(room.id),
                            child: Text(
                              room.occupants.length >= room.capacity
                                  ? 'Full'
                                  : 'Allocate',
                            ),
                          )
                          : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Block ${room.block} · ${room.number}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Warden ${room.warden} · ${room.occupants.length}/${room.capacity} occupied',
                      ),
                      Text(
                        room.occupants.isEmpty
                            ? 'Vacant'
                            : room.occupants.join(', '),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _allocate(String roomId) async {
    final repo = ref.read(campusRepositoryProvider);
    final user = ref.read(authProvider).user!;
    final available =
        repo.students().where((student) => student.hostelRoom == null).toList();
    if (available.isEmpty) {
      showAppMessage(
        context,
        'Every student already has a hostel assignment or is a day scholar on record.',
      );
      return;
    }
    var selected = available.first.name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('Allocate room'),
                  content: DropdownButtonFormField<String>(
                    value: selected,
                    items: [
                      for (final student in available)
                        DropdownMenuItem(
                          value: student.name,
                          child: Text(
                            '${student.name} · ${student.classLabel}',
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => selected = value);
                    },
                    decoration: const InputDecoration(labelText: 'Student'),
                  ),
                  actions: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Allocate'),
                    ),
                  ],
                ),
          ),
    );
    if (confirmed != true || !mounted) return;
    ref
        .read(campusTickProvider.notifier)
        .mutate((r) => r.allocateHostel(roomId, selected, user.name));
    showAppMessage(context, 'Allocated room to $selected.');
  }
}

class HealthPage extends ConsumerWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final records = CampusAccess.health(repo, user, childId: selectedId);
    return PageScaffold(
      title: 'Health',
      subtitle:
          'Allergies, immunizations, and clinic notes with role-aware visibility.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (records.isEmpty)
            const EmptyState(
              title: 'No clinic records',
              message:
                  'Health notes for the students you can access will appear here.',
              icon: AppIcons.health,
            ),
          for (final record in records)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      repo.studentById(record.studentId).name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${record.condition} · Allergies: ${record.allergies}',
                    ),
                    Text(record.nurseNote),
                    Text('Last visit ${Formatters.date(record.lastVisit)}'),
                    Text('Immunizations: ${record.immunizations.join(', ')}'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CanteenPage extends ConsumerWidget {
  const CanteenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final meals = ref.read(campusRepositoryProvider).meals();
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final today = days[DateTime.now().weekday - 1];
    return PageScaffold(
      title: 'Canteen',
      subtitle: 'Weekly meal plan for boarders and day scholars.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final meal in meals)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: RecordTile(
                  title: meal.day,
                  subtitle:
                      'Breakfast: ${meal.breakfast}\nLunch: ${meal.lunch}\nSnack: ${meal.snack}',
                  trailing:
                      meal.day == today
                          ? const StatusChip(
                            label: 'Today',
                            color: AppColors.copper,
                          )
                          : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
