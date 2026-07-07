import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/ticket_model.dart';
import '../data/models/user_model.dart';
import '../data/models/notification_model.dart';

class SupabaseService {
  final _db = Supabase.instance.client;

  // ── AUTH / USERS ───────────────────────────────────────────────────────

  Future<UserModel?> login(String email, String password) async {
    final res = await _db
        .from('users')
        .select()
        .eq('email', email)
        .eq('password', password)
        .maybeSingle();
    if (res == null) return null;
    return UserModel.fromJson(res);
  }

  Future<List<UserModel>> getAllUsers() async {
    final res = await _db.from('users').select();
    return (res as List).map((e) => UserModel.fromJson(e)).toList();
  }

  /// Ambil satu user berdasarkan ID — dipakai untuk menampilkan nama
  /// helpdesk yang di-assign di ticket_detail_screen.dart
  Future<UserModel?> getUserById(String userId) async {
    final res = await _db
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (res == null) return null;
    return UserModel.fromJson(res);
  }

  Future<void> createUser(UserModel user) async {
    await _db.from('users').insert({
      'id':         user.id,
      'name':       user.name,
      'email':      user.email,
      'password':   user.password,
      'role':       user.role.name,
      'created_at': user.createdAt.toIso8601String(),
    });
  }

  /// Nonaktifkan pengguna — set is_active = false.
  /// Pastikan kolom ini sudah ditambahkan di Supabase:
  ///   ALTER TABLE users ADD COLUMN is_active BOOLEAN DEFAULT TRUE;
  Future<void> deactivateUser(String userId) async {
    await _db
        .from('users')
        .update({'is_active': false})
        .eq('id', userId);
  }

  // ── TICKETS ────────────────────────────────────────────────────────────

  /// Ambil semua tiket beserta relasi (untuk admin)
  Future<List<TicketModel>> getAllTickets() async {
    final res = await _db
        .from('tickets')
        .select('*, comments(*), ticket_history(*), ticket_attachments(*)')
        .order('created_at', ascending: false);
    return (res as List).map((e) => TicketModel.fromJson(e)).toList();
  }

  /// Ambil tiket milik user tertentu
  Future<List<TicketModel>> getTicketsByUser(String userId) async {
    final res = await _db
        .from('tickets')
        .select('*, comments(*), ticket_history(*), ticket_attachments(*)')
        .eq('created_by', userId)
        .order('created_at', ascending: false);
    return (res as List).map((e) => TicketModel.fromJson(e)).toList();
  }

  /// Ambil tiket yang di-assign ke helpdesk tertentu
  Future<List<TicketModel>> getTicketsAssignedTo(String userId) async {
    final res = await _db
        .from('tickets')
        .select('*, comments(*), ticket_history(*), ticket_attachments(*)')
        .eq('assigned_to', userId)
        .order('created_at', ascending: false);
    return (res as List).map((e) => TicketModel.fromJson(e)).toList();
  }

  Future<void> createTicket({
    required String id,
    required String title,
    required String description,
    required TicketCategory category,
    required TicketPriority priority,
    required String createdBy,
  }) async {
    await _db.from('tickets').insert({
      'id':          id,
      'title':       title,
      'description': description,
      'category':    category.name,
      'priority':    priority.name,
      'status':      TicketStatus.open.name,
      'created_by':  createdBy,
    });

    // Otomatis tambah history pertama
    await _db.from('ticket_history').insert({
      'ticket_id': id,
      'status':    TicketStatus.open.name,
      'note':      'Tiket dibuat',
    });
  }

  Future<void> updateTicketStatus({
    required String ticketId,
    required TicketStatus status,
    required String note,
    String? assignedTo,
  }) async {
    final update = {
      'status':     status.name,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (assignedTo != null) update['assigned_to'] = assignedTo;

    await _db.from('tickets').update(update).eq('id', ticketId);

    await _db.from('ticket_history').insert({
      'ticket_id': ticketId,
      'status':    status.name,
      'note':      note,
    });
  }

  // ── COMMENTS ───────────────────────────────────────────────────────────

  Future<void> addComment({
    required String id,
    required String ticketId,
    required String userId,
    required String userName,
    required String content,
  }) async {
    await _db.from('comments').insert({
      'id':        id,
      'ticket_id': ticketId,
      'user_id':   userId,
      'user_name': userName,
      'content':   content,
    });

    await _db.from('tickets').update({
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', ticketId);
  }

  // ── NOTIFICATIONS ──────────────────────────────────────────────────────

  Future<List<NotificationModel>> getNotifications() async {
    final res = await _db
        .from('notifications')
        .select()
        .order('created_at', ascending: false);
    return (res as List).map((e) => NotificationModel.fromJson(e)).toList();
  }

  Future<void> addNotification({
    required String id,
    required String title,
    required String message,
    required String ticketId,
  }) async {
    await _db.from('notifications').insert({
      'id':        id,
      'title':     title,
      'message':   message,
      'ticket_id': ticketId,
      'is_read':   false,
    });
  }

  Future<void> markNotificationRead(String id) async {
    await _db.from('notifications')
        .update({'is_read': true}).eq('id', id);
  }

  Future<void> markAllNotificationsRead() async {
    await _db.from('notifications')
        .update({'is_read': true}).eq('is_read', false);
  }

  // ── ATTACHMENTS ────────────────────────────────────────────────────────

  Future<String?> uploadAttachment({
    required String ticketId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    try {
      final path =
          '$ticketId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _db.storage.from('attachments').uploadBinary(path, fileBytes);
      final url =
      _db.storage.from('attachments').getPublicUrl(path);

      await _db.from('ticket_attachments').insert({
        'ticket_id': ticketId,
        'file_url':  url,
        'file_name': fileName,
      });
      return url;
    } catch (e) {
      return null;
    }
  }
}