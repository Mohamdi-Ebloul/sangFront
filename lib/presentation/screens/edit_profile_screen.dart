import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../presentation/cubits/auth_cubit.dart';
import '../../presentation/cubits/donor_cubit.dart';
import '../../data/models/user_model.dart';
import '../../utils/api_constants.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _primaryRed = Color(0xFFCC1E1E);
  static const _backgroundBeige = Color(0xFFF5F0EB);

  UserModel? _cachedUser;
  String? _pendingSuccessMessage;
  bool _awaitingUpdateResult = false;

  String _formatValue(String? value, {String fallback = 'Non renseigne'}) {
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value;
  }

  Future<void> _submitUpdate({
    required String successMessage,
    String? name,
    String? phone,
    String? wilaya,
  }) async {
    setState(() {
      _pendingSuccessMessage = successMessage;
      _awaitingUpdateResult = true;
    });

    await context.read<AuthCubit>().updateProfile(
          name: name,
          phone: phone,
          wilaya: wilaya,
        );
  }

  Future<void> _showEditTextDialog({
    required String title,
    required String initialValue,
    required String hintText,
    required String emptyMessage,
    required Future<void> Function(String value) onSave,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final controller = TextEditingController(text: initialValue);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                decoration: InputDecoration(
                  hintText: hintText,
                  filled: true,
                  fillColor: const Color(0xFFF0EEEC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    final value = controller.text.trim();
                    if (value.isEmpty) {
                      Fluttertoast.showToast(msg: emptyMessage);
                      return;
                    }
                    Navigator.pop(sheetContext);
                    await onSave(value);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showEditPhoneDialog(String initialPhone) async {
    final controller = TextEditingController();
    var selectedDialCode = '+222';
    var completePhoneNumber = initialPhone;

    if (initialPhone.startsWith('+222')) {
      controller.text = initialPhone.substring(4);
    } else {
      controller.text = initialPhone.startsWith('+')
          ? initialPhone.substring(1)
          : initialPhone;
      completePhoneNumber = initialPhone;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Modifier le telephone',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  IntlPhoneField(
                    controller: controller,
                    initialCountryCode: 'MR',
                    disableLengthCheck: true,
                    keyboardType: TextInputType.phone,
                    invalidNumberMessage: 'Numero invalide',
                    onCountryChanged: (country) {
                      setSheetState(() {
                        selectedDialCode = country.dialCode.startsWith('+')
                            ? country.dialCode
                            : '+${country.dialCode}';
                      });
                    },
                    onChanged: (phone) {
                      setSheetState(() {
                        completePhoneNumber =
                            phone.completeNumber.replaceAll(' ', '');
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Ex: 0612345678',
                      filled: true,
                      fillColor: const Color(0xFFF0EEEC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        final rawPhone =
                            controller.text.trim().replaceAll(' ', '');
                        if (rawPhone.isEmpty) {
                          Fluttertoast.showToast(
                            msg: 'Le numero de telephone est obligatoire',
                          );
                          return;
                        }

                        final normalizedPhone = completePhoneNumber.isNotEmpty
                            ? completePhoneNumber
                            : '${selectedDialCode}${rawPhone.startsWith('0') ? rawPhone.substring(1) : rawPhone}';

                        Navigator.pop(sheetContext);
                        await _submitUpdate(
                          successMessage: 'Telephone mis a jour',
                          phone: normalizedPhone,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showEditWilayaDialog(String? currentWilaya) async {
    String selectedWilaya = currentWilaya ?? MauritanieWilayas.all.first;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Modifier la wilaya',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: MauritanieWilayas.all.contains(selectedWilaya)
                        ? selectedWilaya
                        : MauritanieWilayas.all.first,
                    items: MauritanieWilayas.all
                        .map(
                          (wilaya) => DropdownMenuItem<String>(
                            value: wilaya,
                            child: Text(wilaya),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setSheetState(() {
                        selectedWilaya = value;
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF0EEEC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        await _submitUpdate(
                          successMessage: 'Wilaya mise a jour',
                          wilaya: selectedWilaya,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundBeige,
      appBar: AppBar(
        backgroundColor: _backgroundBeige,
        title: const Text('Modifier le profil'),
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure && _awaitingUpdateResult) {
            setState(() {
              _awaitingUpdateResult = false;
              _pendingSuccessMessage = null;
            });
            Fluttertoast.showToast(msg: state.message);
          }

          if (state is AuthSuccess) {
            _cachedUser = state.user;

            if (_awaitingUpdateResult && _pendingSuccessMessage != null) {
              final successMessage = _pendingSuccessMessage!;
              setState(() {
                _awaitingUpdateResult = false;
                _pendingSuccessMessage = null;
              });
              Fluttertoast.showToast(msg: successMessage);
            }
          }
        },
        builder: (context, state) {
          if (state is AuthSuccess) {
            _cachedUser = state.user;
          }

          final user = _cachedUser;
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final isLoading = state is AuthLoading;
          final donorProfile = context.read<DonorCubit>().getStoredDonorProfile();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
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
                  const Text(
                    'Informations personnelles',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Modifiez chaque information separement.',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  if (isLoading) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(color: _primaryRed),
                  ],
                  const SizedBox(height: 16),
                  _EditableFieldTile(
                    icon: Icons.person_outline,
                    label: 'Nom complet',
                    value: _formatValue(user.name),
                    enabled: !isLoading,
                    onTap: () {
                      _showEditTextDialog(
                        title: 'Modifier le nom',
                        initialValue: user.name,
                        hintText: 'Jean Dupont',
                        emptyMessage: 'Le nom est obligatoire',
                        onSave: (value) => _submitUpdate(
                          successMessage: 'Nom mis a jour',
                          name: value,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _EditableFieldTile(
                    icon: Icons.phone_outlined,
                    label: 'Telephone',
                    value: _formatValue(user.phone),
                    enabled: !isLoading,
                    onTap: () => _showEditPhoneDialog(user.phone),
                  ),
                  const SizedBox(height: 12),
                  _EditableFieldTile(
                    icon: Icons.location_on_outlined,
                    label: 'Wilaya',
                    value: _formatValue(user.wilaya),
                    enabled: !isLoading,
                    onTap: () => _showEditWilayaDialog(user.wilaya),
                  ),
                  const SizedBox(height: 12),
                  _EditableFieldTile(
                    icon: Icons.water_drop_outlined,
                    label: 'Groupe sanguin',
                    value: _formatValue(donorProfile?.bloodType),
                    enabled: false,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _EditableFieldTile(
                    icon: Icons.cake_outlined,
                    label: 'Date de naissance',
                    value: _formatValue(
                      donorProfile?.dateNaissance ?? user.dateNaissance,
                    ),
                    enabled: false,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EditableFieldTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool enabled;

  const _EditableFieldTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F5F2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4E4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _EditProfileScreenState._primaryRed),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.edit_outlined,
              color: enabled
                  ? _EditProfileScreenState._primaryRed
                  : Colors.black26,
            ),
          ],
        ),
      ),
    );
  }
}
