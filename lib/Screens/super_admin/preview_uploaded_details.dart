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
          margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
          decoration: AppStyles.listCardContainerDecoration(context),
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
          child: Text("Continue",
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
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}


// import 'package:efuelsoft/Screens/super_admin/upoloaded_detail_model.dart';
// import 'package:efuelsoft/Screens/super_admin_dashboard.dart';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:excel/excel.dart';

// class PreviewUploadedDetails extends ConsumerStatefulWidget {
//   const PreviewUploadedDetails({super.key, required this.file});
//   final File? file;

//   @override
//   PreviewUploadedDetailsState createState() => PreviewUploadedDetailsState();
// }

// class PreviewUploadedDetailsState
//     extends ConsumerState<PreviewUploadedDetails> {
//   String searchQuery = '';
//   String? selectedStatus;
//   String? selectedDesignation;
//   final TextEditingController _searchWord = TextEditingController();

//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   bool _isLoading = false;

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     Utils.printLog("Login User ID $userId");
//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   late List<SubscriptionCustomer> customerList = [];

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//     customerList = parseExcelFile(widget.file!);
//   }

//   List<SubscriptionCustomer> parseExcelFile(File file) {
//     final bytes = file.readAsBytesSync();
//     final excel = Excel.decodeBytes(bytes);
//     final List<SubscriptionCustomer> customers = [];

//     for (final table in excel.tables.keys) {
//       final rows = excel.tables[table]!.rows;

//       for (int i = 1; i < rows.length; i++) {
//         final row = rows[i];

//         customers.add(SubscriptionCustomer(
//           fullName: row[0]?.value.toString() ?? '',
//           email: row[1]?.value.toString() ?? '',
//           userMobile: row[2]?.value.toString() ?? '',
//           petrolPumpMobile: row[3]?.value.toString() ?? '',
//           companyName: row[4]?.value.toString() ?? '',
//           address: row[5]?.value.toString() ?? '',
//           startDate: row[6]?.value.toString() ?? '',
//         ));
//       }
//     }

//     return customers;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         surfaceTintColor: Constant.transparent,
//         backgroundColor: Constant.WHITE_SECONDARY,
//         title: Text(
//           "User Details",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w600,
//             Constant.CONTAINER_SIZE_20,
//           ),
//         ),
//         leading: IconButton(
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//           onPressed: () {
//             NavUtil.navigateToWithReplacement(context, const DashboardScreen());
//           },
//         ),
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: Stack(
//           children: [
//             Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       _buildSearchBar(),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: _buildEmployeeCard(),
//                 ),
//               ],
//             ),
//             if (_isLoading) Center(child: ColorLoader3())
//           ],
//         ),
//       ),
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: () async {
//               setState(() {
//                 _isLoading = true;
//               });
//               try {
//                 final params = {
//                   'filekeyname1': "file",
//                   'image1': widget.file,
//                   'url': "efuel/admin/uploadExcelforAdmin",
//                   'jsonKey1': "",
//                   'jsonData': <String, dynamic>{},
//                 };

//                 final SuccessErrorMessageModel responseData;

//                 responseData =
//                     await ref.read(addExpensesToAPiProvider(params).future);
//                 if (responseData != null) {
//                   String? message = responseData.message?.isNotEmpty == true
//                       ? responseData.message
//                       : responseData.error;

//                   Utils.printLog("Final Message: $message");

//                   if (message != null && message.isNotEmpty) {
//                     WidgetsBinding.instance.addPostFrameCallback((_) {
//                       Utils.showToasts(message, context, ToastGravity.CENTER);

//                       NavUtil.navigateToPushScreen(
//                           context, const SuperAdminDashboardScreen());

//                       if (mounted) {
//                         setState(() {
//                           _isLoading = false;
//                         });
//                       }
//                     });
//                   }
//                 }
//               } catch (e) {
//                 if (mounted) {
//                   setState(() {
//                     _isLoading = false;
//                   });
//                 }
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Constant.GREEN_PRIMARY,
//               padding: const EdgeInsets.symmetric(vertical: 16),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: Text(
//               "Continue",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.WHITE_PRIMARY,
//                 Constant.FONT_WEIGHT_500,
//                 Constant.CONTAINER_SIZE_16,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return TextField(
//       inputFormatters: [
//         FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
//       ],
//       style: AppStyles.customTextStyle(
//         context,
//         Constant.BLACK_PRIMARY,
//         FontWeight.w500,
//         Constant.CONTAINER_SIZE_18,
//       ),
//       keyboardType: TextInputType.visiblePassword,
//       controller: _searchWord,
//       onChanged: (value) => setState(() => searchQuery = value),
//       decoration: InputDecoration(
//         prefixIcon: IconButton(
//           icon: SvgPicture.asset(
//             ImageAndSvgUtils.SEARCH_SVG,
//             color: const Color(0xFF666666),
//           ),
//           onPressed: () {},
//         ),

//         suffixIcon: (_searchWord.text.isNotEmpty)
//             ? IconButton(
//                 icon: SvgPicture.asset(
//                   ImageAndSvgUtils.CLOSE_SVG,
//                   color: const Color(0xFF666666),
//                 ),
//                 onPressed: () {
//                   _searchWord.clear();
//                 },
//               )
//             : const SizedBox(),

//         contentPadding: const EdgeInsets.symmetric(
//           vertical: 10,
//         ),
//         hintText: "Search by FullName",
//         hintStyle: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_SECONDARY,
//           Constant.FONT_WEIGHT_400,
//           Constant.CONTAINER_SIZE_14,
//         ),
//         filled: true,
//         fillColor: Constant.WHITE_PRIMARY,
//         // Default Border
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(
//             color: Color(0xFF666666),
//             width: 0.3,
//           ),
//         ),

//         // Focused Border (When clicked)
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(
//             color: Color(0xFF007A4D), // Green Border when focused
//             width: 1.5,
//           ),
//         ),

//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(
//             color: Color(0xFF666666),
//             width: 0.2,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmployeeCard() {
//     final filteredData = customerList.where((item) {
//       return item.fullName
//           .toLowerCase()
//           .contains(_searchWord.text.toLowerCase());
//     }).toList();

//     if (filteredData.isEmpty) {
//       return Center(
//           child: Text(
//         "No data found",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           FontWeight.w500,
//           Constant.CONTAINER_SIZE_16,
//         ),
//       ));
//     }

//     return AnimatedSwitcher(
//       duration: const Duration(milliseconds: 400),
//       transitionBuilder: (Widget child, Animation<double> animation) {
//         return FadeTransition(
//           opacity: animation,
//           child: SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(0.1, 0),
//               end: Offset.zero,
//             ).animate(animation),
//             child: child,
//           ),
//         );
//       },
//       child: Padding(
//         key: const ValueKey('customerList'),
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: ListView.builder(
//           itemCount: filteredData.length,
//           itemBuilder: (context, index) {
//             final customer = filteredData[index];
//             var name = customer.fullName;
//             var company = customer.companyName.isNotEmpty == true
//                 ? customer.companyName
//                 : null;
//             return Container(
//               margin: const EdgeInsets.only(bottom: 10),
//               decoration: AppStyles.listCardContainerDecoration(context),
//               child: ListTile(
//                 title: Text(
//                   name,
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//                 subtitle: company != null
//                     ? Text(
//                         company,
//                         style: AppStyles.customTextStyle(
//                           context,
//                           const Color(0xFF666666),
//                           FontWeight.w500,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                       )
//                     : null,
//                 trailing: const Icon(Icons.chevron_right),
//                 onTap: () {},
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
