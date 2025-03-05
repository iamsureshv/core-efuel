import 'package:efuelsoft/provider/common_Provider/LoginProvider/login_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginNotifierProvider = ChangeNotifierProvider((ref) => LoginState());
