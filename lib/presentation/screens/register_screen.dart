import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../../localization/app_localizations.dart';
import '../../presentation/cubits/auth_cubit.dart';
import '../../utils/api_constants.dart';
import 'otp_verification_screen.dart';

/// Register Screen
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateNaissanceController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedBloodType;
  String? _selectedWilaya;
  String _selectedDialCode = '+222';
  String _completePhoneNumber = '';
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  static const _primaryRed = Color(0xFFD32F2F);
  static const _backgroundBeige = Color(0xFFF5F0EB);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateNaissanceController.dispose();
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

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
        letterSpacing: 0.8,
      ),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black26, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.black38, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF0EEEC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryRed, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      floatingLabelBehavior: FloatingLabelBehavior.never,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundBeige,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Fluttertoast.showToast(msg: context.tr('register_success'));
            Navigator.pushReplacementNamed(context, '/home');
          } else if (state is AuthFailure) {
            Fluttertoast.showToast(msg: state.message);
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Logo + brand name
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _primaryRed,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.water_drop,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      context.tr('app_name'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _primaryRed,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Title
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                    children: [
                      TextSpan(text: context.tr('register_title_prefix')),
                      TextSpan(
                        text: context.tr('register_title_highlight'),
                        style: TextStyle(color: _primaryRed),
                      ),
                      TextSpan(text: context.tr('register_title_suffix')),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  context.tr('register_subtitle'),
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),

                const SizedBox(height: 28),

                // White card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // NOM COMPLET
                      _sectionLabel(context.tr('register_full_name')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        decoration: _fieldDecoration(
                          label: context.tr('register_full_name'),
                          hint: 'Jean Dupont',
                          icon: Icons.person_outline,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // TELEPHONE
                      _sectionLabel(context.tr('login_phone')),
                      const SizedBox(height: 6),
                      IntlPhoneField(
                        controller: _phoneController,
                        initialCountryCode: 'MR',
                        disableLengthCheck: true,
                        keyboardType: TextInputType.phone,
                        invalidNumberMessage: context.tr('login_invalid_phone'),
                        onCountryChanged: (country) {
                          _selectedDialCode = country.dialCode.startsWith('+')
                              ? country.dialCode
                              : '+${country.dialCode}';
                        },
                        onChanged: (phone) {
                          _completePhoneNumber =
                              phone.completeNumber.replaceAll(' ', '');
                        },
                        decoration: _fieldDecoration(
                          label: context.tr('login_phone'),
                          hint: context.tr('login_phone_hint'),
                          icon: Icons.phone_outlined,
                        ),
                      ),

                      const SizedBox(height: 16),
                      // DATE DE NAISSANCE
                      _sectionLabel(context.tr('register_birth_date')),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _dateNaissanceController,
                        readOnly: true,
                        onTap: _pickDateNaissance,
                        decoration: _fieldDecoration(
                          label: context.tr('register_birth_date'),
                          hint: 'YYYY-MM-DD',
                          icon: Icons.calendar_today_outlined,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // WILAYA
                      _sectionLabel(context.tr('register_wilaya')),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedWilaya,
                        hint: Text(
                          context.tr('register_select_wilaya'),
                          style: TextStyle(color: Colors.black38, fontSize: 14),
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: _primaryRed),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.location_on_outlined,
                              color: Colors.black38, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF0EEEC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                        items: MauritanieWilayas.all.map((wilaya) {
                          return DropdownMenuItem(
                            value: wilaya,
                            child: Text(wilaya),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedWilaya = value);
                        },
                      ),


                      // GROUPE SANGUIN
                      _sectionLabel(context.tr('register_blood_group')),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedBloodType,
                        hint: Text(
                          context.tr('register_select_blood_group'),
                          style: TextStyle(color: Colors.black38, fontSize: 14),
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: _primaryRed),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.water_drop_outlined,
                              color: Colors.black38, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF0EEEC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                        items: BloodTypes.all.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedBloodType = value);
                        },
                      ),

                      const SizedBox(height: 16),

                      // MOT DE PASSE + CONFIRMATION (side by side)
                      Row(
                        children: [
                          // MOT DE PASSE
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel(context.tr('register_password')),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: !_isPasswordVisible,
                                  decoration: InputDecoration(
                                    hintText: '••••••••',
                                    hintStyle: const TextStyle(
                                        color: Colors.black26, fontSize: 14),
                                    prefixIcon: const Icon(
                                        Icons.lock_outline,
                                        color: Colors.black38,
                                        size: 20),
                                    suffixIcon: GestureDetector(
                                      onTap: () => setState(() =>
                                          _isPasswordVisible =
                                              !_isPasswordVisible),
                                      child: Icon(
                                        _isPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off_outlined,
                                        color: Colors.black38,
                                        size: 18,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF0EEEC),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          // CONFIRMATION
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel(context.tr('register_confirmation')),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  obscureText: !_isConfirmPasswordVisible,
                                  decoration: InputDecoration(
                                    hintText: '••••••••',
                                    hintStyle: const TextStyle(
                                        color: Colors.black26, fontSize: 14),
                                    prefixIcon: const Icon(
                                        Icons.verified_user_outlined,
                                        color: Colors.black38,
                                        size: 20),
                                    suffixIcon: GestureDetector(
                                      onTap: () => setState(() =>
                                          _isConfirmPasswordVisible =
                                              !_isConfirmPasswordVisible),
                                      child: Icon(
                                        _isConfirmPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off_outlined,
                                        color: Colors.black38,
                                        size: 18,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF0EEEC),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // S'inscrire button
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          final isLoading = state is AuthLoading;
                          return SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      if (_validateForm()) {
                                        final fullPhone = _buildFullPhoneNumber();
                                        // Navigate to OTP screen for phone verification
                                        final verified = await Navigator.push<bool>(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => OtpVerificationScreen(
                                              phoneNumber: fullPhone,
                                            ),
                                          ),
                                        );
                                        if (verified == true && mounted) {
                                          context.read<AuthCubit>().register(
                                                name: _nameController.text,
                                                phone: fullPhone,
                                                dateNaissance:
                                                    _dateNaissanceController.text,
                                                wilaya: _selectedWilaya ?? '',
                                                password:
                                                    _passwordController.text,
                                                bloodType: _selectedBloodType,
                                              );
                                        }
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryRed,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 0,
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          context.tr('register_action'),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Login link
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${context.tr('register_have_account')}  ',
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          context.tr('register_login'),
                          style: TextStyle(
                            color: _primaryRed,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
        letterSpacing: 0.8,
      ),
    );
  }

  bool _validateForm() {
    if (_nameController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Le nom est obligatoire');
      return false;
    }
    if (_phoneController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Le numero de telephone est obligatoire');
      return false;
    }
    if (_selectedBloodType == null) {
      Fluttertoast.showToast(msg: 'Le groupe sanguin est obligatoire');
      return false;
    }
    if (_passwordController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Le mot de passe est obligatoire');
      return false;
    }
    if (_passwordController.text.length < 6) {
      Fluttertoast.showToast(
          msg: 'Le mot de passe doit contenir au moins 6 caractères');
      return false;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      Fluttertoast.showToast(msg: 'Les mots de passe ne correspondent pas');
      return false;
    }
    return true;
  }

  Future<void> _pickDateNaissance() async {
    final now = DateTime.now();
    final initialDate = DateTime(now.year - 18, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
    );

    if (picked != null) {
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      _dateNaissanceController.text = '${picked.year}-$month-$day';
      setState(() {});
    }
  }
}