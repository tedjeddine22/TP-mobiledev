import 'package:botcamp_app/widgets/box.dart';
import 'package:flutter/material.dart';

class LayoutExercise extends StatelessWidget {
  const LayoutExercise({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Layout Exercise')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Dashboard', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            Text('Trending Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Box(),Box(),
                ],
              ),
            ),
            SizedBox(height: 32),
            Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 12),
            Column(
              children: [
                // TODO: Add 3 blue Containers (width double.infinity, height 80, margin bottom 16)
              ],
            ),
          ],
        ),
      ),
    );
  }
}