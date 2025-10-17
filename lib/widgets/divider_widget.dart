import 'package:efuelsoft/common/app_imports.dart';

class DividerWidget extends ConsumerWidget {
  const DividerWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Divider(
      color: Constant.GREYISH_BLUE,
      thickness: Constant.SIZE_005,
    );
  }
}
