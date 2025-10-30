import 'package:efuelsoft/common/app_imports.dart';

class DeleteCompetitorBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  const DeleteCompetitorBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<DeleteCompetitorBottomSheet> createState() =>
      _DeleteCompetitorBottomSheetState();
}

class _DeleteCompetitorBottomSheetState
    extends ConsumerState<DeleteCompetitorBottomSheet> {
  bool _isLoading = false;
  List<String> selectedPrimary = [];

  int petrolPumpId = 0;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    if (mounted) {
      setState(() {
        petrolPumpId = pumpId;
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getPrimaryCompitatorUrl,
    });

    final competitorList =
        ref.watch(getprimaryCompitatorProvider(primaryCompetitorParams));

    return Stack(
      children: [
        competitorList.when(
          data: (data) => _buildContent(data.competitorList ?? []),
          loading: () => const Center(child: ColorLoader3()),
          error: (e, _) => SizedBox(
            height: Constant.CONTAINER_SIZE_320,
            child: Center(
              child: Text(e.toString()),
            ),
          ),
        ),
        if (_isLoading)
          const Positioned.fill(child: Center(child: ColorLoader3())),
      ],
    );
  }

  Widget _buildContent(List<String> competitors) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_10),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildHeader(),
            SizedBox(height: Constant.SIZE_10),
            _buildDropdownCard(
              title: "Competitor Name*",
              items: competitors,
              selectedValues: selectedPrimary,
              onItemsSelected: (selected) {
                setState(() {
                  selectedPrimary = selected;
                });
              },
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            _buildSubmitButton(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.header,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_48,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
          padding: EdgeInsets.symmetric(
            vertical: Constant.CONTAINER_SIZE_12,
          ),
        ),
        onPressed: _confirmAndSubmit,
        child: Text(
          'Submit',
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndSubmit() async {
    if (selectedPrimary.isEmpty) {
      Utils.showToasts("Please select at least one competitor", context,
          ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to remove this competitor from the system? This action cannot be undone.",
      onConfirm: _handleDelete,
    );
  }

  Future<void> _handleDelete() async {
    setState(() => _isLoading = true);

    try {
      final params = {
        'requestData': selectedPrimary,
        'url': NetworkUrl.deleteCompitatorUrl,
      };

      final responseData =
          await ref.read(deleteCompitatorProvider(params).future);

      final message = responseData.message?.isNotEmpty == true
          ? responseData.message
          : responseData.error;

      if (message?.isNotEmpty == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Utils.showToasts(message!, context, ToastGravity.CENTER);

          if (mounted) {
            setState(() => _isLoading = false);
            ref.invalidate(getprimaryCompitatorProvider);
            ref.invalidate(getCompitatorPerformaceProvider);
          }
          NavUtil.onBackPressed(context);
        });
      }
    } catch (e) {
      Utils.printLog('Delete error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildDropdownCard({
    required String title,
    required List<String> items,
    required List<String> selectedValues,
    required Function(List<String>) onItemsSelected,
  }) {
    final scrollController = ScrollController();
    double contentHeight = (items.length * Constant.CONTAINER_SIZE_50) +
        Constant.CONTAINER_SIZE_10;
    double maxHeight = Constant.CONATAINER_SIZE_400;

    return Container(
      height: contentHeight > maxHeight ? maxHeight : contentHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_16),
        color: Constant.WHITE_PRIMARY,
      ),
      child: Scrollbar(
        controller: scrollController,
        thumbVisibility: true,
        thickness: Constant.SIZE_04,
        radius: Radius.circular(Constant.SIZE_08),
        child: ListView.builder(
          controller: scrollController,
          padding: EdgeInsets.only(
            top: Constant.SIZE_00,
            bottom: Constant.SIZE_00,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = selectedValues.contains(item);

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    selectedValues.remove(item);
                  } else {
                    selectedValues.add(item);
                  }
                });
                onItemsSelected(selectedValues);
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.SIZE_06, vertical: Constant.SIZE_10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item,
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16),
                      ),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_12),
                    Container(
                      height: Constant.CONTAINER_SIZE_22,
                      width: Constant.CONTAINER_SIZE_22,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: isSelected
                                ? Constant.GREEN_PRIMARY
                                : Colors.grey,
                            width: Constant.SIZE_01),
                        borderRadius: BorderRadius.circular(Constant.SIZE_05),
                        color: isSelected
                            ? Constant.GREEN_PRIMARY
                            : Colors.transparent,
                      ),
                      child: isSelected
                          ? Icon(Icons.check,
                              size: Constant.CONTAINER_SIZE_16,
                              color: Constant.WHITE_PRIMARY)
                          : null,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
