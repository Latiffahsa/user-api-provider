import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'user_detail_screen.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../widgets/user_card.dart';
import 'post_list_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengguna'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.article_outlined),
            tooltip: 'Lihat Posts',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PostListScreen()),
              );
            },
          ),
          // Muat ulang biasa: memakai cache kalau data sudah ada
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang (pakai cache)',
            onPressed: () {
              final provider = context.read<UserProvider>();
              if (provider.isDataLoaded) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data sudah ada (cache), tidak fetch ulang'),
                  ),
                );
              }
              provider.fetchUsers();
            },
          ),
          // Tombol Force Refresh: selalu fetch ulang dari API
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Force Refresh',
            onPressed: () {
              context.read<UserProvider>().fetchUsers(forceRefresh: true);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                context.read<UserProvider>().search(value);
              },
              decoration: InputDecoration(
                hintText: 'Cari nama atau email...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<UserProvider>().search('');
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          // Consumer diganti widget terpisah yang memakai context.select
          const Expanded(child: _UserListBody()),
        ],
      ),
    );
  }
}

///  Body list. Memakai context.select supaya hanya rebuild
/// kalau nilai yang dipilih benar-benar berubah.
class _UserListBody extends StatelessWidget {
  const _UserListBody();

  @override
  Widget build(BuildContext context) {
    debugPrint('_UserListBody rebuild'); //  opsional, untuk bukti rebuild

    final isLoading = context.select<UserProvider, bool>((p) => p.isLoading);
    final hasError = context.select<UserProvider, bool>((p) => p.hasError);
    final errorMessage = context.select<UserProvider, String?>(
      (p) => p.errorMessage,
    );
    final isEmpty = context.select<UserProvider, bool>((p) => p.isEmpty);
    final noSearchResult = context.select<UserProvider, bool>(
      (p) => p.noSearchResult,
    );
    final users = context.select<UserProvider, List<User>>(
      (p) => p.filteredUsers,
    );

    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat data...'),
          ],
        ),
      );
    }

    if (hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<UserProvider>().fetchUsers();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (isEmpty) {
      return const Center(child: Text('Tidak ada data pengguna'));
    }

    if (noSearchResult) {
      final query = context.select<UserProvider, String>((p) => p.searchQuery);
      return Center(child: Text('Tidak ada hasil untuk "$query"'));
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<UserProvider>().refresh();
      },
      child: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return UserCard(
            user: user,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
              );
            },
          );
        },
      ),
    );
  }

  // sekarang menerima context sebagai parameter
  void _showUserDetail(BuildContext context, User user) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Username: ${user.username}'),
            Text('Email: ${user.email}'),
            Text('Telepon: ${user.phone}'),
            Text('Website: ${user.website}'),
            Text('Perusahaan: ${user.company.name}'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
