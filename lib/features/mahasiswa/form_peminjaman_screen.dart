import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gradient_background.dart';

class FormPeminjamanScreen extends StatefulWidget {
  final String labId;
  final String namaLab;

  const FormPeminjamanScreen({
    super.key,
    required this.labId,
    required this.namaLab,
  });

  @override
  State<FormPeminjamanScreen> createState() => _FormPeminjamanScreenState();
}

class _FormPeminjamanScreenState extends State<FormPeminjamanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keperluanController = TextEditingController();
  final _prodiController = TextEditingController();
  final _penanggungJawabController = TextEditingController();

  DateTime? _tanggal;
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;
  bool _isSubmitting = false;

  Future<void> _pilihTanggal() async {
    final result = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (result != null) setState(() => _tanggal = result);
  }

  Future<void> _pilihJam(bool mulai) async {
    final result = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (result != null) {
      setState(() => mulai ? _jamMulai = result : _jamSelesai = result);
    }
  }

  String _formatJam(TimeOfDay? t) =>
      t == null ? 'Pilih jam' : t.format(context);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null || _jamMulai == null || _jamSelesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi tanggal dan jam terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final userDoc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final nim = userDoc.data()?['nim'] ?? '-';

      await FirebaseFirestore.instance.collection('peminjaman').add({
        'id_lab': widget.labId,
        'nama_lab': widget.namaLab,
        'uid_peminjam': uid,
        'nim_peminjam': nim,
        'keperluan': _keperluanController.text.trim(),
        'tanggal': Timestamp.fromDate(_tanggal!),
        'jam_mulai': _jamMulai!.format(context),
        'jam_selesai': _jamSelesai!.format(context),
        'prodi_unit': _prodiController.text.trim(),
        'penanggung_jawab': _penanggungJawabController.text.trim(),
        'status': 'menunggu',
        'created_at': Timestamp.now(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Peminjaman diajukan, menunggu persetujuan admin.')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengajukan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pinjam ${widget.namaLab}')),
      body: GradientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.black, width: 2),
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _keperluanController,
                    decoration: const InputDecoration(labelText: 'Keperluan / Nama Kegiatan'),
                    validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_tanggal == null
                        ? 'Pilih Hari/Tanggal/Bulan/Tahun'
                        : '${_tanggal!.day}/${_tanggal!.month}/${_tanggal!.year}'),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: _pilihTanggal,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Mulai: ${_formatJam(_jamMulai)}'),
                          onTap: () => _pilihJam(true),
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Selesai: ${_formatJam(_jamSelesai)}'),
                          onTap: () => _pilihJam(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _prodiController,
                    decoration: const InputDecoration(labelText: 'Prodi / Unit'),
                    validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _penanggungJawabController,
                    decoration: const InputDecoration(labelText: 'Nama Penanggung Jawab'),
                    validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('AJUKAN PEMINJAMAN'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
