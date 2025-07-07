import 'package:efuelsoft/common/app_imports.dart';

final newlyAddedDropdownValueProvider = StateProvider<String?>((ref) => null);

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

  @override
  void initState() {
    super.initState();
    tempSelectedValue = widget.initialSelectedValue;
    _searchWord = TextEditingController();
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

    final double contentHeight = filteredData.isEmpty
        ? ((filteredData.length * 50).toDouble() + 150.0 + 60.0)
        : ((filteredData.length * 50).toDouble() + 150.0);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: contentHeight,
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
                _buildHeader(context),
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
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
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
        if (widget.isAddShow)
          Row(
            children: [
              IconButton(
                icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG,
                    color: Constant.BLACK_PRIMARY),
                onPressed: () => setState(() => showEdit = true),
              ),
              if (["product_type", "product_category", "product_name"]
                  .contains(widget.selectedType))
                IconButton(
                  icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                  onPressed: _handleAddNewItem,
                ),
            ],
          )
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return SearchBarWidget(
      placeholder: "Search by ${widget.title}",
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
        itemCount: filteredData.length,
        itemBuilder: (context, index) {
          final rawItem = filteredData[index];
          final parts = rawItem.split('#');
          final item = parts[0];
          final isEditable =
              parts.length > 1 && parts[1].toLowerCase() == 'true';

          return ListTile(
            onTap: () => setState(() => tempSelectedValue = item),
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
              groupValue: tempSelectedValue ?? '',
              onChanged: (value) => setState(() => tempSelectedValue = value),
              borderWidth: 1.5,
              size: Constant.CONTAINER_SIZE_24,
              selectedColor: Constant.GREEN_PRIMARY,
              unselectedColor: Constant.BLACK_PRIMARY,
            ),
            trailing: showEdit && isEditable
                ? _buildEditDeleteIcons(context, item)
                : const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  Widget _buildEditDeleteIcons(BuildContext context, String item) {
    final type = widget.selectedType;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
          onPressed: () async {
            Utils.showAnimatedBottomDialog(
              context: context,
              header: "",
              child: AddProductTypeAndNameBottomSheet(
                header: "Update Custom ${widget.title}",
                isEdit: true,
                selectedValue: item,
                selectedType: widget.selectedType,
              ),
            );

            await Future.delayed(const Duration(milliseconds: 300));
            final newValue = ref.read(newlyAddedDropdownValueProvider);
            if (newValue != null && newValue.isNotEmpty) {
              widget.onSelected(newValue);
              ref.read(newlyAddedDropdownValueProvider.notifier).state = null;
            }
          },
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
          onPressed: () async {
            await Utils.showCustomDialogueBox(
              context: context,
              title: "Confirm Deletion",
              message: "Are you sure you want to delete this $type?",
              onConfirm: () async {
                final params = {
                  'partUrl':
                      "${NetworkUrl.deleteDropdownUrl}?key=$type&value=$item&pumpId=$petrolPumpId"
                };
                final response =
                    await ref.read(deleteAuditReportProvider(params).future);
                final message = response.message?.isNotEmpty == true
                    ? response.message
                    : response.error;

                if (mounted && message?.isNotEmpty == true) {
                  ref.read(dropdownProvider.notifier).removeItem(type, item);

                  Utils.showToasts(
                      "Dropdown value deleted successfully",
                      // ignore: use_build_context_synchronously
                      context,
                      ToastGravity.CENTER);
                  setState(() => _isLoading = false);
                  // ignore: use_build_context_synchronously
                  NavUtil.onBackPressed(context);
                }
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return SizedBox(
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
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Future<void> _handleAddNewItem() async {
    ref.read(newlyAddedDropdownValueProvider.notifier).state = null;

    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: AddProductTypeAndNameBottomSheet(
        header: "Add Custom ${widget.title}",
        isEdit: false,
        selectedType: widget.selectedType,
      ),
    );

    await Future.delayed(const Duration(milliseconds: 300));
    final newValue = ref.read(newlyAddedDropdownValueProvider);
    if (newValue != null && newValue.isNotEmpty) {
      widget.onSelected(newValue);
      ref.read(newlyAddedDropdownValueProvider.notifier).state = null;
    }
  }
}
