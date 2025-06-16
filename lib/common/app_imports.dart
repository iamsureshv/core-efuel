// lib/common/app_imports.dart

// Dart packages
export 'dart:convert';
export 'dart:io';

// Flutter packages
export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:flutter_svg/svg.dart';
export 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
export 'package:image_picker/image_picker.dart';
export 'package:geocoding/geocoding.dart';
export 'package:path_provider/path_provider.dart';
export 'package:fluttertoast/fluttertoast.dart';
export 'package:flutter/gestures.dart';

// hide TextDirection from intl to avoid conflict with dart:ui
export 'package:intl/intl.dart' hide TextDirection;

// Utilities
export 'package:efuelsoft/utility/network_url.dart';
export 'package:efuelsoft/utility/strings_utility.dart';
export 'package:efuelsoft/utility/utils.dart';
export 'package:efuelsoft/utility/customappbar.dart';
export 'package:efuelsoft/utility/image_svg_utility.dart';
export 'package:efuelsoft/utility/nav_util.dart';
export 'package:efuelsoft/utility/constant.dart';
export 'package:efuelsoft/utility/styles_utility.dart';
export 'package:efuelsoft/utility/list_util.dart';

// Services & Providers
export 'package:efuelsoft/service/service.dart';
export 'package:efuelsoft/provider/provider_details.dart';
export 'package:efuelsoft/provider/provider.dart';
export 'package:efuelsoft/provider/DealersMarginProvider/dealers_margin_provider.dart';

// Models (grouped if desired)
export 'package:efuelsoft/model/attendance_model.dart';
export 'package:efuelsoft/model/credit_approval_model.dart';
export 'package:efuelsoft/model/view_fuel_purchase_model.dart';
export 'package:efuelsoft/model/sales_calculation_model/view_fuel_sales_calculation_model.dart';
export 'package:efuelsoft/model/paymentDetail_model.dart';
export 'package:efuelsoft/model/create_sales_calculation_model.dart';
export 'package:efuelsoft/provider/SalesCalculationProvider/create_sales_calculation_provider.dart';
export 'package:efuelsoft/model/advance_and_credit_list_model.dart';
export 'package:efuelsoft/model/all_complaines_list_model.dart';
export 'package:efuelsoft/model/all_credit_customer_tranaction_model.dart';
export 'package:efuelsoft/model/all_dg_fuel_and_expense_model.dart';
export 'package:efuelsoft/model/all_transaction_type_model.dart';
export 'package:efuelsoft/model/approvals_models/pending_expanses_approval_model.dart';
export 'package:efuelsoft/model/approvals_models/sales_calculation_approval_model.dart';
export 'package:efuelsoft/model/approved_request_list_model.dart';
export 'package:efuelsoft/model/certificate_list_model.dart';
export 'package:efuelsoft/model/closing_volume_list_model.dart';
export 'package:efuelsoft/model/compitator_list_model.dart';
export 'package:efuelsoft/model/compitator_performance_list_model.dart';
export 'package:efuelsoft/model/credit_advance_salary_list_model.dart';
export 'package:efuelsoft/model/credit_payment_approval_model.dart';
export 'package:efuelsoft/model/cso_reports_list_model.dart';
export 'package:efuelsoft/model/dashboard_models/payment_and_credit_model.dart';
export 'package:efuelsoft/model/dashboard_models/sales_and_purchase_fuel_model.dart';
export 'package:efuelsoft/model/dashboard_revenue_model.dart';
export 'package:efuelsoft/model/densityList_model.dart';
export 'package:efuelsoft/model/density_model.dart';
export 'package:efuelsoft/model/despensing_unit_list_model.dart';
export 'package:efuelsoft/model/dip_and_stock_model.dart';
export 'package:efuelsoft/model/dispensing_unitList_model.dart';
export 'package:efuelsoft/model/employee_attendance_model.dart';
export 'package:efuelsoft/model/employee_list_model.dart';
export 'package:efuelsoft/model/expenseSalecalculation.dart';
export 'package:efuelsoft/model/expenses_list_model.dart';
export 'package:efuelsoft/model/fuel_stock_levels_model.dart';
export 'package:efuelsoft/model/fuel_type_list_model.dart';
export 'package:efuelsoft/model/getCreate_Nonfuel_detail_model.dart';
export 'package:efuelsoft/model/get_all_audit_report.dart';
export 'package:efuelsoft/model/get_all_month_profit_loss_model.dart';
export 'package:efuelsoft/model/get_credit_list_model.dart';
export 'package:efuelsoft/model/get_cso_reports_view_model.dart';
export 'package:efuelsoft/model/get_editable_competator_model.dart';
export 'package:efuelsoft/model/get_yesterday_sales_calculation_model.dart';
export 'package:efuelsoft/model/meeter_reading_model.dart';
export 'package:efuelsoft/model/notification_list_model.dart';
export 'package:efuelsoft/model/pending_approval_list_model.dart';
export 'package:efuelsoft/model/price_details_model.dart';
export 'package:efuelsoft/model/purchase_list_model.dart';
export 'package:efuelsoft/model/sales_calculation_list.dart';
export 'package:efuelsoft/model/shift_add_and_delete_model.dart';
export 'package:efuelsoft/model/stock_level_model.dart';
export 'package:efuelsoft/model/success_error_message_model.dart';
export 'package:efuelsoft/model/user_profile_model.dart';
export 'package:efuelsoft/model/view_approved_fuel_credit_model.dart';
export 'package:efuelsoft/model/view_complaines_model.dart';
export 'package:efuelsoft/model/view_credit_customer_profile_model.dart';
export 'package:efuelsoft/model/view_cso_report_model.dart';
export 'package:efuelsoft/model/view_employee_details_model.dart';
export 'package:efuelsoft/model/view_expanse_model.dart';
export 'package:efuelsoft/model/view_leave_and_pending_model.dart';
export 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
export 'package:efuelsoft/model/view_audit_details_report_model.dart';
export 'package:efuelsoft/model/view_other_expenses_model.dart';

// Widgets
export 'package:efuelsoft/widgets/common_textfield.dart';
export 'package:efuelsoft/widgets/fuel_loader_widget.dart';
export 'package:efuelsoft/widgets/common_datefield.dart';
export 'package:efuelsoft/widgets/dotted_border_widget.dart';
export 'package:efuelsoft/widgets/preview_image_view.dart';
export 'package:efuelsoft/widgets/divider_widget.dart';
export 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';

// Admin & Manager Screens

export 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/fuel_sales_calculation_details.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/view_sales_summary_report.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/payment_details_tab.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/preview_sale_calculation_screens/preview_fuel_sale_data.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/preview_sale_calculation_screens/preview_payment_type.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/preview_sale_calculation_screens/summary_report_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_tabs_list.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/preview_sale_calculation_screens/salecalculation_preview.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/edit_non_fuel_product_bottom_sheet.dart';

export 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/credits_manage_by_admin/admin_credit_list.dart';
export 'package:efuelsoft/provider/AddCreditCustomerProvider/add_credit_customer_provider.dart';
export 'package:efuelsoft/Screens/admin/credits_manage_by_admin/add_credit_customer.dart';
export 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_customer_transaction.dart';
export 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
