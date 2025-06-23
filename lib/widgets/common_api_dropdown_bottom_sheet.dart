import 'package:efuelsoft/Screens/admin/add_product_type_and_name_bottom_sheet/add_product_type_and_name_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/custom_radio_button_widget.dart';

class CommonDropdownBottomSheet extends ConsumerStatefulWidget {
  final String selectedType;
  final String title;
  final Function(String) onSelected;

  const CommonDropdownBottomSheet({
    Key? key,
    required this.selectedType,
    required this.title,
    required this.onSelected,
  }) : super(key: key);

  @override
  CommonDropdownBottomSheetState createState() =>
      CommonDropdownBottomSheetState();
}

class CommonDropdownBottomSheetState
    extends ConsumerState<CommonDropdownBottomSheet> {
  String? tempSelectedValue;
  late TextEditingController _searchWord;
  bool _isLoading = false;
  @override
  void initState() {
    super.initState();
    tempSelectedValue = widget.selectedType;
    _searchWord = TextEditingController();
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
    Utils.printLog("$dropdownData");
    List<String> dropdownItems =
        Utils.getDropdownItems(widget.selectedType, dropdownData);
    Utils.printLog("$dropdownItems");

    final filteredData = dropdownItems
        .where((item) => item.toLowerCase().contains(searchQuery))
        .toList();
    double contentHeight = (filteredData.length * 50) + 140;
    double maxHeight = 400;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(Constant.CONTAINER_SIZE_16)),
          color: Constant.WHITE_PRIMARY,
        ),
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        height: widget.title == "Product Name*"
            ? maxHeight
            : contentHeight > maxHeight
                ? maxHeight
                : contentHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w700,
                      Constant.CONTAINER_SIZE_22,
                    ),
                  ),
                ),
                if (widget.selectedType == "product_type" ||
                    widget.selectedType == "product_name")
                  IconButton(
                    icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                    onPressed: () {
                      NavUtil.onBackPressed(context);
                      Utils.printLog("Selected Typ ${widget.selectedType}");
                      Utils.showAnimatedBottomDialog(
                        context: context,
                        header: "",
                        child: AddProductTypeAndNameBottomSheet(
                          header: "Add Custom Product Type",
                          isEdit: false,
                          selectedType: widget.selectedType,
                        ),
                      );
                    },
                  ),
              ],
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            if (widget.title == "Product Name*")
              TextField(
                inputFormatters: [
                  FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
                ],
                keyboardType: TextInputType.visiblePassword,
                controller: _searchWord,
                onChanged: (value) {
                  ref.watch(searchQueryProvider.notifier).state = value;
                },
                decoration: InputDecoration(
                  prefixIcon: IconButton(
                    icon: SvgPicture.asset(
                      ImageAndSvgUtils.SEARCH_SVG,
                      color: Constant.BLACK_SECONDARY,
                    ),
                    onPressed: () {},
                  ),
                  suffixIcon: (_searchWord.text.isNotEmpty)
                      ? IconButton(
                          icon: SvgPicture.asset(
                            ImageAndSvgUtils.CLOSE_SVG,
                            color: Constant.BLACK_SECONDARY,
                          ),
                          onPressed: () {
                            _searchWord.clear();
                            ref.invalidate(searchQueryProvider);
                          },
                        )
                      : const SizedBox(),

                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10,
                  ),
                  hintText: "Search by Product Name",
                  hintStyle: AppStyles.customTextStyle(
                    context,
                    const Color(0xFFC6C6C6),
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                  filled: true,
                  fillColor: Constant.WHITE_PRIMARY,
                  // Default Border
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Constant.BLACK_SECONDARY,
                      width: 0.3,
                    ),
                  ),

                  // Focused Border (When clicked)
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF007A4D),
                      width: 1.5,
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Constant.BLACK_SECONDARY,
                      width: 0.2,
                    ),
                  ),
                ),
              ),
            if (widget.title == "Product Name*")
              SizedBox(height: Constant.SIZE_08),
            Expanded(
              child: filteredData.isEmpty
                  ? Center(
                      child: Text(
                        'No data found with the search key ${_searchWord.text}',
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredData.length,
                      itemBuilder: (context, index) {
                        final item = filteredData[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              tempSelectedValue = item;
                            });
                          },
                          child: ListTile(
                            title: Text(
                              item,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                            leading: CustomRadioButton(
                              value: item,
                              groupValue: tempSelectedValue!,
                              onChanged: (value) {
                                setState(() {
                                  tempSelectedValue = value!;
                                });
                              },
                              borderWidth: 1.5,
                              size: Constant.CONTAINER_SIZE_24,
                              selectedColor: Constant.GREEN_PRIMARY,
                              unselectedColor: Constant.BLACK_PRIMARY,
                            ),
                            dense: true,
                            trailing: (widget.selectedType == "product_type" ||
                                    widget.selectedType == "product_name")
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          NavUtil.onBackPressed(context);

                                          Utils.showAnimatedBottomDialog(
                                            context: context,
                                            header: "",
                                            child:
                                                AddProductTypeAndNameBottomSheet(
                                              header:
                                                  "Update Custom Product Type",
                                              isEdit: true,
                                              selectedValue: item,
                                              selectedType: widget.selectedType,
                                            ),
                                          );
                                        },
                                        icon: SvgPicture.asset(
                                            ImageAndSvgUtils.EDIT_SVG),
                                        color: Constant.BLACK_PRIMARY,
                                      ),
                                      const SizedBox(width: 4),
                                      IconButton(
                                        onPressed: () async {
                                          await Utils.showCustomDialogueBox(
                                              context: context,
                                              title: "Confirm Deletion",
                                              message:
                                                  "Are you sure you want to delete this ${widget.selectedType}? This action cannot be undone.",
                                              onConfirm: () async {
                                                final params = {
                                                  'partUrl':
                                                      "${NetworkUrl.deleteDropdownUrl}?key=productCategory&value=$item&pumpId=2"
                                                };

                                                final responseData =
                                                    await ref.read(
                                                        deleteAuditReportProvider(
                                                                params)
                                                            .future);

                                                final message = responseData
                                                            .message
                                                            ?.isNotEmpty ==
                                                        true
                                                    ? responseData.message
                                                    : responseData.error;

                                                if (message != null &&
                                                    message.isNotEmpty) {
                                                  if (mounted) {
                                                    Utils.showToasts(
                                                      message,
                                                      // ignore: use_build_context_synchronously
                                                      context,
                                                      ToastGravity.CENTER,
                                                    );
                                                    // ref.invalidate(
                                                    //     getAllAuditReportProvider);
                                                    setState(() =>
                                                        _isLoading = false);
                                                    // ignore: use_build_context_synchronously
                                                    NavUtil.onBackPressed(
                                                        context);
                                                  }
                                                } else {
                                                  if (mounted) {
                                                    setState(() =>
                                                        _isLoading = false);
                                                  }
                                                }
                                              });
                                        },
                                        icon: SvgPicture.asset(
                                            ImageAndSvgUtils.TRASH_BIN_SVG),
                                        color: Constant.BLACK_PRIMARY,
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: tempSelectedValue != null
                    ? () {
                        widget.onSelected(tempSelectedValue!);
                        NavUtil.onBackPressed(context);
                      }
                    : null,
                style: AppStyles.alertBoxButtonStyle(),
                child: Text(
                  StringsUtil.CONTINUE_LABEL,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
