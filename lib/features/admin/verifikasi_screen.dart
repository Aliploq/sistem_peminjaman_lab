import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/logout_button.dart';

/// Admin melihat daftar peminjaman berstatus "menunggu" dan bisa
/// menyetujui atau menolak. Saat disetujui, status lab otomatis
/// diubah jadi "digunakan".
class VerifikasiScreen extends StatelessWidget {
  const VerifikasiScreen({super.key});

  Future<void> _prosesPeminjaman(
      BuildContext context, String docId, String labId, bool disetujui) async {
    final batch = FirebaseFirestore.instance.batch();
    final peminjamanRef =
        FirebaseFirestore.instance.collection('peminjaman').doc(docId);
    batch.update(peminjamanRef, {'status': disetujui ? 'disetujui' : 'ditolak'});

    if (disetujui) {
      final labRef = FirebaseFirestore.instance.collection('laboratorium').doc(labId);
      batch.update(labRef, {'status': 'digunakan'});
    }

    await batch.commit();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(disetujui ? 'Peminjaman disetujui' : 'Peminjaman ditolak')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Peminjaman'),
        actions: const [LogoutButton()],
      ),
      body: GradientBackground(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('peminjaman')
              .where('status', isEqualTo: 'menunggu')
              .orderBy('created_at', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: AppColors.white));
            }
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(
                child: Text('Tidak ada pengajuan menunggu.',
                    style: TextStyle(color: AppColors.white)),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: docs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final data = docs[i].data() as Map<String, dynamic>;
                final tgl = (data['tanggal'] as Timestamp).toDate();

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.black, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['nama_lab'] ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('${data['keperluan']} · ${data['prodi_unit']}'),
                      Text('${tgl.day}/${tgl.month}/${tgl.year}  '
                          '${data['jam_mulai']} - ${data['jam_selesai']}'),
                      Text('PJ: ${data['penanggung_jawab']} (NIM ${data['nim_peminjam']})',
                          style: const TextStyle(color: AppColors.greyText, fontSize: 13)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _prosesPeminjaman(
                                  context, docs[i].id, data['id_lab'], false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.statusDitolak,
                                side: const BorderSide(color: AppColors.statusDitolak),
                              ),
                              child: const Text('Tolak'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _prosesPeminjaman(
                                  context, docs[i].id, data['id_lab'], true),
                              child: const Text('Setujui'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
