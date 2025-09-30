import 'package:efuelsoft/common/app_imports.dart';

class BooleanApprovedIndicator extends ConsumerWidget {
  const BooleanApprovedIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approvedData = ref.watch(booleanApprovedReuestProvider);

    if (approvedData == null) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: Constant.SIZE_10,
      right: Constant.CONTAINER_SIZE_12,
      child: Container(
        width: Constant.SIZE_10,
        height: Constant.SIZE_10,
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
