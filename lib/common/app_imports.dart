// lib/common/app_exports.dart

// Dart packages
export 'dart:convert';
export 'dart:io';
// export 'dart:async';

// Flutter packages
export 'package:video_player/video_player.dart';
export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:flutter_svg/svg.dart';
export 'package:flutter/gestures.dart';
export 'package:fluttertoast/fluttertoast.dart';

//External Packages
export 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
export 'package:image_picker/image_picker.dart';
export 'package:geocoding/geocoding.dart';
export 'package:path_provider/path_provider.dart';
export 'package:collection/collection.dart';
export 'package:fl_chart/fl_chart.dart';
export 'package:table_calendar/table_calendar.dart';
// hide TextDirection from intl to avoid conflict with dart:ui
export 'package:intl/intl.dart' hide TextDirection;
export 'package:url_launcher/url_launcher.dart';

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
export 'package:efuelsoft/utility/sharedPreferenceUtil.dart';

// Services & Providers & Network
export 'package:efuelsoft/service/service.dart';
export 'package:efuelsoft/provider/provider_details.dart';
export 'package:efuelsoft/provider/provider.dart';
export 'package:efuelsoft/provider/DealersMarginProvider/dealers_margin_provider.dart';
export 'package:efuelsoft/provider/common_Provider/dropdownnotifier.dart';
export 'package:efuelsoft/provider/dropdown_notfier.dart';
export 'package:efuelsoft/provider/AddCreditCustomerProvider/add_credit_customer_provider.dart';
export 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
export 'package:efuelsoft/network/ApiCallPresentor.dart';
export 'package:efuelsoft/provider/LoginProvider/login_provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/approval_transaction_provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/dealer_margin_provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/fuel_storage_provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/nonFuel_StockDetails_Provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/fuelPrice_model.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
export 'package:efuelsoft/provider/initialsetup_Provider/shift_time_provider.dart';

// Models (grouped if desired)
export 'package:efuelsoft/model/attendance_model.dart';
export 'package:efuelsoft/model/credit_approval_model.dart';
export 'package:efuelsoft/model/view_fuel_purchase_model.dart';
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
export 'package:efuelsoft/model/common_dropdown_model.dart';
export 'package:efuelsoft/model/forgot_password_generator_otp_value.dart';
export 'package:efuelsoft/model/login_model.dart';

// Widgets
export 'package:efuelsoft/widgets/common_textfield.dart';
export 'package:efuelsoft/widgets/fuel_loader_widget.dart';
export 'package:efuelsoft/widgets/common_datefield.dart';
export 'package:efuelsoft/widgets/dotted_border_widget.dart';
export 'package:efuelsoft/widgets/preview_image_view.dart';
export 'package:efuelsoft/widgets/divider_widget.dart';
export 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';

// Admin & Manager Screens

export 'package:efuelsoft/Screens/admin/advance_salary/advance_salary_list.dart';
export 'package:efuelsoft/Screens/admin/announcements/new_announcements_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/audit_reports/all_audit_reports_list.dart';
export 'package:efuelsoft/Screens/admin/ceritficate/certificate_list.dart';
export 'package:efuelsoft/Screens/admin/compitator_analysis/compitator_analysis_screen.dart';
export 'package:efuelsoft/Screens/admin/cso_reports/cso_report_lists.dart';
export 'package:efuelsoft/Screens/admin/daily_compalince/daily_compalince_list.dart';
export 'package:efuelsoft/Screens/admin/dealer_margin/dealer_margin_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/dispensing_unit/despensing_unit_list.dart';
export 'package:efuelsoft/Screens/admin/fuel_price/fuel_price_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/profit_and_loss/profit_and_loss_list.dart';
export 'package:efuelsoft/Screens/admin_dashboard.dart';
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
export 'package:efuelsoft/Screens/admin/credits_manage_by_admin/add_credit_customer.dart';
export 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_customer_transaction.dart';
export 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
export 'package:efuelsoft/Screens/CommonScreens/login_screen.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_cal.dart';
export 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/sale_calculation_details_screen.dart';

// Customer Attedent

export 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_list.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/non_fuel_sale_list.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/shift_management/onshift_screen.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/advance_salary/create_advace_salary_bottom_sheet.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/fuel_credit_request_screen.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/non_fuel_credit_request_screen.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/credit_pending_approval_nonfuel.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/view_approved_fuel_credit.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/view_completed_fuel_credit.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/view_pending_fuel_credit.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/view_rejected_credit_bottom_sheet.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/customer_attendent_dashboard.dart';
export 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register_model.dart';

export 'package:efuelsoft/Screens/CommonScreens/forgot_password.dart';
export 'package:efuelsoft/Screens/setup/initials_setup.dart';
export 'package:efuelsoft/Screens/admin/advance_salary/view_selected_customer_salary_list.dart';

export 'package:efuelsoft/Screens/super_admin/upoloaded_detail_model.dart';
export 'package:efuelsoft/Screens/super_admin_dashboard.dart';
export 'package:efuelsoft/widgets/search_bar_widget.dart';

export 'package:efuelsoft/Screens/admin/add_product_type_and_name_bottom_sheet/add_product_type_and_name_bottom_sheet.dart';
export 'package:efuelsoft/widgets/custom_radio_button_widget.dart';

export 'package:device_info_plus/device_info_plus.dart';
export 'package:efuelsoft/service/show_push_notification_services.dart';
export 'package:firebase_core/firebase_core.dart';
export 'package:firebase_messaging/firebase_messaging.dart';
export 'package:flutter_local_notifications/flutter_local_notifications.dart';
export 'package:permission_handler/permission_handler.dart';
export 'package:efuelsoft/widgets/drag_indicator_widget.dart';
export 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/ceritficate/view_certificate.dart';
export 'package:efuelsoft/widgets/bottom_sheet_form.dart';
export 'package:efuelsoft/provider/common_form_fields_validation_provider/common_fields_validation_notifier.dart';
export 'package:efuelsoft/provider/common_form_fields_validation_provider/common_fields_validation_provider.dart';
export 'package:efuelsoft/provider/selected_image_provider.dart';
export 'package:efuelsoft/Screens/admin/expense/add_expenses_bottom_sheet.dart';

export 'package:efuelsoft/Screens/admin/expense/add_other_expenses_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/profit_and_loss/create_profit_and_loss.dart';
export 'package:efuelsoft/Screens/admin/profit_and_loss/view_profit_and_loss.dart';
export 'package:efuelsoft/Screens/admin/stock_level/fuel_stock_list_screen.dart';
export 'package:efuelsoft/Screens/admin/stock_level/non_fuel_stock_list_screen.dart';
export 'package:efuelsoft/Screens/super_admin/excel_upload_bottom_sheet.dart';
export 'package:file_picker/file_picker.dart';
export 'package:efuelsoft/Screens/super_admin/preview_uploaded_details.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/credit_management/advance_salary/view_advance_salary_bottom_sheet.dart';
export 'package:uuid/uuid.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/sales_details_screen.dart';
export 'package:efuelsoft/Screens/admin/profile/approve_settings_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/profile/notification_settings_bottom_sheet.dart';
export 'package:efuelsoft/Screens/admin/profile/transaction_bottom_sheet.dart';
export 'package:efuelsoft/Screens/Customer_Attedent/customer_attendant_dashboard/non_fuel_sale_chart.dart';
export 'package:efuelsoft/Screens/admin/employes_manage_by_admin/view_shift_details_bottomsheet.dart';
export 'package:efuelsoft/widgets/tab_button_lists.dart';
export 'package:efuelsoft/mixin/card_header_with_children.dart';
export 'package:efuelsoft/mixin/image_capture_mixin_class.dart';
export 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register/density_register_image_upload.dart';
export 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register_provider.dart';
export 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';

export 'package:efuelsoft/model/get_all_tank_and_fuel_type_model.dart';
