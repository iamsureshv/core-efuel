import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class DashboardShimmeringWidget extends StatefulWidget {
  final double textSize;

  const DashboardShimmeringWidget({super.key, this.textSize = 30.0});

  @override
  DashboardShimmeringWidgetState createState() =>
      DashboardShimmeringWidgetState();
}

class DashboardShimmeringWidgetState extends State<DashboardShimmeringWidget>
    with SingleTickerProviderStateMixin {
  double textSize = 0.0;
  @override
  void initState() {
    super.initState();
    textSize = widget.textSize;
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: textSize, width: 100, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(
                            height: textSize + 8,
                            width: 140,
                            color: Colors.white),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Container(
                            height: textSize, width: 100, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(
                            height: textSize + 8,
                            width: 120,
                            color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(height: 1, color: Colors.white, width: 150),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(height: textSize, width: 150, color: Colors.white),
                  Container(
                      height: textSize + 4, width: 80, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
