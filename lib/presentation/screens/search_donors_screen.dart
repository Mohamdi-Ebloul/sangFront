import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../presentation/cubits/donor_cubit.dart';
import '../../utils/api_constants.dart';

/// Search Donors Screen
class SearchDonorsScreen extends StatefulWidget {
  const SearchDonorsScreen({super.key});

  @override
  State<SearchDonorsScreen> createState() => _SearchDonorsScreenState();
}

class _SearchDonorsScreenState extends State<SearchDonorsScreen> {
  String? _selectedBloodType;
  String? _selectedWilaya;

  @override
  void initState() {
    super.initState();
    // Load all donors initially
    context.read<DonorCubit>().fetchDonors();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Donors'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Donors',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    // Blood type dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedBloodType,
                      hint: const Text('Select Blood Type'),
                      decoration: InputDecoration(
                        labelText: 'Blood Type',
                        prefixIcon: const Icon(Icons.bloodtype),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All'),
                        ),
                        ...BloodTypes.all.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedBloodType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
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
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All'),
                        ),
                        ...AlgerianWilayas.all.map((wilaya) {
                          return DropdownMenuItem(
                            value: wilaya,
                            child: Text(wilaya),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedWilaya = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // Search button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.search),
                        label: const Text('Search'),
                        onPressed: () {
                          if (_selectedBloodType != null ||
                              _selectedWilaya != null) {
                            context.read<DonorCubit>().searchDonors(
                                  bloodType: _selectedBloodType ?? '',
                                  wilaya: _selectedWilaya ?? '',
                                );
                          } else {
                            Fluttertoast.showToast(
                              msg: 'Please select at least one filter',
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Donors list
            Text(
              'Results',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            BlocBuilder<DonorCubit, DonorState>(
              builder: (context, state) {
                if (state is DonorLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else if (state is DonorsLoaded) {
                  if (state.donors.isEmpty) {
                    return const Center(
                      child: Text('No donors found'),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.donors.length,
                    itemBuilder: (context, index) {
                      final donor = state.donors[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(donor.bloodType),
                          ),
                          title: Text(donor.user.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Phone: ${donor.user.phone}'),
                              Text('Wilaya: ${donor.user.wilaya}'),
                              Text(
                                'Eligible: ${donor.isEligible ? 'Yes' : 'No'}',
                                style: TextStyle(
                                  color: donor.isEligible
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            context.read<DonorCubit>().getDonorDetail(donor.id);
                            Navigator.pushNamed(
                              context,
                              '/donor_detail',
                              arguments: donor,
                            );
                          },
                        ),
                      );
                    },
                  );
                } else if (state is DonorFailure) {
                  return Center(
                    child: Text('Error: ${state.message}'),
                  );
                }
                return const Center(
                  child: Text('No donors to display'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
