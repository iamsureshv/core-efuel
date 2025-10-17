import 'package:efuelsoft/common/app_imports.dart';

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
                    padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: textSize,
                            width: Constant.CONTAINER_SIZE_100,
                            color: Constant.WHITE_PRIMARY),
                        SizedBox(height: Constant.SIZE_08),
                        Container(
                            height: textSize + Constant.SIZE_08,
                            width: Constant.CONTAINER_SIZE_140,
                            color: Constant.WHITE_PRIMARY),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: Constant.CONTAINER_SIZE_16),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                    child: Column(
                      children: [
                        Container(
                            height: textSize,
                            width: Constant.CONTAINER_SIZE_100,
                            color: Constant.WHITE_PRIMARY),
                        SizedBox(height: Constant.SIZE_08),
                        Container(
                            height: textSize + Constant.SIZE_08,
                            width: Constant.CONTAINER_SIZE_120,
                            color: Constant.WHITE_PRIMARY),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Constant.SIZE_08),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
              child: Container(
                  height: Constant.SIZE_01,
                  color: Constant.WHITE_PRIMARY,
                  width: Constant.CONTAINER_SIZE_150),
            ),
            SizedBox(height: Constant.SIZE_08),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                      height: textSize,
                      width: Constant.CONTAINER_SIZE_150,
                      color: Constant.WHITE_PRIMARY),
                  Container(
                      height: textSize + Constant.SIZE_04,
                      width: Constant.CONTAINER_SIZE_80,
                      color: Constant.WHITE_PRIMARY),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
