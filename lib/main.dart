import 'package:flutter/material.dart';
import 'package:task_manager/task_manger_screen.dart';

void main() {
  runApp(const InteractiveDismissableListApp());
}

class InteractiveDismissableListApp extends StatelessWidget {
  const InteractiveDismissableListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskManager(),
    );
  }
}
