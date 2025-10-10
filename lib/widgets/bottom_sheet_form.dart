import 'package:efuelsoft/common/app_imports.dart';

class FuelInputDialog extends ConsumerStatefulWidget {
  final String fuelType;
  final Widget child;

  const FuelInputDialog({
    super.key,
    required this.fuelType,
    required this.child,
  });

  @override
  ConsumerState<FuelInputDialog> createState() => _FuelInputDialogState();
}

class _FuelInputDialogState extends ConsumerState<FuelInputDialog>
    with WidgetsBindingObserver {
  double keyboardHeight = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final newKeyboardHeight = WidgetsBinding.instance.window.viewInsets.bottom /
        WidgetsBinding.instance.window.devicePixelRatio;
    setState(() {
      keyboardHeight = newKeyboardHeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.only(bottom: keyboardHeight),
        child: Material(
          color: Constant.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                margin: EdgeInsets.only(top: Constant.CONTAINER_SIZE_45),
                decoration: BoxDecoration(
                  color: Constant.WHITE_PRIMARY,
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_25)),
                ),
                child: widget.child,
              ),
              Positioned(
                top: Constant.SIZE_00,
                right: Constant.CONTAINER_SIZE_16,
                child: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).requestFocus(FocusNode());
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: EdgeInsets.all(Constant.SIZE_08),
                    decoration: BoxDecoration(
                      color: Constant.WHITE_PRIMARY,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: Constant.SIZE_06,
                        ),
                      ],
                    ),
                    child: Icon(Icons.close, size: Constant.CONTAINER_SIZE_20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
