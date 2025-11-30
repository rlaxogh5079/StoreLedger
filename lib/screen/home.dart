import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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

    const String todaySalesValue = '₩ 485,000';
    const String monthSalesValue = '₩ 12,530,000';
    const String monthExpenseValue = '₩ 3,200,000';

    return Scaffold(
      appBar: AppBar(title: const Text('가게살림'), centerTitle: true),
      body: Center(
        child: Container(
          width: contentWidth,
          padding: const EdgeInsets.symmetric(vertical: 24),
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
                todaySalesValue,
                Icons.calendar_today_outlined,
              ),
              _buildSummaryCard(
                '이번 달 총 매출',
                monthSalesValue,
                Icons.trending_up_outlined,
              ),
              _buildSummaryCard(
                '이번 달 지출',
                monthExpenseValue,
                Icons.account_balance_wallet_outlined,
              ),
              const SizedBox(height: 32),
              _buildActionButton(
                label: '받은 금액 입력',
                icon: Icons.attach_money,
                backgroundColor: Colors.green.shade600,
                onPressed: () {
                  // TODO: 매출(받은 금액) 입력 화면 또는 다이얼로그 연결
                },
              ),
              const SizedBox(height: 16),
              _buildActionButton(
                label: '쓴 금액 입력',
                icon: Icons.money_off,
                backgroundColor: Colors.red.shade400,
                onPressed: () {
                  // TODO: 지출(쓴 금액) 입력 화면 또는 다이얼로그 연결
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
