import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/provider/boolean_approved_notifier.dart';

class BooleanApprovedIndicator extends ConsumerWidget {
  const BooleanApprovedIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approvedData = ref.watch(booleanApprovedReuestProvider);

    /// if state is `null`, we can show nothing or a loader
    if (approvedData == null) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 10,
      right: 12,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: (approvedData.isApprovedRequest ?? false)
              ? Constant.RED_PRIMARY
              : Constant.transparent,

           shape: BoxShape.circle,
        ),
      ),
    );
  }
}
