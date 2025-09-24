import 'package:efuelsoft/common/app_imports.dart';

mixin CardBuilderMixin<T extends StatefulWidget> on State<T> {
  Widget buildCard(String title, {required List<Widget> children}) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: Constant.SIZE_08,
        left: Constant.SIZE_08,
        right: Constant.SIZE_08,
      ),
      child: Container(
        margin: EdgeInsets.all(Constant.SIZE_05),
        decoration: AppStyles.cardContainerDecoration(context),
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: Constant.SIZE_08),
                child: Text(
                  title,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
