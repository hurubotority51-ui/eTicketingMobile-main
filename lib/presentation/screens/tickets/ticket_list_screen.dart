import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/ticket_card_widget.dart';
import '../../widgets/empty_widget.dart';

class TicketListScreen extends StatelessWidget {
  const TicketListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final tp = Provider.of<TicketProvider>(context);
    final user = auth.currentUser!;
    final isUser = user.role == UserRole.user;

    final list = isUser
        ? tp.getTicketsForUser(user.id)
        : tp.filteredTickets;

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
                  Text('Tiket',
                      style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w700)),
                  if (isUser)
                    GestureDetector(
                      onTap: () => context.push('/create-ticket'),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.add,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.black
                                : Colors.white),
                      ),
                    ),
                ],
              ),
            ),

            // Filter (admin/helpdesk)
            if (!isUser)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['all', 'open', 'in progress', 'resolved', 'closed'].map((s) {
                      final selected = tp.filterStatus == s;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => tp.setFilterStatus(s),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).cardTheme.color,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Theme.of(context).dividerTheme.color!),
                            ),
                            child: Text(
                              s == 'all' ? 'Semua' : s,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: selected
                                    ? (Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            Expanded(
              child: list.isEmpty
                  ? const EmptyWidget(message: 'Belum ada tiket')
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => TicketCardWidget(ticket: list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}