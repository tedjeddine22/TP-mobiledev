import 'package:flutter/material.dart';


class SkeletonScreen extends StatelessWidget {
  const SkeletonScreen({super.key});

  // Reusable grey box helper
  Widget greyBox({double width = double.infinity, double height = 14, double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            E1,
            E2,
            E3,
          ],
        ),
      ),
    );
  }
}
class E1 extends StatelessWidget {
  const E1({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          greyBox(width: 150, height: 24, radius: 12),
          SizedBox(height: 8),
          greyBox(width: 100, height: 16, radius: 8),
        ],
      ),
    );
  }
}class E2 extends StatelessWidget {
  const E2({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          greyBox(width: 120, height: 18, radius: 10),
          SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                greyBox(width: 100, height: 100, radius: 12),
                SizedBox(width: 16),
                greyBox(width: 100, height: 100, radius: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
class E3 extends StatelessWidget {
  const E3({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          greyBox(width: 130, height: 18, radius: 10),
          SizedBox(height: 12),
          Column(
            children: List.generate(3, (index) => Container(
              margin: EdgeInsets.only(bottom: 16),
              child: greyBox(width: double.infinity, height: 80, radius: 12),
            )),
          ),
        ],
      ),
    );
  }
}