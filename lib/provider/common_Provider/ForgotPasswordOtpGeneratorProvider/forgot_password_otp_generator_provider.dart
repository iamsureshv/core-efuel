
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/provider/common_Provider/ForgotPasswordOtpGeneratorProvider/forgot_password_otp_generator_notifier.dart';

final forgotPasswordOtpGeneratorNotifierProvider = ChangeNotifierProvider((ref)=> ForgotPasswordNotifierState());