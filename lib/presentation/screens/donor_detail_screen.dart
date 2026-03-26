import 'package:flutter/material.dart';
import '../../data/models/donor_model.dart';

/// Donor Detail Screen
class DonorDetailScreen extends StatelessWidget {
  final DonorModel donor;

  const DonorDetailScreen({
    super.key,
    required this.donor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donor Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      child: Text(
                        donor.bloodType,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      donor.user.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(
                        donor.isEligible ? 'Eligible' : 'Not Eligible',
                      ),
                      backgroundColor:
                          donor.isEligible ? Colors.green[100] : Colors.red[100],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Information section
            Text(
              'Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.bloodtype),
                    title: const Text('Blood Type'),
                    trailing: Text(donor.bloodType),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.phone),
                    title: const Text('Phone'),
                    trailing: Text(donor.user.phone),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.location_on),
                    title: const Text('Wilaya'),
                    trailing: Text(donor.user.wilaya),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Last Donation'),
                    trailing: Text(
                      donor.lastDonationDate ?? 'Never',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Eligibility section
            if (!donor.isEligible &&
                donor.restrictionReason.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Eligibility Restriction',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        donor.restrictionReason,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            // Contact button
            if (donor.isEligible)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.call),
                  label: const Text('Contact Donor'),
                  onPressed: () {
                    // Implement contact functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Contact functionality coming soon'),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
