import 'package:efuelsoft/common/app_imports.dart';

class ListUtil {
  static final List<String> creditRequestList = [
    "Sales & Purchase",
    "Profit & Loss",
    "Credit & Payment",
  ];

  static final List<Map<String, dynamic>> featureItems = [
    {
      'icon': ImageAndSvgUtils.DENSITY_SVG,
      'label': 'Density',
      'color': const Color(0xFFCBDBFF)
    },
    {
      'icon': ImageAndSvgUtils.SALES_SVG,
      'label': 'Sales',
      'color': const Color(0xFFFFF1CB)
    },
    {
      'icon': ImageAndSvgUtils.STOCK_SVG,
      'label': 'Stock',
      'color': const Color(0xFFCBEAFF)
    },
    {
      'icon': ImageAndSvgUtils.APPROVALS_SVG,
      'label': 'Approval',
      'color': const Color(0xFFFFE1CB)
    },
  ];

  static final List<String> monthList = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  static final List<String> yearList = [
    "2020",
    "2021",
    "2022",
    "2023",
    "2024",
    "2025",
    "2026",
    "2027",
    "2028",
  ];

  static final List<String> competitorRequestList = [
    "Add Competitor",
    "Edit Competitor",
    "Remove Competitor"
  ];

  static final List<String> designationAdminList = [
    "Manager",
    "Customer Attendant",
  ];
  static final List<String> designationManagerList = [
    "Customer Attendant",
  ];
  static final List<String> repaymentTermsList = [
    "Weekly",
    "Fortnight",
    "Monthly",
  ];

  static final List<String> vehicleTypeList = [
    'Motorcycle',
    'Scooter',
    'Car',
    'SUV',
    'Van',
    'Pickup Truck',
    'Mini Truck',
    'Truck',
    'Trailer',
    'Tanker',
    'Bus',
    'Mini Bus',
    'Auto Rickshaw',
    'Electric Car',
    'Electric Bike',
    'Tractor',
    'Construction Vehicle',
    'Ambulance',
    'Fire Truck',
    'Garbage Truck',
  ];

  static final List<String> bloodGroupList = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static final List<String> shiftStatus = [
    'All',
    'InShift',
    'OffShift',
  ];

  static final List<String> shiftAttendanceStatus = [
    'Pending',
    'InShift',
    'OffShift',
    'Present',
    'Leave',
    'Rejected',
  ];

  static final List<String> titles = [
    'Pump Details',
    'Fuel Types',
    'Non-fuel Products',
    'Fuel Storage and Capacity',
    'Non-fuel Stock',
    'Operational Hours',
    'Fuel Price',
    'Sales Margin',
    'Admin Approvals',
    'Transaction',
  ];

  static final List<String> stockTypeList = ["Fuel", "Non-fuel"];

  static final List<String> oilDistributers = ['IOCL', 'BPCL', 'HPCL'];
}
