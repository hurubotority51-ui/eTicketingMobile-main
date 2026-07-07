import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/ticket_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final themeP = Provider.of<ThemeProvider>(context);
    final tp = Provider.of<TicketProvider>(context);
    final user = auth.currentUser!;
    final myTickets = tp.getTicketsForUser(user.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profil', style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),

              // Avatar & info
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).dividerTheme.color!),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white : Colors.black,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(user.name[0].toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.black : Colors.white,
                            )),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                          Text(user.email, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500])),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(user.roleName,
                                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stat tiket
              Row(
                children: [
                  _StatCard(label: 'Total', value: myTickets.length),
                  const SizedBox(width: 10),
                  _StatCard(label: 'Open', value: myTickets.where((t) => t.status.name == 'open').length),
                  const SizedBox(width: 10),
                  _StatCard(label: 'Selesai', value: myTickets.where((t) => t.status.name == 'resolved' || t.status.name == 'closed').length),
                ],
              ),
              const SizedBox(height: 24),

              // Settings
              Text('Pengaturan', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[500])),
              const SizedBox(height: 8),
              _SettingTile(
                icon: themeP.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                label: 'Dark Mode',
                trailing: Switch(
                  value: themeP.isDarkMode,
                  onChanged: (_) => themeP.toggleTheme(),
                  activeColor: isDark ? Colors.white : Colors.black,
                ),
              ),
              _SettingTile(
                icon: Icons.notifications_outlined,
                label: 'Notifikasi',
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => context.push('/notifications'),
              ),
              const SizedBox(height: 24),

              // Logout
              GestureDetector(
                onTap: () {
                  auth.logout();
                  context.go('/login');
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                      const SizedBox(width: 12),
                      Text('Logout', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.red)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerTheme.color!),
        ),
        child: Column(
          children: [
            Text('$value', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700)),
            Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingTile({required this.icon, required this.label, required this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerTheme.color!),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500))),
            trailing,
          ],
        ),
      ),
    );
  }
}