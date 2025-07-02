import 'package:efuelsoft/common/app_imports.dart';

class DragIndicatorWidget extends ConsumerWidget {
  const DragIndicatorWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Container(
        width: Constant.CONTAINER_SIZE_40,
        height: Constant.SIZE_04,
        decoration: BoxDecoration(
          color: Constant.GREYISH_BLUE,
          borderRadius: BorderRadius.circular(Constant.SIZE_02),
        ),
      ),
    );
  }
}
