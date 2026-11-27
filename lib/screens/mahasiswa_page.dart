import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _jurusanController = TextEditingController();

  @override
  void dispose() {
    _nimController.dispose();
    _namaController.dispose();
    _jurusanController.dispose();
    super.dispose();
  }

  // Menambahkan data mahasiswa
  Future<void> _tambahMahasiswa() async {
    if (_nimController.text.isEmpty ||
        _namaController.text.isEmpty ||
        _jurusanController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua data harus diisi')));
      return;
    }

    try {
      await _firestore.collection('mahasiswa').add({
        'nim': _nimController.text,
        'nama': _namaController.text,
        'jurusan': _jurusanController.text,
        'createdAt': Timestamp.now(),
      });

      _nimController.clear();
      _namaController.clear();
      _jurusanController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data mahasiswa berhasil ditambahkan')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menambahkan data: $e')));
    }
  }

  // Menghapus data mahasiswa
  Future<void> _hapusMahasiswa(String id) async {
    try {
      await _firestore.collection('mahasiswa').doc(id).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Data berhasil dihapus')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus data: $e')));
    }
  }

  // Mengedit data mahasiswa
  Future<void> _editMahasiswa(
    String id,
    String nim,
    String nama,
    String jurusan,
  ) async {
    _nimController.text = nim;
    _namaController.text = nama;
    _jurusanController.text = jurusan;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Mahasiswa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nimController,
                decoration: const InputDecoration(labelText: 'NIM'),
              ),
              TextField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: _jurusanController,
                decoration: const InputDecoration(labelText: 'Jurusan'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _nimController.clear();
                _namaController.clear();
                _jurusanController.clear();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _firestore.collection('mahasiswa').doc(id).update({
                    'nim': _nimController.text,
                    'nama': _namaController.text,
                    'jurusan': _jurusanController.text,
                  });

                  if (!mounted) return;

                  Navigator.pop(context);

                  _nimController.clear();
                  _namaController.clear();
                  _jurusanController.clear();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Data berhasil diperbarui')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal mengedit data: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // Form tambah mahasiswa
  void _showTambahDialog() {
    _nimController.clear();
    _namaController.clear();
    _jurusanController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah Mahasiswa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nimController,
                decoration: const InputDecoration(labelText: 'NIM'),
              ),
              TextField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: _jurusanController,
                decoration: const InputDecoration(labelText: 'Jurusan'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _tambahMahasiswa();

                if (!mounted) return;

                Navigator.pop(context);
              },
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Mahasiswa')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showTambahDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('mahasiswa').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada data mahasiswa'));
          }

          final mahasiswa = snapshot.data!.docs;

          return ListView.builder(
            itemCount: mahasiswa.length,
            itemBuilder: (context, index) {
              final data = mahasiswa[index];
              final id = data.id;

              final nim = data['nim'] ?? '';
              final nama = data['nama'] ?? '';
              final jurusan = data['jurusan'] ?? '';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(nama),
                  subtitle: Text('NIM: $nim\nJurusan: $jurusan'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editMahasiswa(id, nim, nama, jurusan);
                      } else if (value == 'hapus') {
                        _hapusMahasiswa(id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
