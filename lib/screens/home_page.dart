import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'mahasiswa_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Email yang ditetapkan sebagai Admin
  static const String adminEmail = 'admin@gmail.com';

  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    // Mengecek role berdasarkan email
    final bool isAdmin = user?.email?.toLowerCase() == adminEmail.toLowerCase();

    final String role = isAdmin ? 'Admin' : 'Mahasiswa';

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard $role'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isAdmin ? Icons.admin_panel_settings : Icons.account_circle,
                size: 80,
                color: isAdmin ? Colors.deepPurple : Colors.blue,
              ),

              const SizedBox(height: 20),

              Text(
                'Selamat Datang, $role!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isAdmin
                      ? Colors.deepPurple.withValues(alpha: 0.1)
                      : Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'ROLE: ${role.toUpperCase()}',
                  style: TextStyle(
                    color: isAdmin ? Colors.deepPurple : Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Akun',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text('Email:'),

                      Text(
                        user?.email ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),

                      const SizedBox(height: 16),

                      const Text('UID:'),

                      SelectableText(user?.uid ?? '-'),

                      const SizedBox(height: 16),

                      const Text('Role:'),

                      Text(
                        role,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isAdmin ? Colors.deepPurple : Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                isAdmin
                    ? 'Anda login sebagai Admin.\n'
                          'Anda memiliki akses untuk mengelola data mahasiswa.'
                    : 'Anda login sebagai Mahasiswa.\n'
                          'Anda dapat melihat dan mengelola data pribadi.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Tombol khusus Admin
              if (isAdmin)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MahasiswaPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.manage_accounts),
                    label: const Text('Kelola Data Mahasiswa'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
