import 'package:efuelsoft/common/app_imports.dart';

class ExpandableProductTile extends ConsumerStatefulWidget {
  final String title;
  final List<Widget> children;
  final bool isExpanded;
  final VoidCallback onToggle;

  const ExpandableProductTile({
    super.key,
    required this.title,
    required this.children,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  ConsumerState<ExpandableProductTile> createState() =>
      _ExpandableProductTileState();
}

class _ExpandableProductTileState extends ConsumerState<ExpandableProductTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _arrowAnimation;

  @override
  void initState() {
    super.initState();
    _arrowAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      upperBound: 0.5,
    );
    if (widget.isExpanded) {
      _arrowAnimation.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(covariant ExpandableProductTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded) {
      _arrowAnimation.forward();
    } else {
      _arrowAnimation.reverse();
    }
  }

  @override
  void dispose() {
    _arrowAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: widget.onToggle,
          child: Container(
            padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_12,
                horizontal: Constant.SIZE_02),
            decoration: const BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                width: 0.5,
                color: Constant.BLACK_SECONDARY,
              )),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20),
                  ),
                ),
                RotationTransition(
                    turns: _arrowAnimation,
                    child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG)),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: widget.isExpanded
              ? Column(children: widget.children)
              : const SizedBox(),
        ),
      ],
    );
  }
}
