import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../localization/app_localizations.dart';
import '../../presentation/cubits/auth_cubit.dart';
import '../../presentation/cubits/donor_cubit.dart';
import '../../presentation/controllers/app_locale_controller.dart';
import '../../utils/service_locator.dart';
import '../widgets/app_bottom_navigation_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _primaryRed = Color(0xFFCC1E1E);
  static const _backgroundBeige = Color(0xFFF5F0EB);
  bool _isRefreshingProfile = false;

  @override
  void initState() {
    super.initState();
    _refreshProfile();
  }

  Future<void> _refreshProfile() async {
    setState(() {
      _isRefreshingProfile = true;
    });

    await context.read<DonorCubit>().refreshCurrentDonorProfile();

    if (!mounted) {
      return;
    }

    setState(() {
      _isRefreshingProfile = false;
    });
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return context.tr('common_not_provided');
    }

    final parts = date.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }

    return date;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DonorCubit, DonorState>(
      listener: (context, state) {
        if (state is DonorProfileLoaded) {
          setState(() {});
        }
      },
      child: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final donorProfile = context.read<DonorCubit>().getStoredDonorProfile();
    final bloodType = donorProfile?.bloodType ?? '--';
    final isEligible = donorProfile?.isEligible;
    final lastDonationDate = _formatDate(donorProfile?.lastDonationDate);
    final birthDate = _formatDate(
      donorProfile?.dateNaissance ?? donorProfile?.user.dateNaissance,
    );
    final wilaya = donorProfile?.user.wilaya;

    return Scaffold(
      backgroundColor: _backgroundBeige,
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            Fluttertoast.showToast(msg: state.message);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

            final userName = state is AuthSuccess
              ? state.user.name
              : context.tr('home_user_fallback');
          final userPhone = state is AuthSuccess ? state.user.phone : '+222';
          final userWilaya = state is AuthSuccess ? state.user.wilaya : '';
            final localeController = getIt<AppLocaleController>();

          return SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('app_name'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _primaryRed,
                        ),
                      ),
                      Row(
                        children: [
                           IconButton(
                             icon: Icon(Icons.notifications_none_outlined, size: 26),
                             onPressed: () {
                               Navigator.pushNamed(context, '/notifications');
                             },
                           ),
                            const SizedBox(width: 6),
                           
                          const SizedBox(width: 10),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.grey[400],
                            child: const Icon(Icons.person, color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),

                        if (_isRefreshingProfile)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: LinearProgressIndicator(
                              color: _primaryRed,
                              backgroundColor: Colors.white,
                            ),
                          ),

                        // Avatar with red border
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: _primaryRed, width: 3),
                              ),
                              child: CircleAvatar(
                                radius: 54,
                                backgroundColor: Colors.grey[300],
                                child: const Icon(Icons.person,
                                    size: 50, color: Colors.white),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context, '/edit_profile');
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                margin: const EdgeInsets.only(right: 4, bottom: 4),
                                decoration: const BoxDecoration(
                                  color: _primaryRed,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit,
                                    color: Colors.white, size: 16),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Name & phone
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userPhone,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.black45),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          wilaya?.isNotEmpty == true ? wilaya! : userWilaya,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Stats row
                        Row(
                          children: [
                            // Blood group card
                            Expanded(
                              flex: 5,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: _primaryRed,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.tr('profile_blood_group'),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white70,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      bloodType,
                                      style: const TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isEligible == null
                                          ? context.tr('profile_donor_unavailable')
                                          : isEligible
                                              ? context.tr('profile_eligible_to_donate')
                                              : context.tr('profile_temporarily_ineligible'),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Right column
                            Expanded(
                              flex: 4,
                              child: Column(
                                children: [
                                  // Eligibility
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE4E4),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.verified_user_outlined,
                                            color: _primaryRed, size: 20),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              context.tr('profile_status'),
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black45,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            Text(
                                              isEligible == null
                                                  ? context.tr('profile_check_needed')
                                                  : isEligible
                                                      ? context.tr('profile_eligible')
                                                      : context.tr('profile_pending'),
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Last donation
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F4FD),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.calendar_today_outlined,
                                            color: Colors.blue[300], size: 20),
                                        const SizedBox(width: 10),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              context.tr('profile_last_donation'),
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black45,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            Text(
                                              lastDonationDate,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black87,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            context.tr('profile_information'),
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        _ProfileInfoCard(
                          icon: Icons.phone_outlined,
                          title: context.tr('profile_phone'),
                          value: userPhone,
                        ),
                        _ProfileInfoCard(
                          icon: Icons.location_on_outlined,
                          title: context.tr('profile_wilaya'),
                          value: wilaya?.isNotEmpty == true ? wilaya! : userWilaya,
                        ),
                        _ProfileInfoCard(
                          icon: Icons.cake_outlined,
                          title: context.tr('profile_birth_date'),
                          value: birthDate,
                        ),
                        _ProfileInfoCard(
                          icon: Icons.shield_outlined,
                          title: context.tr('profile_restriction'),
                          value: donorProfile?.restrictionReason.isNotEmpty == true
                              ? donorProfile!.restrictionReason
                              : context.tr('profile_no_active_restriction'),
                          accentColor: donorProfile?.restrictionReason.isNotEmpty == true
                              ? const Color(0xFFB71C1C)
                              : const Color(0xFF2E7D32),
                        ),

                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('profile_language_section'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.tr('profile_language_subtitle'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _LanguageButton(
                                      label: context.tr('common_french'),
                                      selected: localeController.locale.languageCode == 'fr',
                                      onTap: () => localeController.setLocale('fr'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _LanguageButton(
                                      label: context.tr('common_arabic'),
                                      selected: localeController.locale.languageCode == 'ar',
                                      onTap: () => localeController.setLocale('ar'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        if (donorProfile == null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              context.tr('profile_backend_missing'),
                              style: TextStyle(
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                        const SizedBox(height: 24),

                        // Logout button
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: () => _showLogoutDialog(context),
                            icon: const Icon(Icons.logout, size: 18),
                            label: Text(
                              context.tr('profile_logout'),
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                const AppBottomNavigationBar(currentIndex: 4),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(context.tr('profile_logout_title')),
        content: Text(context.tr('profile_logout_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('common_cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthCubit>().logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            child: Text(
              context.tr('profile_logout'),
              style: const TextStyle(color: _primaryRed),
            ),
          ),
        ],
      ),
    );
  }

}

class _LanguageButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFCC1E1E) : const Color(0xFFF0EEEC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? accentColor;

  const _ProfileInfoCard({
    required this.icon,
    required this.title,
    required this.value,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4E4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFFCC1E1E), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.black45,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: accentColor ?? Colors.black87,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}