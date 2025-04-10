import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ExpandableProductTile extends StatefulWidget {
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
  State<ExpandableProductTile> createState() => _ExpandableProductTileState();
}

class _ExpandableProductTileState extends State<ExpandableProductTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _arrowAnimation;

  @override
  void initState() {
    super.initState();
    _arrowAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      upperBound: 0.5, // 0.5 * 360 = 180 degrees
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
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: const BoxDecoration(
              border: Border(
                  bottom:
                      BorderSide(width: 0.5, color: Constant.BLACK_SECONDARY)),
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
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_20),
                  ),
                ),
                RotationTransition(
                  turns: _arrowAnimation,
                  child:
                  SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG)
                      // const Icon(Icons.keyboard_arrow_down_rounded, size: 28),
                ),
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
