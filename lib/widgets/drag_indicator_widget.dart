// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/common/app_imports.dart';

class DragIndicatorWidget extends ConsumerWidget {
  const DragIndicatorWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Constant.GREYISH_BLUE,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
