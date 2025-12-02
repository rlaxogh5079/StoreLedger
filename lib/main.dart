import 'package:flutter/material.dart';
import 'package:storeledger/data/db/app_database.dart';
import 'package:storeledger/data/transaction_repository.dart';
import 'package:storeledger/screen/home.dart';
import 'package:storeledger/screen/record.dart';
import 'package:storeledger/screen/insight.dart';

void main() {
  runApp(const StoreLedgerApp());
}

class StoreLedgerApp extends StatelessWidget {
  const StoreLedgerApp({Key? key}) : super(key: key);

  static const Color primaryGreen = Color(0xFF79C783);
  static const Color lightBeige = Color(0xFFFFF8E6);
  static const Color darkGray = Color(0xFF333333);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '가게살림',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: primaryGreen,
        scaffoldBackgroundColor: lightBeige,
        fontFamily: 'NotoSans',
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBeige,
          elevation: 0,
          foregroundColor: darkGray,
          titleTextStyle: TextStyle(
            color: darkGray,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: primaryGreen,
          secondary: primaryGreen,
        ),
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
        ),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  late final AppDatabase _db;
  late final TransactionRepository _repo;
  late final ValueNotifier<int> _reloadTick;
  late final Future<void> _initFuture;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _db = AppDatabase();
    _repo = TransactionRepository(_db);
    _reloadTick = ValueNotifier<int>(0);
    _pages = [
      HomePage(repository: _repo, onDataChanged: _handleDataChanged),
      RecordPage(repository: _repo, reloadTick: _reloadTick),
      InsightPage(repository: _repo, reloadTick: _reloadTick),
    ];
    _initFuture = Future.value();
  }

  @override
  void dispose() {
    _reloadTick.dispose();
    _db.close();
    super.dispose();
  }

  void _handleDataChanged() {
    _reloadTick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    final bool isTablet = shortestSide >= 600;

    final double navBarHeight = isTablet ? 80 : 64;
    final double iconSize = isTablet ? 30 : 24;
    final double labelFontSize = isTablet ? 14 : 12;

    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text('가게살림'), centerTitle: true),
          body: IndexedStack(index: _selectedIndex, children: _pages),
          bottomNavigationBar: NavigationBarTheme(
            data: NavigationBarThemeData(
              height: navBarHeight,
              backgroundColor: StoreLedgerApp.lightBeige,
              indicatorColor: StoreLedgerApp.primaryGreen.withOpacity(0.25),
              labelTextStyle: MaterialStateProperty.resolveWith(
                (states) => TextStyle(
                  fontSize: labelFontSize,
                  fontWeight: states.contains(MaterialState.selected)
                      ? FontWeight.bold
                      : FontWeight.w500,
                  color: states.contains(MaterialState.selected)
                      ? Colors.black87
                      : Colors.black54,
                ),
              ),
              iconTheme: MaterialStateProperty.resolveWith(
                (states) => IconThemeData(
                  size: iconSize,
                  color: states.contains(MaterialState.selected)
                      ? StoreLedgerApp.primaryGreen
                      : Colors.black38,
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: '홈',
                ),
                NavigationDestination(
                  icon: Icon(Icons.edit_note_outlined),
                  selectedIcon: Icon(Icons.edit),
                  label: '기록',
                ),
                NavigationDestination(
                  icon: Icon(Icons.show_chart_outlined),
                  selectedIcon: Icon(Icons.show_chart),
                  label: '분석',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
