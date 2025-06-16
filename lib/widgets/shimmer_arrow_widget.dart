import 'package:flutter/material.dart';

enum ShimmerArrowDirection { up, down, forward, backward }

class ShimmerArrows extends StatefulWidget {
  final ShimmerArrowDirection direction;
  final int arrowCount;
  final double spacing;

  const ShimmerArrows({
    super.key,
    this.direction = ShimmerArrowDirection.up,
    this.arrowCount = 2,
    this.spacing = 1.0,
  });

  @override
  State<ShimmerArrows> createState() => _ShimmerArrowsState();
}

class _ShimmerArrowsState extends State<ShimmerArrows>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController.unbounded(vsync: this)
      ..repeat(min: -0.5, max: 1.5, period: const Duration(seconds: 1));
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Gradient get gradient {
    return LinearGradient(
      begin: widget.direction == ShimmerArrowDirection.forward ||
              widget.direction == ShimmerArrowDirection.backward
          ? Alignment.centerLeft
          : Alignment.topCenter,
      end: widget.direction == ShimmerArrowDirection.forward ||
              widget.direction == ShimmerArrowDirection.backward
          ? Alignment.centerRight
          : Alignment.bottomCenter,
      colors: const [Colors.white10, Colors.white, Colors.white10],
      stops: const [0.0, 0.3, 1],
      transform: _SlideGradientTransform(_controller.value,
          isHorizontal: widget.direction == ShimmerArrowDirection.forward ||
              widget.direction == ShimmerArrowDirection.backward),
    );
  }

  IconData get arrowIcon {
    switch (widget.direction) {
      case ShimmerArrowDirection.up:
        return Icons.arrow_upward_outlined;
      case ShimmerArrowDirection.down:
        return Icons.arrow_downward_outlined;
      case ShimmerArrowDirection.forward:
        return Icons.arrow_forward_ios_outlined;
      case ShimmerArrowDirection.backward:
        return Icons.arrow_back_ios_new_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        return ShaderMask(
          shaderCallback: (bounds) => gradient.createShader(bounds),
          child: child,
        );
      },
      child: widget.direction == ShimmerArrowDirection.up ||
              widget.direction == ShimmerArrowDirection.down
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(widget.arrowCount, (_) {
                return Align(
                  heightFactor: .4,
                  child: Icon(arrowIcon),
                );
              }),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(widget.arrowCount, (_) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: widget.spacing),
                  child: Icon(arrowIcon),
                );
              }),
            ),
    );
  }
}

class _SlideGradientTransform extends GradientTransform {
  final double percent;
  final bool isHorizontal;

  const _SlideGradientTransform(this.percent, {this.isHorizontal = false});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      isHorizontal ? -(bounds.width * percent) : 0,
      isHorizontal ? 0 : -(bounds.height * percent),
      0,
    );
  }
}



// class ShimmerArrows extends StatefulWidget {
//   const ShimmerArrows({super.key});

//   @override
//   State<ShimmerArrows> createState() => _ShimmerArrowsState();
// }

// class _ShimmerArrowsState extends State<ShimmerArrows>
//     with TickerProviderStateMixin {
//   late final AnimationController _controller;

//   @override
//   void initState() {
//     _controller = AnimationController.unbounded(vsync: this)
//       ..repeat(min: -0.5, max: 1.5, period: const Duration(seconds: 1));
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Gradient get gradient => LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: const [Colors.white10, Colors.white, Colors.white10],
//         stops: const [0.0, 0.3, 1],
//         transform: _SlideGradientTransform(_controller.value),
//       );

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (_, child) {
//         return ShaderMask(
//           shaderCallback: (bounds) => gradient.createShader(bounds),
//           child: child,
//         );
//       },
//       child: const Column(
//         children: [
//           Align(heightFactor: .4, child: Icon(Icons.arrow_upward_outlined)),
//           Align(heightFactor: .4, child: Icon(Icons.arrow_upward_outlined)),
//           Align(heightFactor: .4, child: Icon(Icons.arrow_upward_outlined)),
//         ],
//       ),
//     );
//   }
// }

// class _SlideGradientTransform extends GradientTransform {
//   const _SlideGradientTransform(this.percent);

//   final double percent;

//   @override
//   Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
//       Matrix4.translationValues(0, -(bounds.height * percent), 0);
// }
