part of '../record.dart';

class SummaryStrip extends StatelessWidget {
  const SummaryStrip({Key? key, required this.summary}) : super(key: key);

  final MoneySummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SummaryCard(
            title: '매출',
            amount: summary.income,
            color: Colors.green.shade600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SummaryCard(
            title: '지출',
            amount: summary.expense,
            color: Colors.red.shade400,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SummaryCard(
            title: '순이익',
            amount: summary.net,
            color: Colors.blue.shade600,
          ),
        ),
      ],
    );
  }
}

class SelectedDateSection extends StatelessWidget {
  const SelectedDateSection({
    Key? key,
    required this.selectedDate,
    required this.summary,
    required this.transactions,
  }) : super(key: key);

  final DateTime selectedDate;
  final MoneySummary summary;
  final List<TransactionRecord> transactions;

  @override
  Widget build(BuildContext context) {
    final dateLabel = formatDateYmd(selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '선택한 날짜: $dateLabel',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SummaryStrip(summary: summary),
        const SizedBox(height: 16),
        const Text(
          '해당 날짜 거래 내역',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '선택한 날짜에는 기록된 매출/지출이 없습니다.',
              style: TextStyle(color: Colors.black54),
            ),
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tx = transactions[index];
                final isIncome = tx.isIncome;
                final sign = isIncome ? '+' : '-';
                final color =
                    isIncome ? Colors.green.shade700 : Colors.red.shade700;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(
                      isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                      color: color,
                    ),
                  ),
                  title: Text(tx.description),
                  trailing: Text(
                    '$sign${formatCurrency(tx.amount)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class TransactionListView extends StatelessWidget {
  const TransactionListView({Key? key, required this.transactions})
      : super(key: key);

  final List<TransactionRecord> transactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '연간 거래 내역',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '해당 기간에는 기록된 매출/지출이 없습니다.',
              style: TextStyle(color: Colors.black54),
            ),
          )
        else
          _GroupedTransactionList(items: transactions),
      ],
    );
  }
}

class _GroupedTransactionList extends StatelessWidget {
  const _GroupedTransactionList({Key? key, required this.items})
      : super(key: key);

  final List<TransactionRecord> items;

  @override
  Widget build(BuildContext context) {
    final Map<DateTime, List<TransactionRecord>> grouped = {};
    for (final tx in items) {
      final key = DateTime(tx.date.year, tx.date.month, tx.date.day);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    final dates = grouped.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // 최신 날짜가 위로

    return Column(
      children: [
        for (final date in dates) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Row(
              children: [
                Text(
                  formatDateYmd(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: grouped[date]!.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tx = grouped[date]![index];
                final isIncome = tx.isIncome;
                final sign = isIncome ? '+' : '-';
                final color =
                    isIncome ? Colors.green.shade700 : Colors.red.shade700;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(
                      isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                      color: color,
                    ),
                  ),
                  title: Text(tx.description),
                  trailing: Text(
                    '$sign${formatCurrency(tx.amount)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    Key? key,
    required this.title,
    required this.amount,
    required this.color,
  }) : super(key: key);

  final String title;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Text(
              formatCurrency(amount),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
