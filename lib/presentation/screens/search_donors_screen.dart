import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../localization/app_localizations.dart';
import '../../presentation/cubits/donor_cubit.dart';
import '../../data/models/donor_model.dart';
import '../widgets/app_bottom_navigation_bar.dart';

/// Search Donors Screen
class SearchDonorsScreen extends StatefulWidget {
  const SearchDonorsScreen({super.key});

  @override
  State<SearchDonorsScreen> createState() => _SearchDonorsScreenState();
}

class _SearchDonorsScreenState extends State<SearchDonorsScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Tous';

  static const _primaryRed = Color(0xFFCC1E1E);
  static const _backgroundBeige = Color(0xFFF5F0EB);

  final List<String> _filters = ['Tous', 'A+', 'O-', 'B+', 'AB+', 'A-', 'O+', 'B-', 'AB-'];

  @override
  void initState() {
    super.initState();
    context.read<DonorCubit>().fetchDonors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchDonorsByFilter(String filter) {
    context.read<DonorCubit>().fetchDonors(
          bloodType: filter == 'Tous' ? null : filter,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundBeige,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey[800],
                        child: const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.tr('app_name'),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _primaryRed),
                      ),
                    ],
                  ),
                  const Icon(Icons.notifications_none_outlined, size: 26, color: Colors.black54),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),

                    const Text(
                      'AVAILABLE SAVIORS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _primaryRed, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('search_title'),
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('search_subtitle'),
                      style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
                    ),

                    const SizedBox(height: 24),

                    // Search bar
                    Container(
                      decoration: BoxDecoration(color: const Color(0xFFEDEAE6), borderRadius: BorderRadius.circular(30)),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Rechercher par nom ou lieu...',
                          hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
                          prefixIcon: Icon(Icons.person_search_outlined, color: Colors.black38, size: 22),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Filter chips
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final filter = _filters[index];
                          final isSelected = _selectedFilter == filter;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedFilter = filter);
                              _fetchDonorsByFilter(filter);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? _primaryRed : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                filter,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.white : Colors.black54,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Donors list
                    BlocBuilder<DonorCubit, DonorState>(
                      builder: (context, state) {
                        if (state is DonorLoading) {
                          return const Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (state is DonorFailure) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Center(
                              child: Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.black45,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          );
                        }

                        if (state is! DonorsLoaded) {
                          return Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: Center(
                              child: Text(
                                context.tr('search_loading'),
                                style: TextStyle(color: Colors.black45, fontSize: 15),
                              ),
                            ),
                          );
                        }

                        List<Map<String, dynamic>> donors = state.donors
                            .map(
                              (d) => {
                                'name': d.user.name,
                                'bloodType': d.bloodType,
                                'distance': d.user.wilaya,
                                'isEligible': d.isEligible,
                                'donor': d,
                              },
                            )
                            .toList();

                        final query = _searchController.text.toLowerCase();
                        if (query.isNotEmpty) {
                          donors = donors.where((d) => (d['name'] as String).toLowerCase().contains(query)).toList();
                        }
                        if (_selectedFilter != 'Tous') {
                          donors = donors.where((d) => d['bloodType'] == _selectedFilter).toList();
                        }

                        if (donors.isEmpty) {
                          return Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: Center(child: Text(context.tr('search_no_results'), style: const TextStyle(color: Colors.black45, fontSize: 15))),
                          );
                        }

                        return Column(
                          children: donors.map((d) => _DonorCard(
                            name: d['name'] as String,
                            bloodType: d['bloodType'] as String,
                            distance: d['distance'] as String,
                            isEligible: d['isEligible'] as bool,
                            onTap: () {
                              if (d['donor'] != null) {
                                Navigator.pushNamed(context, '/donor_detail', arguments: d['donor'] as DonorModel);
                              }
                            },
                            onContact: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Contacter ${d['name']}'), backgroundColor: _primaryRed),
                              );
                            },
                          )).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            const AppBottomNavigationBar(currentIndex: 2),
          ],
        ),
      ),
    );
  }

}

class _DonorCard extends StatelessWidget {
  final String name;
  final String bloodType;
  final String distance;
  final bool isEligible;
  final VoidCallback onTap;
  final VoidCallback onContact;

  static const _primaryRed = Color(0xFFCC1E1E);

  const _DonorCard({
    required this.name,
    required this.bloodType,
    required this.distance,
    required this.isEligible,
    required this.onTap,
    required this.onContact,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            // Avatar with blood type badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.grey[200],
                  child: Icon(Icons.person, size: 34, color: Colors.grey[400]),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: _primaryRed, borderRadius: BorderRadius.circular(8)),
                    child: Text(bloodType, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ],
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.black87, height: 1.2),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 13, color: Colors.black38),
                      const SizedBox(width: 3),
                      Text(distance, style: const TextStyle(fontSize: 12, color: Colors.black45)),
                    ],
                  ),
                ],
              ),
            ),

            if (isEligible)
              ElevatedButton(
                onPressed: onContact,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  elevation: 0,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Contacter', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
                child: const Text('Indisponible', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black38)),
              ),
          ],
        ),
      ),
    );
  }
}