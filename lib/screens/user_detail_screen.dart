import 'package:flutter/material.dart';

import '../models/user.dart';

/// Halaman detail user. Data user dikirim lewat constructor.
class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(user.name),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.deepPurple,
              child: Text(
                user.initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              user.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(
              '@${user.username}',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Kontak',
            icon: Icons.contact_mail,
            items: {
              'Email': user.email,
              'Telepon': user.phone,
              'Website': user.website,
            },
          ),
          _SectionCard(
            title: 'Alamat',
            icon: Icons.home,
            items: {
              'Jalan': user.address.street,
              'Suite': user.address.suite,
              'Kota': user.address.city,
              'Kode Pos': user.address.zipcode,
            },
          ),
          _SectionCard(
            title: 'Koordinat (Geo)',
            icon: Icons.location_on,
            items: {
              'Latitude': user.address.geo.lat,
              'Longitude': user.address.geo.lng,
            },
          ),
          _SectionCard(
            title: 'Perusahaan',
            icon: Icons.business,
            items: {
              'Nama': user.company.name,
              'Catchphrase': user.company.catchPhrase,
              'BS': user.company.bs,
            },
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Map<String, String> items;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...items.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        e.key,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    Expanded(child: Text(e.value)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
