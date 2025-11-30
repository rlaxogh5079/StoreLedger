import 'package:flutter/material.dart';

class InsightPage extends StatefulWidget {
  const InsightPage({Key? key}) : super(key: key);
  @override
  State<InsightPage> createState() => _InsightPageState();
}

class _InsightPageState extends State<InsightPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text("Insight Page")),
    );
  }
}
