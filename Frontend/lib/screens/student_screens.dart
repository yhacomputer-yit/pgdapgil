part of '../app.dart';

class _StudentOverview extends StatelessWidget {
  const _StudentOverview({required this.student});

  final MockStudent student;

  @override
  Widget build(BuildContext context) {
    return _PageScroll(
      children: [
        _PageHeading(
          eyebrow: 'STUDENT DASHBOARD',
          title: 'Hello, ${student.name.split(' ').first}',
          subtitle: 'Here is an overview of your fund account.',
        ),
        _BalanceCard(balance: student.balance),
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
            const Expanded(
              child: _MetricCard(
                title: 'This month',
                amount: '250.00 MMK',
                icon: Icons.calendar_month_outlined,
                accent: Color(0xFFE9E9F0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const _SectionTitle(title: 'Recent transactions'),
        const SizedBox(height: 12),
        const _Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _TransactionRow(
                title: 'Monthly contribution',
                date: 'Dec 02, 2026',
                amount: '+ 250.00 MMK',
                icon: Icons.south_west_rounded,
              ),
              Divider(height: 1, indent: 16, endIndent: 16),
              _TransactionRow(
                title: 'Class event supplies',
                date: 'Nov 28, 2026',
                amount: '- 85.00 MMK',
                icon: Icons.north_east_rounded,
                isExpense: true,
              ),
              Divider(height: 1, indent: 16, endIndent: 16),
              _TransactionRow(
                title: 'Monthly contribution',
                date: 'Nov 02, 2026',
                amount: '+ 250.00 MMK',
                icon: Icons.south_west_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const _InfoBanner(
          icon: Icons.mark_email_unread_outlined,
          title: 'Have a question?',
          subtitle: 'Open Messages to read requests and send your response.',
        ),
      ],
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

class _StudentProfile extends StatelessWidget {
  const _StudentProfile({required this.student});

  final MockStudent student;

  @override
  Widget build(BuildContext context) {
    return _PageScroll(
      children: [
        const _PageHeading(
          eyebrow: 'ACCOUNT',
          title: 'My profile',
          subtitle: 'Your mock student account details.',
        ),
        Center(
          child: Column(
            children: [
              _InitialsAvatar(name: student.name, radius: 36),
              const SizedBox(height: 12),
              Text(student.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(student.rollNo, style: const TextStyle(color: _muted)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _Panel(
          child: Column(
            children: [
              _ProfileDetail(
                label: 'Role',
                value: 'Student',
                icon: Icons.school_outlined,
              ),
              const Divider(height: 24),
              _ProfileDetail(
                label: 'Account balance',
                value: _money(student.balance),
                icon: Icons.account_balance_wallet_outlined,
              ),
              const Divider(height: 24),
              _ProfileDetail(
                label: 'Response status',
                value: student.hasResponded ? 'Responded' : 'Not responded',
                icon: Icons.forum_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _InfoBanner(
          icon: Icons.lock_outline_rounded,
          title: 'Demo account',
          subtitle:
              'Account details are sample data and are not stored online.',
        ),
      ],
    );
  }
}
