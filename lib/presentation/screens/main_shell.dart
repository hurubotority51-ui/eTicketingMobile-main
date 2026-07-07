import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../../data/models/user_model.dart';
import '../../core/theme/app_theme.dart';

class MainShell extends StatelessWidget {
  final int currentIndex;
  final Widget child;

  const MainShell({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final auth   = Provider.of<AuthProvider>(context);
    final user   = auth.currentUser!;
    final isUser = user.role == UserRole.user;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerTheme.color!),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: isUser
                ? _buildUserNav(context)
                : _buildAdminHelpdeskNav(context, user.role),
          ),
        ),
      ),
    );
  }

  // ── NAVBAR USER ─────────────────────────────────────────────────────────
  // Index: 0=Dashboard, 1=Tiket, [+]=Buat, 2=Notifikasi, 3=Profil
  Widget _buildUserNav(BuildContext context) {
    return Row(
      children: [
        _NavItem(
          icon: Icons.grid_view_rounded,
          label: 'Dashboard',
          selected: currentIndex == 0,
          onTap: () => context.go('/dashboard'),
        ),
        _NavItem(
          icon: Icons.list_alt_rounded,
          label: 'Tiket',
          selected: currentIndex == 1,
          onTap: () => context.go('/tickets'),
        ),
        // Tombol + tengah
        Expanded(
          child: GestureDetector(
            onTap: () => context.push('/create-ticket'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 26),
                ),
              ],
            ),
          ),
        ),
        _NavItem(
          icon: Icons.notifications_outlined,
          label: 'Notifikasi',
          selected: currentIndex == 2,
          onTap: () => context.go('/notifications'),
        ),
        _NavItem(
          icon: Icons.person_outline_rounded,
          label: 'Profil',
          selected: currentIndex == 3,
          onTap: () => context.go('/profile'),
        ),
      ],
    );
  }

  // ── NAVBAR ADMIN & HELPDESK ──────────────────────────────────────────────
  // Urutan Admin  : 0=Dashboard, 1=Tiket, 2=Notifikasi, 3=Pengguna, 4=Profil
  // Urutan Helpdesk: 0=Dashboard, 1=Tiket, 2=Notifikasi, 3=Profil
  Widget _buildAdminHelpdeskNav(BuildContext context, UserRole role) {
    final isAdmin = role == UserRole.admin;
    return Row(
      children: [
        _NavItem(
          icon: Icons.grid_view_rounded,
          label: 'Dashboard',
          selected: currentIndex == 0,
          onTap: () => context.go('/dashboard'),
        ),
        _NavItem(
          icon: Icons.list_alt_rounded,
          label: 'Tiket',
          selected: currentIndex == 1,
          onTap: () => context.go('/tickets'),
        ),
        _NavItem(
          icon: Icons.notifications_outlined,
          label: 'Notifikasi',
          selected: currentIndex == 2,
          onTap: () => context.go('/notifications'),
        ),

        // ── Tab Pengguna: HANYA Admin, index 3 ──────────────────────────
        if (isAdmin)
          _NavItem(
            icon: Icons.people_outline_rounded,
            label: 'Pengguna',
            selected: currentIndex == 3,
            onTap: () => context.go('/admin/users'),
          ),

        // ── Profil: Admin=index 4, Helpdesk=index 3 ─────────────────────
        _NavItem(
          icon: Icons.person_outline_rounded,
          label: 'Profil',
          selected: currentIndex == (isAdmin ? 4 : 3),
          onTap: () => context.go('/profile'),
        ),
      ],
    );
  }
}

// ─── NAV ITEM ─────────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppTheme.primary
        : Theme.of(context).bottomNavigationBarTheme.unselectedItemColor!;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}