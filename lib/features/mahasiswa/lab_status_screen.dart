import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/logout_button.dart';
import 'form_peminjaman_screen.dart';

/// Menampilkan status real-time ke-4 laboratorium dari Firestore.
/// Mahasiswa bisa tap "Ajukan Peminjaman" jika status lab "tersedia".
class LabStatusScreen extends StatelessWidget {
  const LabStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status Laboratorium'),
        actions: const [LogoutButton()],
      ),
      body: GradientBackground(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('laboratorium')
              .orderBy('nama')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: AppColors.white));
            }

            final labs = snapshot.data!.docs;

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: labs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final data = labs[index].data() as Map<String, dynamic>;
                final labId = labs[index].id;
                final tersedia = data['status'] == 'tersedia';

                return _LabCard(
                  nama: data['nama'] ?? '-',
                  ruang: data['ruang'] ?? '-',
                  lantai: data['lantai']?.toString() ?? '-',
                  kapasitas: data['kapasitas']?.toString() ?? '-',
                  tersedia: tersedia,
                  onAjukan: tersedia
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormPeminjamanScreen(
                                labId: labId,
                                namaLab: data['nama'],
                              ),
                            ),
                          )
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _LabCard extends StatelessWidget {
  final String nama;
  final String ruang;
  final String lantai;
  final String kapasitas;
  final bool tersedia;
  final VoidCallback? onAjukan;

  const _LabCard({
    required this.nama,
    required this.ruang,
    required this.lantai,
    required this.kapasitas,
    required this.tersedia,
    required this.onAjukan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  nama,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tersedia ? AppColors.statusTersedia : AppColors.statusDigunakan,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tersedia ? 'Tersedia' : 'Digunakan',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Ruang $ruang, Lantai $lantai · Kapasitas $kapasitas orang',
              style: const TextStyle(color: AppColors.greyText, fontSize: 13)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onAjukan,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    onAjukan == null ? Colors.grey.shade300 : AppColors.buttonYellow,
              ),
              child: const Text('Ajukan Peminjaman'),
            ),
          ),
        ],
      ),
    );
  }
}
