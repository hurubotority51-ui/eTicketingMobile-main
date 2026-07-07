import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../data/models/ticket_model.dart';
import '../../core/theme/app_theme.dart';

class TicketCardWidget extends StatelessWidget {
  final TicketModel ticket;
  const TicketCardWidget({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.getStatusColor(ticket.statusLabel);
    final priorityColor = AppTheme.getPriorityColor(ticket.priorityLabel);

    return GestureDetector(
      onTap: () => context.push('/tickets/${ticket.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerTheme.color!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Jika ada lampiran, tampilkan thumbnail. Jika tidak, ikon standar.
                if (ticket.attachments != null && ticket.attachments!.isNotEmpty)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      image: DecorationImage(
                        image: MemoryImage(ticket.attachments!.first),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(Icons.confirmation_number_outlined, color: statusColor, size: 18),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ticket.title,
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('#${ticket.id}',
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(ticket.statusLabel,
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Tag(label: ticket.categoryLabel, color: Colors.purple),
                const SizedBox(width: 6),
                _Tag(label: ticket.priorityLabel, color: priorityColor),
                const Spacer(),
                // Ikon klip kertas kecil jika ada lampiran
                if (ticket.attachments != null && ticket.attachments!.isNotEmpty) ...[
                  Icon(Icons.attach_file_rounded, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                ],
                Text(DateFormat('dd MMM').format(ticket.createdAt),
                    style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
    );
  }
}