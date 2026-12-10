part of '../app.dart';

class _AccountPage extends StatefulWidget {
  const _AccountPage({
    required this.students,
    required this.incomes,
    required this.expenses,
  });

  final List<MockStudent> students;
  final List<MockIncome> incomes;
  final List<MockExpense> expenses;

  @override
  State<_AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<_AccountPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  final _expandedIncomeMonths = <DateTime>{};
  final _expandedExpenseMonths = <DateTime>{};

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
  void initState() {
    super.initState();
    _seedTopMonth(_expandedIncomeMonths, widget.incomes.map((i) => i.date));
    _seedTopMonth(_expandedExpenseMonths, widget.expenses.map((e) => e.date));
  }

  void _seedTopMonth(Set<DateTime> expandedMonths, Iterable<DateTime> dates) {
    DateTime? latest;
    for (final date in dates) {
      final month = DateTime(date.year, date.month);
      if (latest == null || month.isAfter(latest)) {
        latest = month;
      }
    }
    if (latest != null) {
      expandedMonths.add(latest);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Map<DateTime, List<T>> _groupByMonth<T>(
    List<T> items,
    DateTime Function(T) dateOf,
  ) {
    final grouped = <DateTime, List<T>>{};
    for (final item in items) {
      final date = dateOf(item);
      final month = DateTime(date.year, date.month);
      grouped.putIfAbsent(month, () => []).add(item);
    }
    final sortedMonths = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final month in sortedMonths) month: grouped[month]!};
  }

  String _monthTitle(DateTime month) =>
      '${_months[month.month - 1]} ${month.year}';

  void _toggleMonth(Set<DateTime> expandedMonths, DateTime month) {
    setState(() {
      if (!expandedMonths.remove(month)) {
        expandedMonths.add(month);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'Statement',
          title: 'Summary overview',
          subtitle:
              'Income and expenses by month. Tap a month to view details.',
        ),
        TabBar(
          key: const Key('account-tabs'),
          controller: _tabController,
          labelColor: _ink,
          unselectedLabelColor: _muted,
          indicatorColor: _ink,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          tabs: const [
            Tab(
              key: Key('account-income-tab'),
              icon: Icon(Icons.south_west_rounded, size: 18),
              text: 'Income',
            ),
            Tab(
              key: Key('account-expense-tab'),
              icon: Icon(Icons.north_east_rounded, size: 18),
              text: 'Expense',
            ),
          ],
        ),
        const SizedBox(height: 18),
        AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) => _tabController.index == 0
              ? _buildIncomeList()
              : _buildExpenseList(),
        ),
      ],
    );
  }

  Widget _buildIncomeList() {
    if (widget.incomes.isEmpty) {
      return const _Panel(
        child: _EmptyState(
          icon: Icons.south_west_rounded,
          title: 'No income yet',
          subtitle: 'Student contributions will show up here by month.',
        ),
      );
    }

    final studentsById = {for (final s in widget.students) s.id: s};
    final grouped = _groupByMonth(widget.incomes, (income) => income.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in grouped.entries) ...[
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  key: Key(
                    'account-income-month-${entry.key.year}-${entry.key.month}',
                  ),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggleMonth(_expandedIncomeMonths, entry.key),
                  child: _AccountMonthHeader(
                    title: _monthTitle(entry.key),
                    count: entry.value.length,
                    total: entry.value.fold<double>(
                      0,
                      (sum, income) => sum + income.amount,
                    ),
                    expanded: _expandedIncomeMonths.contains(entry.key),
                  ),
                ),
                if (_expandedIncomeMonths.contains(entry.key)) ...[
                  const Divider(height: 22),
                  for (var i = 0; i < entry.value.length; i++) ...[
                    _buildIncomeRow(entry.value[i], studentsById),
                    if (i < entry.value.length - 1) const SizedBox(height: 14),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildIncomeRow(
    MockIncome income,
    Map<int, MockStudent> studentsById,
  ) {
    final student = studentsById[income.studentId];
    return Row(
      children: [
        _InitialsAvatar(name: student?.name ?? 'Unknown student', radius: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student?.name ?? 'Unknown student',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                [
                  if (student != null) student.rollNo,
                  income.description,
                  '${_shortDate(income.date)} ${income.date.year}',
                ].join(' · '),
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '+ ${_money(income.amount)}',
          style: const TextStyle(
            color: Color(0xFF477316),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseList() {
    if (widget.expenses.isEmpty) {
      return const _Panel(
        child: _EmptyState(
          icon: Icons.north_east_rounded,
          title: 'No expenses yet',
          subtitle: 'Fund expenses will show up here by month.',
        ),
      );
    }

    final grouped = _groupByMonth(widget.expenses, (expense) => expense.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in grouped.entries) ...[
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  key: Key(
                    'account-expense-month-${entry.key.year}-${entry.key.month}',
                  ),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggleMonth(_expandedExpenseMonths, entry.key),
                  child: _AccountMonthHeader(
                    title: _monthTitle(entry.key),
                    count: entry.value.length,
                    total: entry.value.fold<double>(
                      0,
                      (sum, expense) => sum + expense.amount,
                    ),
                    expanded: _expandedExpenseMonths.contains(entry.key),
                  ),
                ),
                if (_expandedExpenseMonths.contains(entry.key)) ...[
                  const Divider(height: 22),
                  for (var i = 0; i < entry.value.length; i++) ...[
                    _buildExpenseRow(entry.value[i]),
                    if (i < entry.value.length - 1) const SizedBox(height: 14),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildExpenseRow(MockExpense expense) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEE8),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.north_east_rounded,
                size: 18,
                color: _ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.description,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_shortDate(expense.date)} ${expense.date.year}',
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '- ${_money(expense.amount)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        if (expense.voucherImage != null || expense.voucherBytes != null) ...[
          const SizedBox(height: 12),
          _buildVoucherImage(expense),
        ],
      ],
    );
  }

  Widget _buildVoucherImage(MockExpense expense) {
    return GestureDetector(
      key: Key('expense-voucher-image-${expense.voucherImage ?? 'bytes'}'),
      onTap: () => _showVoucherDialog(expense),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: _voucherImageWidget(
          expense,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 150,
        ),
      ),
    );
  }

  void _showVoucherDialog(MockExpense expense) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: _voucherImageWidget(
                expense,
                fit: BoxFit.contain,
                width: double.infinity,
                height: 320,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _voucherImageWidget(
    MockExpense expense, {
    required BoxFit fit,
    double? width,
    double? height,
  }) {
    final source = expense.voucherImage ?? '';
    Widget placeholder(BuildContext context, Object error, StackTrace? stack) =>
        _voucherPlaceholder(source, height: height);

    final bytes = expense.voucherBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: placeholder,
      );
    }
    if (source.startsWith('http://') ||
        source.startsWith('https://') ||
        source.startsWith('blob:')) {
      return Image.network(
        source,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: placeholder,
      );
    }
    return Image.asset(
      source,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: placeholder,
    );
  }

  Widget _voucherPlaceholder(String voucher, {double? height}) {
    final fileName = voucher.isEmpty
        ? 'Voucher image'
        : voucher.split('/').last.split(r'\').last;
    return Container(
      width: double.infinity,
      height: height ?? 90,
      decoration: BoxDecoration(
        color: _canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, color: _muted, size: 28),
          const SizedBox(height: 8),
          Text(
            fileName,
            style: const TextStyle(color: _muted, fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AccountMonthHeader extends StatelessWidget {
  const _AccountMonthHeader({
    required this.title,
    required this.count,
    required this.total,
    required this.expanded,
  });

  final String title;
  final int count;
  final double total;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$count entr${count == 1 ? 'y' : 'ies'}',
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
        Text(
          _money(total),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 6),
        AnimatedRotation(
          turns: expanded ? 0.5 : 0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: const Icon(Icons.expand_more, color: _muted, size: 20),
        ),
      ],
    );
  }
}
