import 'package:efuelsoft/common/app_imports.dart';

class DividerWidget extends ConsumerWidget {
  const DividerWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Divider(
      color: Color(0xFFC6C6C6),
      thickness: 0.5,
    );
  }
}
