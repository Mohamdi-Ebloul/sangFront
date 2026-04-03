import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../presentation/cubits/donor_cubit.dart';

/// Search Donors / Find Hospital Screen
class HospitalApproxScreen extends StatefulWidget {
  const HospitalApproxScreen({super.key});

  @override
  State<HospitalApproxScreen> createState() => _HospitalApproxScreenState();
}

class _HospitalApproxScreenState extends State<HospitalApproxScreen> {
  final _searchController = TextEditingController();
  int _currentIndex = 3; // Assuming this is the "Hospitals" tab in the bottom nav

  static const _primaryRed = Color(0xFFCC1E1E);
  static const _backgroundBeige = Color(0xFFF5F0EB);

  // Mock hospital data
  final List<Map<String, dynamic>> _hospitals = [
    {
      'name': 'Hôpital St-Louis',
      'address': '1 Avenue Claude Vellefaux, 75010 Paris',
      'distance': '1.2 km',
      'status': 'OUVERT 24/7',
      'statusOpen': true,
      'bloodTypes': ['A+', 'B-', '+3'],
      'urgent': null,
    },
    {
      'name': 'Centre de Santé Richelieu',
      'address': '17 Rue de Richelieu, 75001 Paris',
      'distance': '2.8 km',
      'status': 'FERMÉ À 19:00',
      'statusOpen': false,
      'bloodTypes': [],
      'urgent': 'URGENCE SANG O– RARE',
    },
    {
      'name': 'Hôpital de la Pitié–Salpêtrière',
      'address': '47 Boulevard de l\'Hôpital, 75013 Paris',
      'distance': '4.5 km',
      'status': 'OUVERT 24/7',
      'statusOpen': true,
      'bloodTypes': ['AB+', '+12'],
      'urgent': null,
    },
  ];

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
                      const Text(
                        'Vital Pulse',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _primaryRed,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.notifications_none_outlined, size: 26),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Map placeholder
                    Container(
                      height: 220,
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3D3D3D),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        children: [
                          // Map grid lines decoration
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CustomPaint(
                              size: const Size(double.infinity, 220),
                              painter: _MapPainter(),
                            ),
                          ),
                          // Center marker
                          Center(
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _primaryRed,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: const Icon(Icons.add, color: Colors.white, size: 16),
                            ),
                          ),
                          // Top-right controls
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Column(
                              children: [
                                _mapButton(Icons.my_location),
                                const SizedBox(height: 8),
                                _mapButton(Icons.layers_outlined),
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
                          // Title
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Hôpitaux à\nproximité',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '8 CENTRES\nTROUVÉS',
                                  style: TextStyle(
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

                          // Search bar
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDEAE6),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: const InputDecoration(
                                hintText: 'Rechercher un centre...',
                                hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
                                prefixIcon: Icon(Icons.search, color: Colors.black38, size: 20),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Hospital cards
                          ..._hospitals.map((h) => _HospitalCard(hospital: h)),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom nav
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _mapButton(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: Colors.black54),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_outlined, 'label': 'HOME', 'route': '/home'},
      {'icon': Icons.water_drop_outlined, 'label': 'REQUESTS', 'route': '/create_request'},
      
      {'icon': Icons.people_outline, 'label': 'DONORS', 'route': null},

      {'icon': Icons.local_hospital_outlined, 'label': 'HOSPITALS', 'route': '/hospital_approx'},

      {'icon': Icons.person_outline, 'label': 'PROFILE', 'route': '/profile'},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final isActive = i == _currentIndex;
          return GestureDetector(
            onTap: () {
              final route = items[i]['route'] as String?;
              if (route != null) Navigator.pushReplacementNamed(context, route);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                isActive
                    ? Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: _primaryRed,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(items[i]['icon'] as IconData,
                            color: Colors.white, size: 20),
                      )
                    : Icon(items[i]['icon'] as IconData,
                        color: Colors.black38, size: 22),
                const SizedBox(height: 4),
                Text(
                  items[i]['label'] as String,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isActive ? _primaryRed : Colors.black38,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _HospitalCard extends StatelessWidget {
  final Map<String, dynamic> hospital;
  static const _primaryRed = Color(0xFFCC1E1E);

  const _HospitalCard({required this.hospital});

  @override
  Widget build(BuildContext context) {
    final isOpen = hospital['statusOpen'] as bool;
    final bloodTypes = hospital['bloodTypes'] as List;
    final urgent = hospital['urgent'] as String?;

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
                      hospital['name'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hospital['address'] as String,
                      style: const TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isOpen
                          ? const Color(0xFFFFE4E4)
                          : const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      hospital['status'] as String,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isOpen ? _primaryRed : Colors.black45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hospital['distance'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _primaryRed,
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (urgent != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.diamond_outlined, size: 14, color: _primaryRed),
                const SizedBox(width: 6),
                Text(
                  urgent,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _primaryRed,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ],

          if (bloodTypes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                ...bloodTypes.map((bt) => Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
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
                    )),
                const Spacer(),
                SizedBox(
                  height: 38,
                  child: ElevatedButton.icon(
                    onPressed: () {},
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
          ] else ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 38,
                child: ElevatedButton.icon(
                  onPressed: () {},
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
            ),
          ],
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw simple grid/road lines
    for (int i = 0; i < 8; i++) {
      canvas.drawLine(
        Offset(0, size.height * i / 8),
        Offset(size.width, size.height * i / 8),
        paint,
      );
      canvas.drawLine(
        Offset(size.width * i / 8, 0),
        Offset(size.width * i / 8, size.height),
        paint,
      );
    }

    // Draw some diagonal roads
    final roadPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.2, 0),
      Offset(size.width * 0.8, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width, size.height * 0.6),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(_MapPainter oldDelegate) => false;
}