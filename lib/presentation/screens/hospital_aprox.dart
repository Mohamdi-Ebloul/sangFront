import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/blood_request_model.dart';
import '../../localization/app_localizations.dart';
import '../../presentation/cubits/blood_request_cubit.dart';
import '../widgets/app_bottom_navigation_bar.dart';

class HospitalApproxScreen extends StatefulWidget {
  const HospitalApproxScreen({super.key});

  @override
  State<HospitalApproxScreen> createState() => _HospitalApproxScreenState();
}

class _HospitalApproxScreenState extends State<HospitalApproxScreen> {
  final _searchController = TextEditingController();
  final Completer<GoogleMapController> _mapController =
      Completer<GoogleMapController>();

  MapType _mapType = MapType.normal;

  static const _primaryRed = Color(0xFFCC1E1E);
  static const _backgroundBeige = Color(0xFFF5F0EB);

  static const CameraPosition _mauritaniaCamera = CameraPosition(
    target: LatLng(18.0735, -15.9582),
    zoom: 5.7,
  );

  static const List<_HospitalInfo> _hospitals = [
    _HospitalInfo(
      name: 'Centre Hospitalier National',
      address: 'Ksar, Nouakchott',
      wilaya: 'Nouakchott-Ouest',
      lat: 18.0790,
      lng: -15.9785,
      isOpen24h: true,
    ),
    _HospitalInfo(
      name: 'Hopital Cheikh Zayed',
      address: 'Dar Naim, Nouakchott',
      wilaya: 'Nouakchott-Nord',
      lat: 18.1137,
      lng: -15.9271,
      isOpen24h: true,
    ),
    _HospitalInfo(
      name: 'Hopital de l Amitie',
      address: 'Tevragh Zeina, Nouakchott',
      wilaya: 'Nouakchott-Ouest',
      lat: 18.1016,
      lng: -15.9601,
      isOpen24h: true,
    ),
    _HospitalInfo(
      name: 'Hopital Regional de Nouadhibou',
      address: 'Nouadhibou',
      wilaya: 'Dakhlet Nouadhibou',
      lat: 20.9330,
      lng: -17.0347,
      isOpen24h: true,
    ),
    _HospitalInfo(
      name: 'Hopital Regional de Kiffa',
      address: 'Kiffa',
      wilaya: 'Assaba',
      lat: 16.6208,
      lng: -11.4062,
      isOpen24h: true,
    ),
    _HospitalInfo(
      name: 'Hopital Regional de Kaedi',
      address: 'Kaedi',
      wilaya: 'Gorgol',
      lat: 16.0450,
      lng: -13.1907,
      isOpen24h: false,
    ),
    _HospitalInfo(
      name: 'Hopital Regional d Atar',
      address: 'Atar',
      wilaya: 'Adrar',
      lat: 20.5170,
      lng: -13.0490,
      isOpen24h: false,
    ),
    _HospitalInfo(
      name: 'Hopital Regional de Rosso',
      address: 'Rosso',
      wilaya: 'Trarza',
      lat: 16.5100,
      lng: -15.8100,
      isOpen24h: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    context.read<BloodRequestCubit>().fetchBloodRequests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundBeige,
      body: SafeArea(
        child: Column(
          children: [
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
                        child: const Icon(
                          Icons.local_hospital,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.tr('hospital_title'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _primaryRed,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      context.read<BloodRequestCubit>().fetchBloodRequests();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<BloodRequestCubit, BloodRequestState>(
                builder: (context, state) {
                  final requests = state is BloodRequestsLoaded
                      ? state.requests
                      : const <BloodRequestModel>[];

                  final filteredHospitals = _filterHospitals();

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 250,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            children: [
                              GoogleMap(
                                initialCameraPosition: _mauritaniaCamera,
                                mapType: _mapType,
                                myLocationButtonEnabled: false,
                                zoomControlsEnabled: false,
                                onMapCreated: (controller) {
                                  if (!_mapController.isCompleted) {
                                    _mapController.complete(controller);
                                  }
                                },
                                markers: filteredHospitals
                                    .map(
                                      (h) => Marker(
                                        markerId: MarkerId(h.name),
                                        position: LatLng(h.lat, h.lng),
                                        infoWindow: InfoWindow(
                                          title: h.name,
                                          snippet: h.wilaya,
                                        ),
                                      ),
                                    )
                                    .toSet(),
                              ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Column(
                                  children: [
                                    _mapButton(
                                      icon: Icons.layers_outlined,
                                      onTap: () {
                                        setState(() {
                                          _mapType = _mapType == MapType.normal
                                              ? MapType.hybrid
                                              : MapType.normal;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    _mapButton(
                                      icon: Icons.public,
                                      onTap: _moveToMauritania,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Hopitaux a\nproximite',
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black87,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '${filteredHospitals.length} CENTRES\nTROUVES',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: _primaryRed,
                                        letterSpacing: 0.5,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDEAE6),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'Rechercher un centre...',
                                    hintStyle: TextStyle(
                                      color: Colors.black38,
                                      fontSize: 14,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: Colors.black38,
                                      size: 20,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (state is BloodRequestLoading)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 16),
                                  child: LinearProgressIndicator(
                                    color: _primaryRed,
                                  ),
                                ),
                              ...filteredHospitals.map(
                                (hospital) => _HospitalCard(
                                  hospital: hospital,
                                  requests: requests,
                                  onNavigate: () => _openDirections(hospital),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const AppBottomNavigationBar(currentIndex: 3),
          ],
        ),
      ),
    );
  }

  List<_HospitalInfo> _filterHospitals() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _hospitals;
    }

    return _hospitals.where((hospital) {
      return hospital.name.toLowerCase().contains(query) ||
          hospital.wilaya.toLowerCase().contains(query) ||
          hospital.address.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _moveToMauritania() async {
    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(_mauritaniaCamera),
    );
  }

  Future<void> _openDirections(_HospitalInfo hospital) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${hospital.lat},${hospital.lng}',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d ouvrir Google Maps')),
      );
    }
  }

  Widget _mapButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: Colors.black54),
      ),
    );
  }

}

class _HospitalInfo {
  final String name;
  final String address;
  final String wilaya;
  final double lat;
  final double lng;
  final bool isOpen24h;

  const _HospitalInfo({
    required this.name,
    required this.address,
    required this.wilaya,
    required this.lat,
    required this.lng,
    required this.isOpen24h,
  });
}

class _HospitalCard extends StatelessWidget {
  final _HospitalInfo hospital;
  final List<BloodRequestModel> requests;
  final VoidCallback onNavigate;

  static const _primaryRed = Color(0xFFCC1E1E);

  const _HospitalCard({
    required this.hospital,
    required this.requests,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final hospitalRequests = requests
        .where(
          (r) => _normalize(r.hospital).contains(_normalize(hospital.name)),
        )
        .toList();

    final urgentCount = hospitalRequests.where((r) => r.status == 'pending').length;

    final bloodFrequency = <String, int>{};
    for (final request in hospitalRequests) {
      bloodFrequency.update(request.bloodType, (value) => value + 1,
          ifAbsent: () => 1);
    }

    final sortedBloodTypes = bloodFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final bloodTypes = sortedBloodTypes.take(3).map((e) => e.key).toList();

    final statusText = hospital.isOpen24h ? 'OUVERT 24/7' : 'HORAIRES LIMITES';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${hospital.address} - ${hospital.wilaya}',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: hospital.isOpen24h
                      ? const Color(0xFFFFE4E4)
                      : const Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: hospital.isOpen24h ? _primaryRed : Colors.black45,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (urgentCount > 0)
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    size: 14, color: _primaryRed),
                const SizedBox(width: 6),
                Text(
                  '$urgentCount demandes urgentes en cours',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _primaryRed,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            )
          else
            const Text(
              'Aucune urgence active actuellement',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.black45,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (bloodTypes.isNotEmpty)
                ...bloodTypes.map(
                  (bt) => Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4E4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      bt,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _primaryRed,
                      ),
                    ),
                  ),
                )
              else
                const Text(
                  'Pas de type prioritaire',
                  style: TextStyle(fontSize: 11, color: Colors.black45),
                ),
              const Spacer(),
              SizedBox(
                height: 38,
                child: ElevatedButton.icon(
                  onPressed: onNavigate,
                  icon: const Icon(Icons.navigation, size: 14),
                  label: const Text(
                    "S'Y RENDRE",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }
}
