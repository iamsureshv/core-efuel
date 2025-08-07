import 'package:efuelsoft/Screens/super_admin/subscriber_details_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:excel/excel.dart';

class PreviewUploadedDetails extends ConsumerStatefulWidget {
  const PreviewUploadedDetails({super.key, required this.file});
  final File? file;

  @override
  ConsumerState<PreviewUploadedDetails> createState() =>
      _PreviewUploadedDetailsState();
}

class _PreviewUploadedDetailsState
    extends ConsumerState<PreviewUploadedDetails> {
  List<SubscriptionCustomer> customerList = [];
  final TextEditingController _searchWord = TextEditingController();
  bool _isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _parseAndLoadFile();
  }

  Future<void> _parseAndLoadFile() async {
    setState(() => _isLoading = true);
    try {
      final bytes = await widget.file!.readAsBytes();
      final excel = Excel.decodeBytes(bytes);

      final List<SubscriptionCustomer> customers = [];

      for (final table in excel.tables.keys) {
        final rows = excel.tables[table]!.rows;
        for (int i = 1; i < rows.length; i++) {
          final row = rows[i];
          customers.add(SubscriptionCustomer(
            fullName: row[0]?.value.toString() ?? '',
            email: row[1]?.value.toString() ?? '',
            userMobile: row[2]?.value.toString() ?? '',
            petrolPumpMobile: row[3]?.value.toString() ?? '',
            companyName: row[4]?.value.toString() ?? '',
            address: row[5]?.value.toString() ?? '',
            startDate: row[6]?.value.toString() ?? '',
            endDate: row[7]?.value.toString() ?? '',
            type: row[8]?.value.toString() ?? '',
          ));
        }
      }

      if (mounted) {
        setState(() {
          customerList = customers;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    final filteredData = customerList
        .where((item) =>
            item.fullName.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text("User Details",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w600, Constant.CONTAINER_SIZE_20)),
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => NavUtil.navigateToWithReplacement(
              context, const SuperAdminDashboardScreen()),
        ),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                child: _buildSearchBar(),
              ),
              Expanded(child: _buildUserList(filteredData)),
            ],
          ),
          if (_isLoading) Center(child: ColorLoader3()),
        ],
      ),
      bottomNavigationBar: _buildContinueButton(),
    );
  }

  Widget _buildSearchBar() => SearchBarWidget(
        placeholder: "Search by FullName",
        controller: _searchWord,
        onChanged: (value) {
          setState(() {});
          ref.read(searchQueryProvider.notifier).state = value;
        },
      );

  Widget _buildUserList(List<SubscriptionCustomer> users) {
    if (users.isEmpty) {
      return Center(
          child: Text("No data found",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16)));
    }

    return ListView.builder(
      itemCount: users.length,
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      itemBuilder: (context, index) {
        final user = users[index];
        return Container(
          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: ListTile(
            title: Text(user.fullName,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18)),
            subtitle: user.companyName.isNotEmpty
                ? Text(user.companyName,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14))
                : null,
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              NavUtil.navigateToPushScreen(
                  context, SubscriberDetailScreen(user: user));
            },
          ),
        );
      },
    );
  }

  Widget _buildContinueButton() => Padding(
        padding: EdgeInsets.all(Constant.SIZE_08),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _uploadFileToServer,
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
            ),
          ),
          child: Text(StringsUtil.CONTINUE_LABEL,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              )),
        ),
      );

  Future<void> _uploadFileToServer() async {
    if (!mounted) return;

    final networkConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();

    if (!networkConnected) {
      Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final params = {
        'filekeyname1': "file",
        'image1': widget.file,
        'url': "efuel/admin/uploadExcelforAdmin",
        'jsonKey1': "",
        'jsonData': <String, dynamic>{},
      };

      final response = await ref.read(addExpensesToAPiProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true && mounted) {
        Utils.showToasts(message!, context, ToastGravity.CENTER);
        NavUtil.navigateToPushScreen(
            context, const SuperAdminDashboardScreen());
      }
    } catch (e) {
      // Optionally log the error
      if (mounted) setState(() => _isLoading = false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
