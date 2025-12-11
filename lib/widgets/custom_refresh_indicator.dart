import 'package:efuelsoft/common/app_imports.dart';

class CustomPullRefresh extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;

  const CustomPullRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  @override
  State<CustomPullRefresh> createState() => _CustomPullRefreshState();
}

class _CustomPullRefreshState extends State<CustomPullRefresh> {
  double dragOffset = 0;
  bool isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification notification) {
            if (notification.metrics.pixels <= 0 &&
                notification is OverscrollNotification &&
                !isRefreshing) {
              setState(() {
                dragOffset += notification.overscroll / 2;
              });
            }

            if (notification is ScrollEndNotification &&
                dragOffset > 80 &&
                !isRefreshing) {
              _triggerRefresh();
            }

            return true;
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: widget.child,
          ),
        ),

        // ----- Custom Loader -----
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: isRefreshing ? 60 : dragOffset.clamp(0, 60),
            alignment: Alignment.center,
            child: isRefreshing
                ? const CircularProgressIndicator(color: Colors.green)
                : const Icon(Icons.arrow_downward,
                    size: 28, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  void _triggerRefresh() async {
    setState(() {
      isRefreshing = true;
      dragOffset = 60;
    });

    await widget.onRefresh();

    setState(() {
      isRefreshing = false;
      dragOffset = 0;
    });
  }
}
