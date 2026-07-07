import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../../data/models/ticket_model.dart';
import '../../../core/theme/app_theme.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  TicketCategory _category = TicketCategory.hardware;
  TicketPriority _priority = TicketPriority.medium;
  bool _isLoading = false;

  // Simpan lampiran sebagai bytes (support web & mobile)
  final List<Map<String, dynamic>> _attachments = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Ambil dari kamera (web: pakai kamera laptop) ──
  Future<void> _pickCamera() async {
    try {
      final XFile? img = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (img == null) return;
      final bytes = await img.readAsBytes();
      setState(() => _attachments.add({
        'type': 'image',
        'bytes': bytes,
        'name': img.name.isEmpty ? 'foto_kamera.jpg' : img.name,
      }));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Kamera tidak tersedia: $e'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  // ── Ambil dari galeri (web: file picker gambar) ──
  Future<void> _pickGallery() async {
    try {
      final XFile? img = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (img == null) return;
      final bytes = await img.readAsBytes();
      setState(() => _attachments.add({
        'type': 'image',
        'bytes': bytes,
        'name': img.name,
      }));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal membuka galeri: $e'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  // ── Pilih file (PDF, DOC, XLS) ──
  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx'],
        withData: true, // ← penting untuk web: ambil bytes langsung
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      if (file.bytes == null) return;
      setState(() => _attachments.add({
        'type': 'file',
        'bytes': file.bytes!,
        'name': file.name,
      }));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal memilih file: $e'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text('Tambah Lampiran',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.blue),
                ),
                title: Text('Kamera', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                subtitle: Text('Ambil foto dari kamera',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                onTap: () { Navigator.pop(context); _pickCamera(); },
              ),
              ListTile(
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: Colors.green),
                ),
                title: Text('Galeri', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                subtitle: Text('Pilih gambar dari perangkat',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                onTap: () { Navigator.pop(context); _pickGallery(); },
              ),
              ListTile(
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.insert_drive_file_rounded, color: Colors.orange),
                ),
                title: Text('File Dokumen', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                subtitle: Text('PDF, DOC, XLS',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                onTap: () { Navigator.pop(context); _pickFile(); },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final tp   = Provider.of<TicketProvider>(context, listen: false);

    // Filter lampiran: pastikan hanya bertipe gambar, dan convert ke List<Uint8List>
    final imageAttachments = _attachments
        .where((item) => item['type'] == 'image')
        .map((item) => item['bytes'] as Uint8List)
        .toList();

    await tp.createTicket(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      priority: _priority,
      createdBy: auth.currentUser!.id,
      // Tambahkan data lampiran jika ada
      attachments: imageAttachments.isNotEmpty ? imageAttachments : null,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Tiket berhasil dibuat!', style: GoogleFonts.inter()),
      backgroundColor: Colors.green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
    context.go('/tickets');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerTheme.color!),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Buat Tiket Baru',
                      style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Judul Masalah'),
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(
                            hintText: 'Contoh: Printer tidak bisa nyala'),
                        validator: (v) =>
                        v == null || v.isEmpty ? 'Judul tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 16),

                      _label('Deskripsi'),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 4,
                        decoration: const InputDecoration(
                            hintText: 'Jelaskan masalah secara detail...'),
                        validator: (v) =>
                        v == null || v.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 16),

                      _label('Kategori'),
                      DropdownButtonFormField<TicketCategory>(
                        value: _category,
                        decoration: const InputDecoration(),
                        items: TicketCategory.values.map((c) {
                          final label = c == TicketCategory.hardware ? 'Hardware'
                              : c == TicketCategory.software  ? 'Software'
                              : c == TicketCategory.network   ? 'Network'
                              : 'Other';
                          return DropdownMenuItem(
                              value: c, child: Text(label, style: GoogleFonts.inter()));
                        }).toList(),
                        onChanged: (v) => setState(() => _category = v!),
                      ),
                      const SizedBox(height: 16),

                      _label('Prioritas'),
                      Row(
                        children: [
                          _PriorityChip(
                            label: 'Low', selected: _priority == TicketPriority.low,
                            color: Colors.green,
                            onTap: () => setState(() => _priority = TicketPriority.low),
                          ),
                          const SizedBox(width: 8),
                          _PriorityChip(
                            label: 'Medium', selected: _priority == TicketPriority.medium,
                            color: Colors.orange,
                            onTap: () => setState(() => _priority = TicketPriority.medium),
                          ),
                          const SizedBox(width: 8),
                          _PriorityChip(
                            label: 'High', selected: _priority == TicketPriority.high,
                            color: Colors.red,
                            onTap: () => setState(() => _priority = TicketPriority.high),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── Tombol Lampiran ──
                      _label('Lampiran (Opsional)'),
                      GestureDetector(
                        onTap: _showAttachmentOptions,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Theme.of(context).dividerTheme.color!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.attach_file_rounded,
                                  size: 20, color: AppTheme.primary),
                              const SizedBox(width: 8),
                              Text('Tambah Lampiran',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ),

                      // ── Preview Lampiran ──
                      if (_attachments.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ..._attachments.asMap().entries.map((entry) {
                          final i = entry.key;
                          final a = entry.value;
                          final bytes = a['bytes'] as Uint8List;
                          final isImage = a['type'] == 'image';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardTheme.color,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Theme.of(context).dividerTheme.color!),
                            ),
                            child: Row(
                              children: [
                                // Preview gambar atau icon file
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: isImage
                                      ? Image.memory(bytes,
                                      width: 44, height: 44, fit: BoxFit.cover)
                                      : Container(
                                    width: 44, height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                        Icons.insert_drive_file_rounded,
                                        color: Colors.orange),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(a['name'],
                                          style: GoogleFonts.inter(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                      Text(
                                        '${(bytes.lengthInBytes / 1024).toStringAsFixed(1)} KB',
                                        style: GoogleFonts.inter(
                                            fontSize: 11, color: Colors.grey[500]),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () =>
                                      setState(() => _attachments.removeAt(i)),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        child: _isLoading
                            ? const SizedBox(
                            height: 20, width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                            : const Text('Kirim Tiket'),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500)),
  );
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label, required this.selected,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? color.withOpacity(0.12)
                : Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Theme.of(context).dividerTheme.color!,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? color : null,
              )),
        ),
      ),
    );
  }
}