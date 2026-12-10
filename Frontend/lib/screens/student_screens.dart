part of '../app.dart';

class _StudentOverview extends StatelessWidget {
  const _StudentOverview({required this.student, required this.incomes});

  final MockStudent student;
  final List<MockIncome> incomes;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    // Get current month incomes for this student
    final monthIncomes = incomes
        .where((income) =>
            income.studentId == student.id &&
            income.date.year == currentYear &&
            income.date.month == currentMonth)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final thisMonthTotal = monthIncomes.fold<double>(
        0, (sum, income) => sum + income.amount);

    // Get all months with data for this student
    final monthsWithData = <DateTime>[];
    for (final income in incomes.where((i) => i.studentId == student.id)) {
      final monthStart = DateTime(income.date.year, income.date.month);
      if (!monthsWithData.any((m) => m.year == monthStart.year && m.month == monthStart.month)) {
        monthsWithData.add(monthStart);
      }
    }
    monthsWithData.sort((a, b) => b.compareTo(a));

    return _PageScroll(
      children: [
        _PageHeading(
          eyebrow: 'STUDENT DASHBOARD',
          title: 'Hello, ${student.name.split(' ').first}',
          subtitle: 'Here is an overview of your fund account.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Contributed',
                amount: _money(student.paid),
                icon: Icons.south_west_rounded,
                accent: _lime,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'This month',
                amount: _money(thisMonthTotal),
                icon: Icons.calendar_month_outlined,
                accent: Color(0xFFE9E9F0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionTitle(title: 'Monthly statement'),
        const SizedBox(height: 12),
        if (monthsWithData.isEmpty)
          const _Panel(
            child: _EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No contributions yet',
              subtitle: 'Your monthly statement will appear here.',
            ),
          )
        else
          for (final month in monthsWithData) ...[
            _buildMonthlySection(month, incomes),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 20),
        const _InfoBanner(
          icon: Icons.mark_email_unread_outlined,
          title: 'Have a question?',
          subtitle: 'Open Messages to read requests and send your response.',
        ),
      ],
    );
  }

  Widget _buildMonthlySection(DateTime month, List<MockIncome> allIncomes) {
    final monthIncomes = allIncomes
        .where((income) =>
            income.studentId == student.id &&
            income.date.year == month.year &&
            income.date.month == month.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final total = monthIncomes.fold<double>(0, (sum, i) => sum + i.amount);
    final monthName = _monthName(month.month);

    // Students don't have individual expenses; class expenses are admin-level
    // Show 0 for expenses to match admin report format
    const expense = 0.0;

    return _Panel(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$monthName ${month.year}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.receipt_long_outlined, color: _muted, size: 19),
            ],
          ),
          const Divider(height: 22),
          _StatementAmountRow(
            label: 'Income',
            amount: _money(total),
          ),
          const SizedBox(height: 10),
          _StatementAmountRow(
            label: 'Expenses',
            amount: _money(expense),
          ),
          const SizedBox(height: 10),
          _StatementAmountRow(
            label: 'Balance',
            amount: _money(student.balance),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _StudentMessages extends StatelessWidget {
  const _StudentMessages({
    required this.student,
    required this.messages,
    required this.controller,
    required this.onSend,
  });

  final MockStudent student;
  final List<MockMessage> messages;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final studentMessages = messages
        .where((message) => message.studentIds.contains(student.id))
        .toList();

    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'YOUR INBOX',
          title: 'Messages',
          subtitle: 'Requests from your class administrator.',
        ),
        if (studentMessages.isEmpty)
          const _Panel(
            child: _EmptyState(
              icon: Icons.mark_email_read_outlined,
              title: 'You are all caught up',
              subtitle: 'New requests will show up here.',
            ),
          )
        else
          for (final message in studentMessages)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.campaign_outlined,
                          size: 18,
                          color: _ink,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Admin request',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          _shortDate(message.date),
                          style: const TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(message.text, style: const TextStyle(height: 1.45)),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 6),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(title: 'Your response'),
              const SizedBox(height: 6),
              Text(
                student.hasResponded
                    ? 'You have already sent your response.'
                    : 'You can send one response to the administrator.',
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              if (student.hasResponded)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _canvas,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(student.response ?? ''),
                )
              else ...[
                TextField(
                  key: const Key('student-response-field'),
                  controller: controller,
                  minLines: 3,
                  maxLines: 5,
                  decoration: _fieldDecoration(hint: 'Write your response...'),
                ),
                const SizedBox(height: 14),
                _PrimaryButton(
                  key: const Key('send-student-response'),
                  label: 'Send response',
                  icon: Icons.send_rounded,
                  onPressed: onSend,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StudentGroups extends StatelessWidget {
  const _StudentGroups({
    required this.groups,
    required this.students,
    required this.currentStudent,
  });

  final List<MockGroup> groups;
  final List<MockStudent> students;
  final MockStudent currentStudent;

  List<MockStudent> _getGroupMembers(MockGroup group) {
    final result = <MockStudent>[];
    for (final id in group.memberIds) {
      try {
        final student = students.firstWhere((s) => s.id == id);
        result.add(student);
      } catch (_) {
        // Student not found, skip
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    // Filter groups where current student is a member
    final myGroups = groups.where((g) => g.memberIds.contains(currentStudent.id)).toList();

    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'GROUPS',
          title: 'My Groups',
          subtitle: 'Groups you belong to and their members.',
        ),
        if (myGroups.isEmpty)
          const _Panel(
            child: _EmptyState(
              icon: Icons.group_outlined,
              title: 'No groups yet',
              subtitle: 'You will see your groups here when added.',
            ),
          )
        else
          for (final g in myGroups) ...[
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.group_outlined, color: _ink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          g.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${g.memberIds.length} member${g.memberIds.length == 1 ? '' : 's'}',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final member in _getGroupMembers(g))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _canvas,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _InitialsAvatar(name: member.name, radius: 14),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    member.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    member.rollNo,
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                              if (member.id == currentStudent.id) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _lime,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'You',
                                    style: TextStyle(
                                      color: _ink,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _StudentClassmates extends StatelessWidget {
  const _StudentClassmates({
    required this.students,
    required this.currentStudent,
  });

  final List<MockStudent> students;
  final MockStudent currentStudent;

  @override
  Widget build(BuildContext context) {
    final otherStudents = students.where((s) => s.id != currentStudent.id).toList();

    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'STUDENT DIRECTORY',
          title: 'Classmates',
          subtitle: 'View other students in your class.',
        ),
        if (otherStudents.isEmpty)
          const _Panel(
            child: _EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'No other students',
              subtitle: 'You are the only student registered.',
            ),
          )
        else
          for (final s in otherStudents) ...[
            _Panel(
              child: Row(
                children: [
                  _InitialsAvatar(name: s.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.rollNo,
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _money(s.balance),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _money(s.paid),
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}