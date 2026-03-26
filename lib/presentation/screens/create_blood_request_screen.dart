import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../presentation/cubits/blood_request_cubit.dart';
import '../../utils/api_constants.dart';

/// Create Blood Request Screen
class CreateBloodRequestScreen extends StatefulWidget {
  const CreateBloodRequestScreen({super.key});

  @override
  State<CreateBloodRequestScreen> createState() =>
      _CreateBloodRequestScreenState();
}

class _CreateBloodRequestScreenState extends State<CreateBloodRequestScreen> {
  final _patientNameController = TextEditingController();
  final _hospitalController = TextEditingController();

  String? _selectedBloodType;
  String? _selectedWilaya;

  @override
  void dispose() {
    _patientNameController.dispose();
    _hospitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Blood Request'),
        centerTitle: true,
      ),
      body: BlocListener<BloodRequestCubit, BloodRequestState>(
        listener: (context, state) {
          if (state is BloodRequestCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Blood request created successfully!')),
            );
            Navigator.pop(context);
          } else if (state is BloodRequestFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Request Blood Donation',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 30),
                // Patient name
                TextFormField(
                  controller: _patientNameController,
                  decoration: InputDecoration(
                    labelText: 'Patient Name',
                    hintText: 'Enter patient name',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Patient name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Blood type dropdown
                DropdownButtonFormField<String>(
                  initialValue: _selectedBloodType,
                  hint: const Text('Select Blood Type'),
                  decoration: InputDecoration(
                    labelText: 'Blood Type Needed',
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
                    if (value == null) {
                      return 'Blood type is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Wilaya dropdown
                DropdownButtonFormField<String>(
                  initialValue: _selectedWilaya,
                  hint: const Text('Select Wilaya'),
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
                      return 'Wilaya is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Hospital name
                TextFormField(
                  controller: _hospitalController,
                  decoration: InputDecoration(
                    labelText: 'Hospital Name',
                    hintText: 'Enter hospital name',
                    prefixIcon: const Icon(Icons.local_hospital),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Hospital name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                // Create button
                BlocBuilder<BloodRequestCubit, BloodRequestState>(
                  builder: (context, state) {
                    final isLoading = state is BloodRequestLoading;
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_validateForm()) {
                                context
                                    .read<BloodRequestCubit>()
                                    .createBloodRequest(
                                      patientName:
                                          _patientNameController.text,
                                      bloodType: _selectedBloodType!,
                                      wilaya: _selectedWilaya!,
                                      hospital: _hospitalController.text,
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
                                'Create Request',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Validate form fields
  bool _validateForm() {
    if (_patientNameController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Patient name is required');
      return false;
    }
    if (_selectedBloodType == null) {
      Fluttertoast.showToast(msg: 'Blood type is required');
      return false;
    }
    if (_selectedWilaya == null) {
      Fluttertoast.showToast(msg: 'Wilaya is required');
      return false;
    }
    if (_hospitalController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Hospital name is required');
      return false;
    }
    return true;
  }
}
