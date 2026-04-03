import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../presentation/cubits/blood_request_cubit.dart';

/// Create Blood Request Screen
class CreateBloodRequestScreen extends StatefulWidget {
  const CreateBloodRequestScreen({super.key});

  @override
  State<CreateBloodRequestScreen> createState() =>
      _CreateBloodRequestScreenState();
}

class _CreateBloodRequestScreenState extends State<CreateBloodRequestScreen> {
  final _locationController = TextEditingController();

  String? _selectedBloodType;
  int _quantity = 2;
  String _urgencyLevel = 'URGENT';
  int _currentIndex = 1;

  static const _primaryRed = Color(0xFFCC1E1E);
  static const _backgroundBeige = Color(0xFFF5F0EB);

  final List<String> _bloodTypes = [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'
  ];

  final List<String> _urgencyLevels = ['FAIBLE', 'MOYEN', 'URGENT'];

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundBeige,
      body: BlocListener<BloodRequestCubit, BloodRequestState>(
        listener: (context, state) {
          if (state is BloodRequestCreated) {
            Fluttertoast.showToast(msg: 'Demande envoyée avec succès !');
            Navigator.pop(context);
          } else if (state is BloodRequestFailure) {
            Fluttertoast.showToast(msg: state.message);
          }
        },
        child: SafeArea(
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
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // ACTION VITALE label
                      const Text(
                        'ACTION VITALE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _primaryRed,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Title
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                            height: 1.1,
                          ),
                          children: [
                            TextSpan(text: 'Demande de\n'),
                            TextSpan(
                              text: 'Sang',
                              style: TextStyle(color: _primaryRed),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Remplissez les détails ci-dessous pour lancer une alerte de don immédiate.',
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                      ),

                      const SizedBox(height: 28),

                      // Groupe sanguin
                      const Text(
                        'Groupe sanguin',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 14),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1,
                        ),
                        itemCount: _bloodTypes.length,
                        itemBuilder: (context, index) {
                          final type = _bloodTypes[index];
                          final isSelected = _selectedBloodType == type;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedBloodType = type),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                color: isSelected ? _primaryRed : const Color(0xFFEDEAE6),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                type,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      // Quantité
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'QUANTITÉ (UNITÉS)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.black54,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Minus button
                                GestureDetector(
                                  onTap: () {
                                    if (_quantity > 1) setState(() => _quantity--);
                                  },
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEDEAE6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      '−',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ),
                                // Quantity display
                                Text(
                                  _quantity.toString().padLeft(2, '0'),
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                                // Plus button
                                GestureDetector(
                                  onTap: () => setState(() => _quantity++),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: _primaryRed,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(Icons.add, color: Colors.white, size: 22),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Localisation
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'LOCALISATION',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.black54,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _locationController,
                              decoration: InputDecoration(
                                hintText: 'Hôpital Central...',
                                hintStyle: const TextStyle(color: Colors.black26),
                                suffixIcon: const Icon(Icons.location_on_outlined,
                                    color: Colors.black38, size: 20),
                                filled: true,
                                fillColor: const Color(0xFFF0EEEC),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Niveau d'urgence
                      const Text(
                        "Niveau d'urgence",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: _urgencyLevels.map((level) {
                          final isSelected = _urgencyLevel == level;
                          Color bgColor;
                          Color textColor;
                          if (isSelected) {
                            bgColor = _primaryRed;
                            textColor = Colors.white;
                          } else if (level == 'MOYEN') {
                            bgColor = const Color(0xFFFFF3E0);
                            textColor = const Color(0xFFE65100);
                          } else {
                            bgColor = Colors.white;
                            textColor = Colors.black54;
                          }
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () => setState(() => _urgencyLevel = level),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? _primaryRed
                                          : Colors.black12,
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    level,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 28),

                      // Submit button
                      BlocBuilder<BloodRequestCubit, BloodRequestState>(
                        builder: (context, state) {
                          final isLoading = state is BloodRequestLoading;
                          return SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _submit,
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
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Envoyer la demande',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.send_outlined, size: 18),
                                      ],
                                    ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      const Center(
                        child: Text(
                          'En envoyant cette demande, une notification\nprioritaire sera envoyée aux donneurs compatibles\nà proximité.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.black38),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom nav
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_selectedBloodType == null) {
      Fluttertoast.showToast(msg: 'Sélectionnez un groupe sanguin');
      return;
    }
    if (_locationController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'La localisation est obligatoire');
      return;
    }
    context.read<BloodRequestCubit>().createBloodRequest(
          patientName: '',
          bloodType: _selectedBloodType!,
          wilaya: '',
          hospital: _locationController.text,
        );
  }

  Widget _buildBottomNav() {
    const primaryRed = Color(0xFFCC1E1E);
    final items = [
      {'icon': Icons.home_outlined, 'label': 'HOME', 'route': '/home'},
      {'icon': Icons.water_drop_outlined, 'label': 'REQUESTS', 'route': null},
      {'icon': Icons.people_outline, 'label': 'DONORS', 'route': '/search_donors'},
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
                          color: primaryRed,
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
                    color: isActive ? primaryRed : Colors.black38,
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