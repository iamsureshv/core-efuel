import 'package:efuelsoft/common/app_imports.dart';

class CommonDropdownBottomSheet extends ConsumerStatefulWidget {
  final String selectedType;
  final String title;
  final Function(String) onSelected;
  final String? initialSelectedValue;
  final bool isAddShow;

  const CommonDropdownBottomSheet(
      {Key? key,
      required this.selectedType,
      required this.title,
      required this.onSelected,
      required this.initialSelectedValue,
      this.isAddShow = false})
      : super(key: key);

  @override
  ConsumerState<CommonDropdownBottomSheet> createState() =>
      _CommonDropdownBottomSheetState();
}

class _CommonDropdownBottomSheetState
    extends ConsumerState<CommonDropdownBottomSheet> {
  late TextEditingController _searchWord;
  String? tempSelectedValue;
  bool _isLoading = false;
  bool showEdit = false;
  int petrolPumpId = 0;
  int? selectedIndex;

  @override
  void initState() {
    super.initState();
    _searchWord = TextEditingController();
    tempSelectedValue = widget.initialSelectedValue;

    // Prefill selectedIndex based on initialSelectedValue
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dropdownData = ref.read(dropdownProvider);
      final dropdownItems =
          Utils.getDropdownItems(widget.selectedType, dropdownData);

      final index = dropdownItems.indexWhere((element) {
        final item = element.split('#')[0];
        return item == widget.initialSelectedValue;
      });

      if (index != -1) {
        setState(() {
          selectedIndex = index;
          tempSelectedValue = dropdownItems[index].split('#')[0];
        });
      }
    });

    Utils.printLog("Selected Dropdown Type ${widget.selectedType}");
    _fetchPetrolPumpId();
  }

  Future<void> _fetchPetrolPumpId() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() => petrolPumpId = pumpId);
  }

  @override
  void dispose() {
    _searchWord.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final dropdownData = ref.watch(dropdownProvider);
    final dropdownItems =
        Utils.getDropdownItems(widget.selectedType, dropdownData);

    final filteredData = dropdownItems
        .where((item) => item.toLowerCase().contains(searchQuery))
        .toList();

    // final double contentHeight = filteredData.isEmpty
    //     ? ((filteredData.length * 50).toDouble() + 200.0)
    //     : ((filteredData.length * 50).toDouble() + 150.0);

    // Screen half height
    final double maxAllowedHeight = MediaQuery.of(context).size.height * 0.8;

    // Calculate dynamic height
    double calculatedHeight;
    if (filteredData.isEmpty) {
      calculatedHeight = 200.0; // default height if no data
    } else {
      calculatedHeight = (filteredData.length * 45).toDouble() + 150.0;
    }

    // Ensure height does not exceed half screen
    final double finalHeight = calculatedHeight > maxAllowedHeight
        ? maxAllowedHeight
        : calculatedHeight;

    return Container(
      // height: contentHeight,
      height: finalHeight,

      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constant.CONTAINER_SIZE_16),
        ),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showEdit) SizedBox(height: Constant.SIZE_10),
              _buildHeader(context, dropdownItems),
              if (showEdit) SizedBox(height: Constant.SIZE_10),
              if (widget.selectedType == "product_name") ...[
                const SizedBox(height: 12),
                _buildSearchField(context),
                SizedBox(height: Constant.SIZE_08),
              ],
              _buildList(filteredData, context),
              const SizedBox(height: 12),
              _buildActionButton(context),
            ],
          ),
          if (_isLoading) Center(child: ColorLoader3()),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, List<String> dropdownItems) {
    return Row(
      children: [
        Expanded(
          child: Text(
            showEdit
                ? "Edit ${widget.title.replaceAll('*', '').trim()}"
                : widget.title.replaceAll('*', '').trim(),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w700,
              Constant.CONTAINER_SIZE_22,
            ),
          ),
        ),
        if (widget.isAddShow && !showEdit)
          Row(
            children: [
              // if (["product_type", "product_category", "product_name"]
              //     .contains(widget.selectedType))
              if (["product_type", "product_category", "product_name"]
                      .contains(widget.selectedType) &&
                  dropdownItems.isNotEmpty)
                IconButton(
                  icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG,
                      height: 18, color: Constant.BLACK_PRIMARY),
                  onPressed: () => setState(() => showEdit = true),
                ),
              if (["product_type", "product_category", "product_name"]
                  .contains(widget.selectedType))
                IconButton(
                  icon: SvgPicture.asset(
                    "assets/svgs/add_plus.svg",
                    height: 20,
                  ),
                  onPressed: _handleAddNewItem,
                ),
            ],
          )
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    String cleanedTitle = widget.title.replaceAll('*', '').trim();
    String label = "Search by $cleanedTitle";
    return SearchBarWidget(
      placeholder: label,
      controller: _searchWord,
    );
  }

  Widget _buildList(List<String> filteredData, BuildContext context) {
    if (filteredData.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            'No data found${_searchWord.text.isNotEmpty ? ' with "${_searchWord.text}"' : ''}',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: filteredData.length,
        itemBuilder: (context, index) {
          final rawItem = filteredData[index];
          final parts = rawItem.split('#');
          final item = parts[0];
          final isEditable =
              parts.length > 1 && parts[1].toLowerCase() == 'true';
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = index;
                tempSelectedValue = filteredData[index].split('#')[0];
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
              ),
              child: Container(
                // color: Constant.RED_PRIMARY,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CustomRadioButton(
                      value: index.toString(),
                      groupValue: selectedIndex.toString(),
                      onChanged: (value) {
                        final parsedIndex = int.tryParse(value ?? "");
                        if (parsedIndex != null &&
                            parsedIndex < filteredData.length) {
                          setState(() {
                            selectedIndex = parsedIndex;
                            tempSelectedValue =
                                filteredData[parsedIndex].split('#')[0];
                          });
                        }
                      },
                      borderWidth: 1.5,
                      size: Constant.CONTAINER_SIZE_24,
                      selectedColor: Constant.GREEN_PRIMARY,
                      unselectedColor: Constant.BLACK_PRIMARY,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ),
                    if (showEdit && isEditable)
                      Container(
                          // color: Constant.GREEN_PRIMARY,
                          child: _buildEditDeleteIcons(context, item)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditDeleteIcons(BuildContext context, String item) {
    final title = widget.title;
    final type = widget.selectedType;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () async {
            ref.invalidate(commonFormFieldsValidationProvider);
            Utils.showAnimatedBottomDialog(
              context: context,
              header: "",
              child: AddProductTypeAndNameBottomSheet(
                header: "Edit Custom ${widget.title}",
                isEdit: true,
                selectedValue: item,
                selectedType: widget.selectedType,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(6.0), // small tappable area
            child: SvgPicture.asset(
              ImageAndSvgUtils.EDIT_SVG,
              height: 16,
              width: 16,
            ),
          ),
        ),
        const SizedBox(width: 16),
        InkWell(
          onTap: () async {
            await Utils.showCustomDialogueBox(
              context: context,
              title: "Confirm Deletion",
              message: "Are you sure you want to delete this $title?",
              onConfirm: () async {
                setState(() => _isLoading = true);

                final params = {
                  'partUrl':
                      "${NetworkUrl.deleteDropdownUrl}?key=$type&value=$item&pumpId=$petrolPumpId"
                };
                final response =
                    await ref.read(deleteAuditReportProvider(params).future);
                final message = response.message?.isNotEmpty == true
                    ? response.message
                    : response.error;
                ref.read(dropdownProvider.notifier).removeItem(type, item);
                setState(() {
                  _isLoading = false;
                  tempSelectedValue = '';
                });
                if (mounted && message != null && message.isNotEmpty) {
                  if (message.trim() == "Failed to delete dropdown value.") {
                    Utils.showToasts(
                        "Deleted Successfully", context, ToastGravity.CENTER);
                    NavUtil.onBackPressed(context);
                    setState(() => _isLoading = false);
                  } else {
                    Utils.showToasts(message, context, ToastGravity.CENTER);
                    NavUtil.onBackPressed(context);
                  }
                }
              },
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: SvgPicture.asset(
              ImageAndSvgUtils.TRASH_BIN_SVG,
              height: 16,
              width: 16,
            ),
          ),
        ),
      ],
    );
  }

  // Widget _buildEditDeleteIcons(BuildContext context, String item) {
  //   final title = widget.title;
  //   final type = widget.selectedType;

  //   return Row(
  //     mainAxisSize: MainAxisSize.min,
  //     // padding: EdgeInsets.zero,
  //     children: [
  //       IconButton(
  //         iconSize: 10,
  //         padding: EdgeInsets.zero,
  //         icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
  //         onPressed: () async {
  //           ref.invalidate(commonFormFieldsValidationProvider);
  //           Utils.showAnimatedBottomDialog(
  //             context: context,
  //             header: "",
  //             child: AddProductTypeAndNameBottomSheet(
  //               header: "Edit Custom ${widget.title}",
  //               isEdit: true,
  //               selectedValue: item,
  //               selectedType: widget.selectedType,
  //             ),
  //           );
  //         },
  //       ),
  //       const SizedBox(width: 4),
  //       IconButton(
  //                   iconSize: 10,

  //         padding: EdgeInsets.zero,
  //         icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
  //         onPressed: () async {
  //           await Utils.showCustomDialogueBox(
  //             context: context,
  //             title: "Confirm Deletion",
  //             message: "Are you sure you want to delete this $title?",
  //             onConfirm: () async {
  //               setState(() => _isLoading = true);

  //               final params = {
  //                 'partUrl':
  //                     "${NetworkUrl.deleteDropdownUrl}?key=$type&value=$item&pumpId=$petrolPumpId"
  //               };
  //               final response =
  //                   await ref.read(deleteAuditReportProvider(params).future);
  //               final message = response.message?.isNotEmpty == true
  //                   ? response.message
  //                   : response.error;
  //               ref.read(dropdownProvider.notifier).removeItem(type, item);
  //               setState(() {
  //                 _isLoading = false;
  //                 tempSelectedValue = '';
  //               });
  //               if (mounted && message != null && message.isNotEmpty) {
  //                 if (message.trim() == "Failed to delete dropdown value.") {
  //                   Utils.showToasts(
  //                       "Deleted Successfully", context, ToastGravity.CENTER);
  //                   NavUtil.onBackPressed(context);
  //                   setState(() => _isLoading = false);
  //                 } else {
  //                   Utils.showToasts(message, context, ToastGravity.CENTER);
  //                   NavUtil.onBackPressed(context);
  //                 }
  //               }
  //             },
  //           );
  //         },
  //       ),
  //     ],
  //   );
  // }

  Widget _buildActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: (selectedIndex != null)
            ? () {
                widget.onSelected(tempSelectedValue ?? '');
                NavUtil.onBackPressed(context);
              }
            : null,
        // onPressed:
        //     (tempSelectedValue != null && tempSelectedValue!.trim().isNotEmpty)
        //         ? () {
        //             widget.onSelected(tempSelectedValue!);
        //             NavUtil.onBackPressed(context);
        //           }
        //         : null,
        style: AppStyles.alertBoxButtonStyle(),
        child: Text(
          StringsUtil.CONTINUE_LABEL,
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Future<void> _handleAddNewItem() async {
    ref.invalidate(commonFormFieldsValidationProvider);

    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: AddProductTypeAndNameBottomSheet(
        header: "Add Custom ${widget.title}",
        isEdit: false,
        selectedType: widget.selectedType,
      ),
    );
  }
}
