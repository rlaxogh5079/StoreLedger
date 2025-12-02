import 'dart:math';

import 'package:flutter/material.dart';
import 'package:storeledger/data/transaction_repository.dart';

class InsightPage extends StatefulWidget {
  const InsightPage({
    Key? key,
    required this.repository,
    required this.reloadTick,
  }) : super(key: key);

  final TransactionRepository repository;
  final ValueNotifier<int> reloadTick;

  @override
  State<InsightPage> createState() => _InsightPageState();
}

class _InsightPageState extends State<InsightPage> {
  List<_Transaction> _transactions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.reloadTick.addListener(_loadTransactions);
    _loadTransactions();
  }

  @override
  void dispose() {
    widget.reloadTick.removeListener(_loadTransactions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final horizontalPadding = isTablet ? 32.0 : 16.0;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('데이터를 불러오지 못했습니다: $_error'));
    }
    if (_transactions.isEmpty) {
      return const Center(child: Text('거래 데이터가 없습니다.'));
    }

    final totalSummary = _calculateSummary(_transactions);
    final monthlyStats = _buildMonthlyStats(_transactions);
    final dailyStats = _buildDailyStats(_transactions);
    final bestDay = dailyStats.isEmpty
        ? null
        : dailyStats.reduce(
            (a, b) => a.summary.net >= b.summary.net ? a : b,
          );
    final worstDay = dailyStats.isEmpty
        ? null
        : dailyStats.reduce(
            (a, b) => a.summary.net <= b.summary.net ? a : b,
          );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        16,
        horizontalPadding,
        32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '분석',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _SummaryGrid(summary: totalSummary),
          const SizedBox(height: 24),
          _MonthlyTrendCard(monthlyStats: monthlyStats),
          const SizedBox(height: 24),
          if (bestDay != null && worstDay != null)
            _DailyHighlightCard(bestDay: bestDay, worstDay: worstDay),
          if (bestDay != null && worstDay != null) const SizedBox(height: 24),
          _IncomeExpenseSplit(summary: totalSummary),
          const SizedBox(height: 24),
          _RecentTransactions(transactions: _transactions),
        ],
      ),
    );
  }

  Future<void> _loadTransactions() async {
    try {
      final items = await widget.repository.fetchRange(
        DateTime(2000, 1, 1),
        DateTime(2100, 1, 1),
      );
      setState(() {
        _transactions = items
            .map(
              (tx) => _Transaction(
                date: tx.date,
                isIncome: tx.isIncome,
                amount: tx.amount,
                description: tx.description,
              ),
            )
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }
}

// ─────────────────────────────
// Data & helpers
// ─────────────────────────────
class _Transaction {
  _Transaction({
    required this.date,
    required this.isIncome,
    required this.amount,
    required this.description,
  });

  final DateTime date;
  final bool isIncome;
  final int amount;
  final String description;
}

class _Summary {
  const _Summary({
    required this.income,
    required this.expense,
    required this.net,
  });

  final int income;
  final int expense;
  final int net;
}

class _MonthlyStat {
  _MonthlyStat({required this.month, this.income = 0, this.expense = 0});

  final DateTime month; // year/month/day=1
  int income;
  int expense;

  int get net => income - expense;
}

class _DailyStat {
  const _DailyStat({required this.date, required this.summary});

  final DateTime date;
  final _Summary summary;
}

_Summary _calculateSummary(List<_Transaction> items) {
  int income = 0;
  int expense = 0;
  for (final tx in items) {
    if (tx.isIncome) {
      income += tx.amount;
    } else {
      expense += tx.amount;
    }
  }
  return _Summary(income: income, expense: expense, net: income - expense);
}

List<_MonthlyStat> _buildMonthlyStats(List<_Transaction> items) {
  final Map<String, _MonthlyStat> stats = {};
  for (final tx in items) {
    final key = '${tx.date.year}-${tx.date.month}';
    final monthKey = DateTime(tx.date.year, tx.date.month, 1);
    stats.putIfAbsent(key, () => _MonthlyStat(month: monthKey));
    final entry = stats[key]!;
    if (tx.isIncome) {
      entry.income += tx.amount;
    } else {
      entry.expense += tx.amount;
    }
  }
  final list = stats.values.toList()
    ..sort((a, b) => a.month.compareTo(b.month));
  // 가장 최근 12개월만 그래프에 노출 (데이터가 더 많을 때도 동일한 UX 유지)
  if (list.length > 12) {
    return list.sublist(list.length - 12);
  }
  return list;
}

List<_DailyStat> _buildDailyStats(List<_Transaction> items) {
  final Map<DateTime, _Summary> grouped = {};
  for (final tx in items) {
    final key = DateTime(tx.date.year, tx.date.month, tx.date.day);
    grouped.putIfAbsent(
      key,
      () => const _Summary(income: 0, expense: 0, net: 0),
    );
    final prev = grouped[key]!;
    final updated = _Summary(
      income: prev.income + (tx.isIncome ? tx.amount : 0),
      expense: prev.expense + (tx.isIncome ? 0 : tx.amount),
      net: prev.net + (tx.isIncome ? tx.amount : -tx.amount),
    );
    grouped[key] = updated;
  }
  return grouped.entries
      .map((e) => _DailyStat(date: e.key, summary: e.value))
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
}

String _formatCurrency(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final revIndex = s.length - i;
    buffer.write(s[i]);
    if (revIndex > 1 && revIndex % 3 == 1) {
      buffer.write(',');
    }
  }
  return '₩ ${buffer.toString()}';
}

String _formatShortCurrency(int value) {
  if (value == 0) return '0';
  final sign = value > 0 ? '+' : '-';
  final absV = value.abs();
  if (absV >= 10000) {
    final man = absV ~/ 10000;
    return '$sign${man}만';
  } else {
    return '$sign$absV';
  }
}

String _formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

// ─────────────────────────────
// UI components
// ─────────────────────────────
class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({Key? key, required this.summary}) : super(key: key);

  final _Summary summary;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _MetricCard(
        title: '누적 매출',
        value: _formatCurrency(summary.income),
        icon: Icons.arrow_upward,
        color: Colors.green.shade600,
      ),
      _MetricCard(
        title: '누적 지출',
        value: _formatCurrency(summary.expense),
        icon: Icons.arrow_downward,
        color: Colors.red.shade400,
      ),
      _MetricCard(
        title: '순이익',
        value: _formatCurrency(summary.net),
        icon: Icons.stacked_line_chart,
        color: Colors.blue.shade600,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        if (isWide) {
          return Row(
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i != cards.length - 1) const SizedBox(width: 12),
              ],
            ],
          );
        }

        // 모바일 등 좁은 화면에서는 2+1 형태로 배치해 오버플로우 방지
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 12),
                Expanded(child: cards[1]),
              ],
            ),
            const SizedBox(height: 12),
            Row(children: [Expanded(child: cards[2])]),
          ],
        );
      },
    );
  }
}

class _MonthlyTrendCard extends StatelessWidget {
  const _MonthlyTrendCard({Key? key, required this.monthlyStats})
    : super(key: key);

  final List<_MonthlyStat> monthlyStats;

  @override
  Widget build(BuildContext context) {
    final maxAbsNet = monthlyStats.fold<int>(
      0,
      (prev, stat) => max(prev, stat.net.abs()),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  '월별 순이익 추이',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.bar_chart, color: Colors.black54),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 텍스트/패딩을 제외한 실제 바 공간을 계산해 오버플로우 방지
                  final availableBarHeight = max(
                    60.0,
                    constraints.maxHeight - 60,
                  );
                  final count = monthlyStats.length;
                  const spacing = 12.0;
                  final availableWidth = max(
                    0.0,
                    constraints.maxWidth - spacing * (count - 1),
                  );
                  final barWidth = min(
                    72.0,
                    count == 0 ? 0.0 : availableWidth / count,
                  );

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < monthlyStats.length; i++) ...[
                        _MonthlyBar(
                          stat: monthlyStats[i],
                          availableBarHeight: availableBarHeight,
                          barWidth: barWidth,
                          maxAbsNet: maxAbsNet,
                        ),
                        if (i != monthlyStats.length - 1)
                          const SizedBox(width: spacing),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyBar extends StatelessWidget {
  const _MonthlyBar({
    Key? key,
    required this.stat,
    required this.availableBarHeight,
    required this.barWidth,
    required this.maxAbsNet,
  }) : super(key: key);

  final _MonthlyStat stat;
  final double availableBarHeight;
  final double barWidth;
  final int maxAbsNet;

  @override
  Widget build(BuildContext context) {
    final ratio = maxAbsNet == 0 ? 0.0 : stat.net.abs() / maxAbsNet.toDouble();
    final barHeight = max(12.0, ratio * availableBarHeight);
    final isPositive = stat.net >= 0;
    final label = '${stat.month.month}월';

    return SizedBox(
      width: barWidth,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            _formatShortCurrency(stat.net),
            style: TextStyle(
              fontSize: 12,
              color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: barHeight,
            decoration: BoxDecoration(
              color: isPositive
                  ? Colors.green.shade400.withOpacity(0.8)
                  : Colors.red.shade400.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyHighlightCard extends StatelessWidget {
  const _DailyHighlightCard({
    Key? key,
    required this.bestDay,
    required this.worstDay,
  }) : super(key: key);

  final _DailyStat bestDay;
  final _DailyStat worstDay;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '일자 하이라이트',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;
                final children = [
                  _HighlightTile(
                    title: '가장 잘 번 날',
                    dateLabel: _formatDate(bestDay.date),
                    amountLabel: _formatCurrency(bestDay.summary.net),
                    icon: Icons.celebration,
                    color: Colors.green.shade600,
                  ),
                  _HighlightTile(
                    title: '지출이 많았던 날',
                    dateLabel: _formatDate(worstDay.date),
                    amountLabel: _formatCurrency(worstDay.summary.net),
                    icon: Icons.warning_amber_rounded,
                    color: Colors.red.shade600,
                  ),
                ];

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: children[0]),
                      const SizedBox(width: 12),
                      Expanded(child: children[1]),
                    ],
                  );
                }

                return Column(
                  children: [
                    children[0],
                    const SizedBox(height: 12),
                    children[1],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomeExpenseSplit extends StatelessWidget {
  const _IncomeExpenseSplit({Key? key, required this.summary})
    : super(key: key);

  final _Summary summary;

  @override
  Widget build(BuildContext context) {
    final total = summary.income + summary.expense;
    final incomeRatio = total == 0 ? 0.5 : summary.income / total;
    final expenseRatio = total == 0 ? 0.5 : summary.expense / total;
    final incomeFlex = max(1, (incomeRatio * 1000).round());
    final expenseFlex = max(1, (expenseRatio * 1000).round());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '매출 vs 지출 비중',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _LegendDot(color: Colors.green.shade500, label: '매출'),
                _LegendDot(color: Colors.red.shade400, label: '지출'),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 16,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: incomeFlex,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.green.shade500,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: expenseFlex,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatCurrency(summary.income),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  _formatCurrency(summary.expense),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions({Key? key, required this.transactions})
    : super(key: key);

  final List<_Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final sorted = transactions.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '최근 거래',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tx = sorted[index];
                final isIncome = tx.isIncome;
                final sign = isIncome ? '+' : '-';
                final color = isIncome
                    ? Colors.green.shade700
                    : Colors.red.shade700;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(
                      isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                      color: color,
                    ),
                  ),
                  title: Text(tx.description),
                  subtitle: Text(_formatDate(tx.date)),
                  trailing: Text(
                    '$sign${_formatCurrency(tx.amount)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  }) : super(key: key);

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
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

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    Key? key,
    required this.title,
    required this.dateLabel,
    required this.amountLabel,
    required this.icon,
    required this.color,
  }) : super(key: key);

  final String title;
  final String dateLabel;
  final String amountLabel;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dateLabel,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            amountLabel,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({Key? key, required this.color, required this.label})
    : super(key: key);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }
}
