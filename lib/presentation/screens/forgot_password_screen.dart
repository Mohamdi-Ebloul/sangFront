import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../../localization/app_localizations.dart';
import '../../data/services/api_service.dart';
import '../../utils/service_locator.dart';
import 'otp_verification_screen.dart';

/// Forgot password flow:
/// 1. Enter phone number
/// 2. Verify OTP via Firebase
/// 3. Enter new password
/// 4. Call backend to reset
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _primaryRed = Color(0xFFD32F2F);
  static const _backgroundPink = Color(0xFFFDF0F0);

  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedDialCode = '+222';
  String _completePhoneNumber = '';
  bool _isPhoneVerified = false;
  bool _isPasswordVisible = false;
  bool _isConfirmVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _buildFullPhoneNumber() {
    if (_completePhoneNumber.isNotEmpty) {
      return _completePhoneNumber.replaceAll(' ', '');
    }
    final rawPhone = _phoneController.text.trim().replaceAll(' ', '');
    final normalizedPhone =
        rawPhone.startsWith('0') ? rawPhone.substring(1) : rawPhone;
    return '$_selectedDialCode$normalizedPhone';
  }

  Future<void> _verifyPhone() async {
    if (_phoneController.text.isEmpty) {
      Fluttertoast.showToast(msg: context.tr('forgot_enter_phone'));
      return;
    }

    final fullPhone = _buildFullPhoneNumber();

    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(phoneNumber: fullPhone),
      ),
    );

    if (verified == true && mounted) {
      setState(() => _isPhoneVerified = true);
      Fluttertoast.showToast(msg: context.tr('forgot_phone_verified'));
    }
  }

  Future<void> _resetPassword() async {
    final newPassword = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (newPassword.isEmpty || confirm.isEmpty) {
      Fluttertoast.showToast(msg: context.tr('forgot_fill_passwords'));
      return;
    }
    if (newPassword.length < 6) {
      Fluttertoast.showToast(msg: context.tr('forgot_password_min'));
      return;
    }
    if (newPassword != confirm) {
      Fluttertoast.showToast(msg: context.tr('forgot_password_mismatch'));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = getIt<ApiService>();
      final fullPhone = _buildFullPhoneNumber();
      await apiService.resetPassword(phone: fullPhone, newPassword: newPassword);

      if (!mounted) return;

      Fluttertoast.showToast(msg: context.tr('forgot_success'));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      Fluttertoast.showToast(msg: context.tr('forgot_error'));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundPink,
      appBar: AppBar(
        backgroundColor: _primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(context.tr('forgot_title')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // Icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _primaryRed.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_reset_outlined,
                    color: _primaryRed,
                    size: 40,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  context.tr('forgot_subtitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // White card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Step 1: Phone ──
                    Text(
                      context.tr('forgot_step1'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntlPhoneField(
                      controller: _phoneController,
                      initialCountryCode: 'MR',
                      disableLengthCheck: true,
                      keyboardType: TextInputType.phone,
                      enabled: !_isPhoneVerified,
                      decoration: InputDecoration(
                        hintText: context.tr('login_phone_hint'),
                        hintStyle: const TextStyle(color: Colors.black26),
                        filled: true,
                        fillColor: _isPhoneVerified
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        suffixIcon: _isPhoneVerified
                            ? const Icon(Icons.check_circle,
                                color: Colors.green)
                            : null,
                      ),
                      onCountryChanged: (country) {
                        _selectedDialCode = country.dialCode.startsWith('+')
                            ? country.dialCode
                            : '+${country.dialCode}';
                      },
                      onChanged: (phone) {
                        _completePhoneNumber =
                            phone.completeNumber.replaceAll(' ', '');
                      },
                    ),

                    if (!_isPhoneVerified) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _verifyPhone,
                          icon: const Icon(Icons.sms_outlined, size: 18),
                          label: Text(
                            context.tr('forgot_send_otp'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],

                    // ── Step 2: New password ──
                    if (_isPhoneVerified) ...[
                      const SizedBox(height: 24),
                      Text(
                        context.tr('forgot_step2'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          hintStyle: const TextStyle(color: Colors.black26),
                          prefixIcon: const Icon(Icons.lock_outline,
                              color: Colors.black38, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off_outlined,
                              color: Colors.black45,
                            ),
                            onPressed: () => setState(
                                () => _isPasswordVisible = !_isPasswordVisible),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: !_isConfirmVisible,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          hintStyle: const TextStyle(color: Colors.black26),
                          prefixIcon: const Icon(Icons.verified_user_outlined,
                              color: Colors.black38, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isConfirmVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off_outlined,
                              color: Colors.black45,
                            ),
                            onPressed: () => setState(
                                () => _isConfirmVisible = !_isConfirmVisible),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _resetPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  context.tr('forgot_reset_action'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
