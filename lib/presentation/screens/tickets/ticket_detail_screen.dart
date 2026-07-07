import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../../data/models/ticket_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/status_badge_widget.dart';
import '../../../data/models/user_model.dart';
import '../../../services/supabase_service.dart';

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _showFullImage(BuildContext context, Uint8List imageBytes) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(imageBytes),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final ticketProvider = Provider.of<TicketProvider>(context);
    final ticket = ticketProvider.getTicketById(widget.ticketId);

    if (ticket == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Tiket tidak ditemukan')));
    }

    final user = auth.currentUser!;
    final isAdminOrHelpdesk = user.role.name != 'user';

    return Scaffold(
      appBar: AppBar(
        title: Text(ticket.id),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Detail'),
            Tab(text: 'Komentar'),
            Tab(text: 'Riwayat'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ─── Kirim user ke _buildDetailTab agar bisa cek role ───
          _buildDetailTab(ticket, user, isAdminOrHelpdesk, ticketProvider),
          _buildCommentTab(ticket, user, ticketProvider),
          _buildHistoryTab(ticket),
        ],
      ),
    );
  }

  // ─── PARAMETER TAMBAHAN: user (UserModel) ───────────────────────────────
  Widget _buildDetailTab(
      TicketModel ticket,
      UserModel user,             // ← ditambahkan agar bisa cek user.role
      bool isAdminOrHelpdesk,
      TicketProvider provider,
      ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Judul ──
          Text(ticket.title,
              style:
              const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // ── Badge status / prioritas / kategori ──
          Wrap(
            spacing: 8,
            children: [
              StatusBadge(
                  label: ticket.statusLabel,
                  color: AppTheme.getStatusColor(ticket.statusLabel)),
              StatusBadge(
                  label: ticket.priorityLabel,
                  color: AppTheme.getPriorityColor(ticket.priorityLabel)),
              StatusBadge(label: ticket.categoryLabel, color: Colors.purple),
            ],
          ),
          const Divider(height: 32),

          // ── Info baris ──
          _InfoRow(
              icon: Icons.calendar_today,
              label: 'Dibuat',
              value: DateFormat('dd MMM yyyy, HH:mm').format(ticket.createdAt)),
          _InfoRow(
              icon: Icons.update,
              label: 'Diperbarui',
              value:
              DateFormat('dd MMM yyyy, HH:mm').format(ticket.updatedAt)),

          // ── Nama helpdesk yang di-assign (query dari Supabase) ──
          if (ticket.assignedTo != null)
            FutureBuilder<UserModel?>(
              future: SupabaseService().getUserById(ticket.assignedTo!),
              builder: (_, snap) => _InfoRow(
                icon: Icons.person,
                label: 'Ditangani',
                value: snap.data?.name ?? 'Memuat...',
              ),
            ),

          const Divider(height: 32),

          // ── Deskripsi ──
          const Text('Deskripsi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(ticket.description),

          // ── Lampiran gambar (dari dummy data / bytes) ──
          if (ticket.attachments != null &&
              ticket.attachments!.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Lampiran Gambar',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: ticket.attachments!.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () =>
                        _showFullImage(context, ticket.attachments![index]),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Theme.of(context).dividerTheme.color!),
                        image: DecorationImage(
                          image: MemoryImage(ticket.attachments![index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 24),

          // ── Update Status (admin & helpdesk) ──
          if (isAdminOrHelpdesk) ...[
            const Text('Update Status',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: TicketStatus.values.map((s) {
                final isActive = ticket.status == s;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isActive
                        ? AppTheme.getStatusColor(TicketModel(
                      id: '',
                      title: '',
                      description: '',
                      category: TicketCategory.other,
                      priority: TicketPriority.low,
                      status: s,
                      createdBy: '',
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      comments: [],
                      history: [],
                    ).statusLabel)
                        : null,
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                  onPressed: () =>
                      _showUpdateStatusDialog(s, provider, ticket.id),
                  child: Text(_statusLabel(s)),
                );
              }).toList(),
            ),
          ],

          // ── Assign ke Helpdesk (khusus Admin, tiket masih Open) ──
          //
          // Letaknya DI SINI: setelah blok Update Status.
          // Kondisi: user harus Admin DAN status tiket masih Open
          // (tiket yang sudah in-progress/resolved tidak perlu di-assign ulang)
          if (user.role == UserRole.admin &&
              ticket.status == TicketStatus.open)
            _buildAssignSection(ticket, provider),
        ],
      ),
    );
  }

  // ─── SECTION ASSIGN KE HELPDESK ─────────────────────────────────────────
  Widget _buildAssignSection(TicketModel ticket, TicketProvider provider) {
    return FutureBuilder<List<UserModel>>(
      future: SupabaseService().getAllUsers(),
      builder: (context, snapshot) {
        // Selama data belum siap, tampilkan loading kecil
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // Filter hanya user dengan role helpdesk
        final helpdeskList = snapshot.data!
            .where((u) => u.role == UserRole.helpdesk)
            .toList();

        if (helpdeskList.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('Tidak ada helpdesk tersedia.',
                style: TextStyle(color: Colors.grey)),
          );
        }

        // Nilai dropdown: jika tiket sudah punya assignedTo, tampilkan itu dulu
        String? selectedId = ticket.assignedTo;

        return StatefulBuilder(
          builder: (context, setLocalState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 32),
                const Text('Assign ke Helpdesk',
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: helpdeskList.any((h) => h.id == selectedId)
                      ? selectedId
                      : null,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  hint: const Text('Pilih helpdesk'),
                  items: helpdeskList
                      .map((h) => DropdownMenuItem(
                    value: h.id,
                    child: Text(h.name),
                  ))
                      .toList(),
                  onChanged: (helpdeskId) {
                    if (helpdeskId == null) return;
                    setLocalState(() => selectedId = helpdeskId);

                    // Panggil fungsi assign di provider
                    provider.assignTicket(ticket.id, helpdeskId);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tiket berhasil di-assign ke helpdesk'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ─── HELPER ─────────────────────────────────────────────────────────────
  String _statusLabel(TicketStatus s) {
    switch (s) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
    }
  }

  void _showUpdateStatusDialog(
      TicketStatus newStatus, TicketProvider provider, String ticketId) {
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Update ke ${_statusLabel(newStatus)}?'),
        content: TextField(
          controller: noteCtrl,
          decoration:
          const InputDecoration(labelText: 'Catatan (opsional)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              provider.updateStatus(
                ticketId,
                newStatus,
                noteCtrl.text.isEmpty
                    ? 'Status diperbarui'
                    : noteCtrl.text,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Status berhasil diperbarui'),
                    backgroundColor: Colors.green),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // ─── TAB KOMENTAR ───────────────────────────────────────────────────────
  Widget _buildCommentTab(
      TicketModel ticket, UserModel user, TicketProvider provider) {
    return Column(
      children: [
        Expanded(
          child: ticket.comments.isEmpty
              ? const Center(child: Text('Belum ada komentar'))
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ticket.comments.length,
            itemBuilder: (_, i) {
              final c = ticket.comments[i];
              return _CommentCard(
                  comment: c, isMe: c.userId == user.id);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4)
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentCtrl,
                  decoration: const InputDecoration(
                      hintText: 'Tambah komentar...',
                      border: OutlineInputBorder()),
                  maxLines: null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                color: const Color(0xFF1E88E5),
                onPressed: () {
                  if (_commentCtrl.text.trim().isNotEmpty) {
                    provider.addComment(ticket.id, user.id, user.name,
                        _commentCtrl.text.trim());
                    _commentCtrl.clear();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── TAB RIWAYAT ────────────────────────────────────────────────────────
  Widget _buildHistoryTab(TicketModel ticket) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ticket.history.length,
      itemBuilder: (_, i) {
        final h = ticket.history[ticket.history.length - 1 - i];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppTheme.getStatusColor(TicketModel(
                      id: '',
                      title: '',
                      description: '',
                      category: TicketCategory.other,
                      priority: TicketPriority.low,
                      status: h.status,
                      createdBy: '',
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      comments: [],
                      history: [],
                    ).statusLabel),
                    shape: BoxShape.circle,
                  ),
                ),
                if (i < ticket.history.length - 1)
                  Container(
                      width: 2,
                      height: 50,
                      color: Colors.grey.shade300),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.note,
                        style: const TextStyle(
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text(
                        DateFormat('dd MMM yyyy, HH:mm')
                            .format(h.changedAt),
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── WIDGET PEMBANTU ──────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(color: Colors.grey)),
          Expanded(
              child: Text(value,
                  style:
                  const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final dynamic comment;
  final bool isMe;

  const _CommentCard({required this.comment, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment:
      isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe
              ? const Color(0xFF1E88E5)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 2)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(comment.userName,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                    isMe ? Colors.white70 : Colors.grey[600],
                    fontSize: 12)),
            const SizedBox(height: 4),
            Text(comment.content,
                style: TextStyle(
                    color: isMe ? Colors.white : null)),
            const SizedBox(height: 4),
            Text(DateFormat('HH:mm').format(comment.createdAt),
                style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white60 : Colors.grey)),
          ],
        ),
      ),
    );
  }
}