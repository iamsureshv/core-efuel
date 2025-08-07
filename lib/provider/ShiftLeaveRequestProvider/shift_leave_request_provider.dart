import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final shiftLeaveRequestProvider =
    ChangeNotifierProvider((ref) => ShiftLeaveRequestState());
