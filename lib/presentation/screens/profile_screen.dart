import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../presentation/cubits/auth_cubit.dart';
import '../../presentation/cubits/donor_cubit.dart';
import '../../utils/api_constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedWilaya;
  bool _isEditing = false;
  bool _hasShownSuccessMessage = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _fillControllers(AuthSuccess state) {
    _nameController.text = state.user.name;
    _phoneController.text = state.user.phone;
    _selectedWilaya = state.user.wilaya.isEmpty ? null : state.user.wilaya;
  }

  @override
  Widget build(BuildContext context) {
    final donorProfile = context.read<DonorCubit>().getStoredDonorProfile();
    final bloodType = donorProfile?.bloodType ?? '';
    final dateNaissance = donorProfile?.dateNaissance ?? '';
    final donorStatus = donorProfile == null
      ? ''
      : donorProfile.isEligible
        ? 'Eligible au don'
        : 'Non eligible au don';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              if (state is! AuthSuccess) {
                return const SizedBox.shrink();
              }

              if (!_isEditing) {
                _fillControllers(state);
              }

              return TextButton(
                onPressed: () {
                  setState(() {
                    _isEditing = !_isEditing;
                  });
                },
                child: Text(_isEditing ? 'Annuler' : 'Modifier'),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            Fluttertoast.showToast(msg: state.message);
          }
          if (state is AuthSuccess && !_isEditing && _hasShownSuccessMessage) {
            Fluttertoast.showToast(msg: 'Profil mis a jour');
            _hasShownSuccessMessage = false;
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is! AuthSuccess) {
            return const Center(
              child: Text('Utilisateur non connecte'),
            );
          }

          if (!_isEditing) {
            _fillControllers(state);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.red.shade100,
                  child: Icon(
                    Icons.person,
                    size: 42,
                    color: Colors.red.shade400,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nameController,
                  enabled: _isEditing,
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                IntlPhoneField(
                  initialCountryCode: 'MR',
                  enabled: _isEditing,
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Telephone',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (phone) {
                    _phoneController.text = phone.completeNumber;
                  },
                ),
                const SizedBox(height: 16),
                _ReadOnlyProfileField(
                  label: 'Date de naissance',
                  value: dateNaissance,
                  icon: Icons.cake_outlined,
                ),
                const SizedBox(height: 16),
                _ReadOnlyProfileField(
                  label: 'Groupe sanguin',
                  value: bloodType,
                  icon: Icons.bloodtype_outlined,
                ),
                const SizedBox(height: 16),
                _ReadOnlyProfileField(
                  label: 'Statut du donneur',
                  value: donorStatus,
                  icon: Icons.verified_user_outlined,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedWilaya,
                  items: AlgerianWilayas.all
                      .map(
                        (wilaya) => DropdownMenuItem<String>(
                          value: wilaya,
                          child: Text(wilaya),
                        ),
                      )
                      .toList(),
                  onChanged: _isEditing
                      ? (value) {
                          setState(() {
                            _selectedWilaya = value;
                          });
                        }
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Wilaya',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                if (_isEditing)
                  ElevatedButton.icon(
                    onPressed: () => _saveProfile(context),
                    icon: const Icon(Icons.save),
                    label: const Text('Enregistrer'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _saveProfile(BuildContext context) {
    if (_nameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'Nom obligatoire');
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'Telephone obligatoire');
      return;
    }
    if (_selectedWilaya == null || _selectedWilaya!.isEmpty) {
      Fluttertoast.showToast(msg: 'Wilaya obligatoire');
      return;
    }

    _hasShownSuccessMessage = true;

    context.read<AuthCubit>().updateProfile(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          wilaya: _selectedWilaya!,
        );

    setState(() {
      _isEditing = false;
    });
  }
}

class _ReadOnlyProfileField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ReadOnlyProfileField({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
