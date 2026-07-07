import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../data/models/notification_model.dart';
import '../../services/supabase_service.dart';   

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final data = await SupabaseService().getNotifications();
      setState(() {
        _notifications = data;
        _isLoading     = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllRead() async {
    await SupabaseService().markAllNotificationsRead();
    setState(() { for (var n in _notifications) n.isRead = true; });
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Notifikasi',
                      style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w700)),
                  if (unread > 0)
                    GestureDetector(
                      onTap: () => setState(() { for (var n in _notifications) n.isRead = true; }),
                      child: Text('Tandai semua',
                          style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500])),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off_outlined, size: 56, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          Text('Tidak ada notifikasi',
                              style: GoogleFonts.inter(color: Colors.grey[400])),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _notifications.length,
                      itemBuilder: (_, i) {
                        final n = _notifications[i];
                        return GestureDetector(
                          onTap: () {
                            setState(() => n.isRead = true);
                            context.push('/tickets/${n.ticketId}');
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: n.isRead
                                  ? Theme.of(context).cardTheme.color
                                  : Theme.of(context).colorScheme.primary.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: n.isRead
                                    ? Theme.of(context).dividerTheme.color!
                                    : Theme.of(context).colorScheme.primary.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: n.isRead ? Colors.grey.shade100 : Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.notifications_rounded,
                                      color: n.isRead ? Colors.grey : Colors.blue, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(n.title,
                                          style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(n.message,
                                          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Text(DateFormat('dd MMM, HH:mm').format(n.createdAt),
                                          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[400])),
                                    ],
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.blue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}