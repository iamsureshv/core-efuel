import 'package:efuelsoft/common/app_imports.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_18)),
        const SizedBox(height: 16),
        ...children,
      ]),
    );
  }
}
