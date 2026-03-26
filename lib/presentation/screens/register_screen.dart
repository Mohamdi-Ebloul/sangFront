import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../presentation/cubits/auth_cubit.dart';
import '../../utils/api_constants.dart';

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
  final _wilayaController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedBloodType;
  String? _selectedWilaya;
  bool _isDonor = false;
  bool _isPasswordField = true;
  bool _isConfirmPasswordField = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateNaissanceController.dispose();
    _wilayaController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inscription'),
        centerTitle: true,
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Fluttertoast.showToast(msg: 'Inscription reussie !');
            Navigator.pushReplacementNamed(context, '/home');
          } else if (state is AuthFailure) {
            Fluttertoast.showToast(msg: state.message);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // Title
              Text(
                'Creer un compte',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 30),
              // Name field
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nom complet',
                  hintText: 'Entrez votre nom complet',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              // Phone field
              IntlPhoneField(
                initialCountryCode: 'MR',
                decoration: InputDecoration(
                  labelText: 'Numero de telephone',
                  hintText: 'Entrez votre numero',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (phone) {
                  _phoneController.text = phone.completeNumber;
                },
                onSaved: (phone) {
                  _phoneController.text = phone?.completeNumber ?? '';
                },
              ),
              const SizedBox(height: 15),
              // Date de naissance field
              TextFormField(
                controller: _dateNaissanceController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Date de naissance',
                  hintText: 'Choisir votre date de naissance',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onTap: _pickDateNaissance,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'La date de naissance est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              // Wilaya dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedWilaya,
                hint: const Text('Choisir une wilaya'),
                decoration: InputDecoration(
                  labelText: 'Wilaya',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: AlgerianWilayas.all.map((wilaya) {
                  return DropdownMenuItem(
                    value: wilaya,
                    child: Text(wilaya),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedWilaya = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'La wilaya est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              // Blood type checkbox
              CheckboxListTile(
                title: const Text('S\'inscrire comme donneur'),
                value: _isDonor,
                onChanged: (value) {
                  setState(() {
                    _isDonor = value ?? false;
                  });
                },
              ),
              // Blood type dropdown (shown if donor)
              if (_isDonor)
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedBloodType,
                    hint: const Text('Choisir un groupe sanguin'),
                    decoration: InputDecoration(
                      labelText: 'Groupe sanguin',
                      prefixIcon: const Icon(Icons.bloodtype),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: BloodTypes.all.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBloodType = value;
                      });
                    },
                    validator: (value) {
                      if (_isDonor && value == null) {
                        return 'Le groupe sanguin est obligatoire';
                      }
                      return null;
                    },
                  ),
                ),
              const SizedBox(height: 15),
              // Password field
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  hintText: 'Entrez votre mot de passe',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordField
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordField = !_isPasswordField;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                obscureText: _isPasswordField,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Le mot de passe est obligatoire';
                  }
                  if ((value?.length ?? 0) < 6) {
                    return 'Le mot de passe doit contenir au moins 6 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              // Confirm password field
              TextFormField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirmer le mot de passe',
                  hintText: 'Confirmez votre mot de passe',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isConfirmPasswordField
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _isConfirmPasswordField = !_isConfirmPasswordField;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                obscureText: _isConfirmPasswordField,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'La confirmation du mot de passe est obligatoire';
                  }
                  if (value != _passwordController.text) {
                    return 'Les mots de passe ne correspondent pas';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              // Register button
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            if (_validateForm()) {
                              context.read<AuthCubit>().register(
                                    name: _nameController.text,
                                    phone: _phoneController.text,
                                  dateNaissance:
                                    _dateNaissanceController.text,
                                    wilaya: _selectedWilaya!,
                                    password: _passwordController.text,
                                    bloodType:
                                        _isDonor ? _selectedBloodType : null,
                                  );
                            }
                          },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'S\'inscrire',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              // Login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Vous avez deja un compte ? '),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Connexion'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Validate form fields
  bool _validateForm() {
    if (_nameController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Le nom est obligatoire');
      return false;
    }
    if (_phoneController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Le numero de telephone est obligatoire');
      return false;
    }
    if (_selectedWilaya == null) {
      Fluttertoast.showToast(msg: 'La wilaya est obligatoire');
      return false;
    }
    if (_dateNaissanceController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'La date de naissance est obligatoire');
      return false;
    }
    if (_passwordController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Le mot de passe est obligatoire');
      return false;
    }
    if (_passwordController.text.length < 6) {
      Fluttertoast.showToast(
        msg: 'Le mot de passe doit contenir au moins 6 caracteres',
      );
      return false;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      Fluttertoast.showToast(msg: 'Les mots de passe ne correspondent pas');
      return false;
    }
    if (_isDonor && _selectedBloodType == null) {
      Fluttertoast.showToast(
        msg: 'Le groupe sanguin est obligatoire pour les donneurs',
      );
      return false;
    }
    return true;
  }

  Future<void> _pickDateNaissance() async {
    final now = DateTime.now();
    final initialDate = DateTime(now.year - 18, now.month, now.day);
    final firstDate = DateTime(1900, 1, 1);
    final lastDate = now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      _dateNaissanceController.text = '${picked.year}-$month-$day';
      setState(() {});
    }
  }
}
