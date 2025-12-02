import 'package:flutter/material.dart';
import 'package:storeledger/data/db/app_database.dart' show MoneySummary;
import 'package:storeledger/data/transaction_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    Key? key,
    required this.repository,
    required this.onDataChanged,
  }) : super(key: key);

  final TransactionRepository repository;
  final VoidCallback onDataChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MoneySummary? _todaySummary;
  MoneySummary? _monthSummary;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSummaries();
  }

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Container(
              margin: const EdgeInsets.only(right: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.withOpacity(0.15),
              ),
              child: Icon(icon, size: 36, color: Colors.black87),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required Color backgroundColor,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 28),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white, // 버튼 텍스트는 항상 흰색
            ),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    // 태블릿이면 조금 더 좁게 가운데, 폰이면 화면 대부분 사용
    final double contentWidth = screenWidth > 600
        ? screenWidth * 0.6
        : screenWidth * 0.9;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(body: Center(child: Text('요약을 불러오지 못했습니다: $_error')));
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '요약',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    '오늘의 매출',
                    _formatCurrency(_todaySummary?.income ?? 0),
                    Icons.calendar_today_outlined,
                  ),
                  _buildSummaryCard(
                    '이번 달 총 매출',
                    _formatCurrency(_monthSummary?.income ?? 0),
                    Icons.trending_up_outlined,
                  ),
                  _buildSummaryCard(
                    '이번 달 지출',
                    _formatCurrency(_monthSummary?.expense ?? 0),
                    Icons.account_balance_wallet_outlined,
                  ),
                  const SizedBox(height: 32),
                  _buildActionButton(
                    label: '매출 금액 입력',
                    icon: Icons.attach_money,
                    backgroundColor: Colors.green.shade600,
                    onPressed: () => _openAddDialog(isIncome: true),
                  ),
                  const SizedBox(height: 16),
                  _buildActionButton(
                    label: '지출 금액 입력',
                    icon: Icons.money_off,
                    backgroundColor: Colors.red.shade400,
                    onPressed: () => _openAddDialog(isIncome: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAddDialog({required bool isIncome}) async {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isIncome ? '받은 금액 입력' : '지출 입력'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '금액',
                        hintText: '숫자만 입력',
                      ),
                    ),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: '설명',
                        hintText: '예: 카드결제 / 도매시장',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('날짜 선택:'),
                        const SizedBox(width: 8),
                        Text(
                          '${selectedDate.year}-${_twoDigits(selectedDate.month)}-${_twoDigits(selectedDate.day)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setStateDialog(() {
                                selectedDate = DateTime(
                                  picked.year,
                                  picked.month,
                                  picked.day,
                                );
                              });
                            }
                          },
                          child: const Text('변경'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final amount = int.tryParse(amountController.text.trim());
                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('금액을 올바르게 입력하세요')),
                      );
                      return;
                    }
                    final description =
                        descriptionController.text.trim().isEmpty
                        ? (isIncome ? '받은 금액' : '지출')
                        : descriptionController.text.trim();
                    Navigator.of(context).pop();
                    await widget.repository.addTransaction(
                      date: selectedDate,
                      isIncome: isIncome,
                      amount: amount,
                      description: description,
                    );
                    widget.onDataChanged();
                    await _loadSummaries();
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('저장되었습니다')));
                  },
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  Future<void> _loadSummaries() async {
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      final monthStart = DateTime(now.year, now.month, 1);
      final monthEnd = DateTime(now.year, now.month + 1, 1);

      final today = await widget.repository.summary(todayStart, todayEnd);
      final month = await widget.repository.summary(monthStart, monthEnd);

      setState(() {
        _todaySummary = today;
        _monthSummary = month;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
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
}
