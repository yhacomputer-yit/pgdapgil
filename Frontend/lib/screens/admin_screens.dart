part of '../app.dart';

class _AdminOverview extends StatelessWidget {
  const _AdminOverview({required this.students, required this.messages});

  final List<MockStudent> students;
  final List<MockMessage> messages;

  @override
  Widget build(BuildContext context) {
    final totalPaid = students.fold<double>(0, (sum, s) => sum + s.paid);
    final totalBalance = students.fold<double>(0, (sum, s) => sum + s.balance);

    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'MONDAY, 7 DECEMBER 2026',
          title: 'Good morning, Admin',
          subtitle: 'Here is your student fund at a glance.',
        ),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Total income',
                amount: _money(totalPaid),
                icon: Icons.south_west_rounded,
                accent: _lime,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Remaining',
                amount: _money(totalBalance),
                icon: Icons.account_balance_wallet_outlined,
                accent: const Color(0xFFE9E9F0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Students',
                amount: '${students.length}',
                icon: Icons.people_alt_outlined,
                accent: const Color(0xFFE9E9F0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Requests sent',
                amount: '${messages.length}',
                icon: Icons.mark_email_unread_outlined,
                accent: _lime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionTitle(
          title: 'Recent activity',
          trailing: '${students.length} students',
        ),
        const SizedBox(height: 12),
        _Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < students.length && index < 4; index++)
                _StudentActivityRow(
                  student: students[index],
                  showDivider: index < students.length - 1 && index < 3,
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _InfoBanner(
          icon: Icons.tips_and_updates_outlined,
          title: 'Keep everyone in the loop',
          subtitle: 'Send a request to one student or your whole class.',
        ),
      ],
    );
  }
}

class _StudentDirectory extends StatelessWidget {
  const _StudentDirectory({required this.students});

  final List<MockStudent> students;

  @override
  Widget build(BuildContext context) {
    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'CLASS ROSTER',
          title: 'Students',
          subtitle: 'Review student accounts and balances.',
        ),
        _Panel(
          child: Row(
            children: [
              const Icon(Icons.groups_2_outlined, color: _ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${students.length} registered students',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const _StatusTag(label: 'ACTIVE'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final student in students) ...[
          _Panel(
            child: Row(
              children: [
                _InitialsAvatar(name: student.name),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        student.rollNo,
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                      if (student.hasResponded && student.response != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Response: ${student.response}',
                          style: const TextStyle(
                            color: Color(0xFF2E7D32),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _money(student.balance),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'REMAINING',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 9,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: student.hasResponded
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    student.hasResponded ? 'Responded' : 'Pending',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: student.hasResponded
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFC62828),
                    ),
                  ),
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

class _BroadcastPage extends StatelessWidget {
  const _BroadcastPage({
    required this.students,
    required this.selectedStudentIds,
    required this.controller,
    required this.onSelectionChanged,
    required this.onSelectAll,
    required this.onSend,
  });

  final List<MockStudent> students;
  final Set<int> selectedStudentIds;
  final TextEditingController controller;
  final void Function(int id, bool selected) onSelectionChanged;
  final ValueChanged<bool> onSelectAll;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final allSelected = selectedStudentIds.length == students.length;
    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'STUDENT COMMUNICATION',
          title: 'Send a request',
          subtitle: 'Choose who receives your message.',
        ),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel('Message'),
              const SizedBox(height: 8),
              TextField(
                key: const Key('broadcast-message-field'),
                controller: controller,
                minLines: 4,
                maxLines: 6,
                decoration: _fieldDecoration(
                  hint: 'Write a request or announcement...',
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Send to students',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => onSelectAll(!allSelected),
                    child: Text(allSelected ? 'Clear all' : 'Select all'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final student in students)
                CheckboxListTile(
                  key: Key('student-recipient-${student.id}'),
                  contentPadding: EdgeInsets.zero,
                  value: selectedStudentIds.contains(student.id),
                  activeColor: _ink,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    student.rollNo,
                    style: const TextStyle(fontSize: 11, color: _muted),
                  ),
                  onChanged: (value) =>
                      onSelectionChanged(student.id, value ?? false),
                ),
              const SizedBox(height: 14),
              _PrimaryButton(
                label: 'Send to ${selectedStudentIds.length} students',
                icon: Icons.send_rounded,
                onPressed: onSend,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminReportsPage extends StatelessWidget {
  const _AdminReportsPage({
    required this.statements,
    required this.selectedMonth,
    required this.selectedYear,
    required this.onMonthChanged,
    required this.onYearChanged,
  });

  final List<MockMonthlyStatement> statements;
  final int selectedMonth;
  final int selectedYear;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final filteredStatements = statements
        .where(
          (statement) =>
              statement.date.year == selectedYear &&
              (selectedMonth == 0 || statement.date.month == selectedMonth),
        )
        .toList();
    final income = filteredStatements.fold<double>(
      0,
      (total, statement) => total + statement.incomeAmount,
    );
    final expenses = filteredStatements.fold<double>(
      0,
      (total, statement) => total + statement.expenseAmount,
    );
    final balance = filteredStatements.fold<double>(
      0,
      (total, statement) => total + statement.balance,
    );
    final remaining = filteredStatements.isEmpty
        ? 0.0
        : filteredStatements.last.totalRemaining;

    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'FINANCIAL HISTORY',
          title: 'Reports & statements',
          subtitle: 'Browse income and expenses by month or year.',
        ),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel('Filter period'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<int>(
                      key: const Key('report-month-dropdown'),
                      initialValue: selectedMonth,
                      isExpanded: true,
                      decoration: _fieldDecoration(hint: 'Month'),
                      items: [
                        const DropdownMenuItem(
                          value: 0,
                          child: Text('All months'),
                        ),
                        for (var month = 1; month <= _months.length; month++)
                          DropdownMenuItem(
                            value: month,
                            child: Text(_months[month - 1]),
                          ),
                      ],
                      onChanged: (month) {
                        if (month != null) onMonthChanged(month);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      key: const Key('report-year-dropdown'),
                      initialValue: selectedYear,
                      isExpanded: true,
                      decoration: _fieldDecoration(hint: 'Year'),
                      items: [
                        for (var year = 2024; year <= 2030; year++)
                          DropdownMenuItem(value: year, child: Text('$year')),
                      ],
                      onChanged: (year) {
                        if (year != null) onYearChanged(year);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Income',
                amount: _money(income),
                icon: Icons.south_west_rounded,
                accent: _lime,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Expenses',
                amount: _money(expenses),
                icon: Icons.north_east_rounded,
                accent: const Color(0xFFE9E9F0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Net balance',
                amount: _money(balance),
                icon: Icons.compare_arrows_rounded,
                accent: const Color(0xFFE9E9F0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Total remaining',
                amount: _money(remaining),
                icon: Icons.account_balance_wallet_outlined,
                accent: _lime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionTitle(
          title: 'Monthly statements',
          trailing: '${filteredStatements.length} records',
        ),
        const SizedBox(height: 12),
        if (filteredStatements.isEmpty)
          const _Panel(
            child: _EmptyState(
              icon: Icons.calendar_month_outlined,
              title: 'No statements found',
              subtitle: 'Try selecting a different month or year.',
            ),
          )
        else
          for (final statement in filteredStatements.reversed) ...[
            _MonthlyStatementCard(statement: statement),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _MonthlyStatementCard extends StatelessWidget {
  const _MonthlyStatementCard({required this.statement});

  final MockMonthlyStatement statement;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_months[statement.date.month - 1]} ${statement.date.year}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.description_outlined, color: _muted, size: 19),
            ],
          ),
          const Divider(height: 22),
          _StatementAmountRow(
            label: 'Income',
            amount: _money(statement.incomeAmount),
          ),
          const SizedBox(height: 10),
          _StatementAmountRow(
            label: 'Expenses',
            amount: _money(statement.expenseAmount),
          ),
          const SizedBox(height: 10),
          _StatementAmountRow(
            label: 'Balance',
            amount: _money(statement.balance),
            emphasize: true,
          ),
          const SizedBox(height: 10),
          _StatementAmountRow(
            label: 'Total remaining',
            amount: _money(statement.totalRemaining),
          ),
        ],
      ),
    );
  }
}

class _StatementAmountRow extends StatelessWidget {
  const _StatementAmountRow({
    required this.label,
    required this.amount,
    this.emphasize = false,
  });

  final String label;
  final String amount;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: emphasize ? _ink : _muted,
      fontSize: 12,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
    );

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(amount, style: style),
      ],
    );
  }
}
