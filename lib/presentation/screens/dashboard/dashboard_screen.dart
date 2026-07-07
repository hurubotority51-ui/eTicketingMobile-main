import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/theme_provider.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/ticket_model.dart';
import '../../../core/theme/app_theme.dart';

class DashboardScreen extends StatefulWidget  {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final tp   = Provider.of<TicketProvider>(context, listen: false);
      final user = auth.currentUser!;

      if (user.role == UserRole.user) {
        tp.loadTicketsForUser(user.id);
      } else if (user.role == UserRole.helpdesk) {
        tp.loadTicketsForHelpdesk(user.id);  // ← hanya tiket yang di-assign
      } else {
        tp.loadAllTickets(); // admin
      }
    });
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi ☀️';
    if (h < 15) return 'Selamat Siang 🌤️';
    if (h < 18) return 'Selamat Sore 🌇';
    return 'Selamat Malam 🌙';
  }

  @override
  Widget build(BuildContext context) {
    final auth   = Provider.of<AuthProvider>(context);
    final tp     = Provider.of<TicketProvider>(context);
    final themeP = Provider.of<ThemeProvider>(context);
    final user   = auth.currentUser!;
    final isUser = user.role == UserRole.user;

    // Tiket yang ditampilkan
    final displayTickets = isUser
        ? tp.getTicketsForUser(user.id)
        : tp.tickets;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () async => await Future.delayed(const Duration(milliseconds: 500)),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(),
                            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500])),
                        const SizedBox(height: 2),
                        Text('Halo, ${user.name.split(' ').first}!',
                            style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Row(
                      children: [
                        _IconBtn(
                          icon: themeP.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          onTap: themeP.toggleTheme,
                        ),
                        const SizedBox(width: 8),
                        _IconBtn(
                          icon: Icons.notifications_outlined,
                          showDot: true,
                          onTap: () => context.push('/notifications'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Stat Cards ──
                Row(
                  children: [
                    _StatCard(
                      label: 'Total Tiket',
                      value: displayTickets.length,
                      icon: Icons.confirmation_number_rounded,
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Open',
                      value: displayTickets.where((t) => t.status == TicketStatus.open).length,
                      icon: Icons.fiber_new_rounded,
                      gradient: LinearGradient(
                        colors: [Colors.orange.shade600, Colors.orange.shade300],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StatCard(
                      label: 'In Progress',
                      value: displayTickets.where((t) => t.status == TicketStatus.inProgress).length,
                      icon: Icons.sync_rounded,
                      gradient: LinearGradient(
                        colors: [Colors.purple.shade600, Colors.purple.shade300],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Resolved',
                      value: displayTickets.where((t) => t.status == TicketStatus.resolved).length,
                      icon: Icons.check_circle_rounded,
                      gradient: LinearGradient(
                        colors: [Colors.green.shade600, Colors.green.shade400],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Bar Chart ──
                _BarChartCard(tickets: displayTickets),
                const SizedBox(height: 24),

                // ── Tiket Terbaru ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tiket Terbaru',
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                    GestureDetector(
                      onTap: () => context.push('/tickets'),
                      child: Text('Lihat Semua',
                          style: GoogleFonts.inter(fontSize: 13, color: AppTheme.primary,
                              fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...displayTickets.take(3).map((t) => _RecentItem(
                      title: t.title,
                      id: t.id,
                      status: t.statusLabel,
                      onTap: () => context.push('/tickets/${t.id}'),
                    )),

                if (isUser) ...[
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/create-ticket'),
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Buat Tiket Baru'),
                  ),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Bar Chart Card ──
class _BarChartCard extends StatelessWidget {
  final List<TicketModel> tickets;
  const _BarChartCard({required this.tickets});

  @override
  Widget build(BuildContext context) {
    // Ambil 7 hari terakhir
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));

    // Hitung tiket per hari
    List<double> counts = days.map((day) {
      return tickets
          .where((t) =>
              t.createdAt.year == day.year &&
              t.createdAt.month == day.month &&
              t.createdAt.day == day.day)
          .length
          .toDouble();
    }).toList();

    // Kalau semua 0 (data dummy tidak ada hari ini), isi dengan data dummy visual
    final allZero = counts.every((c) => c == 0);
    if (allZero) counts = [2, 5, 1, 7, 3, 4, 2];

    final maxY = (counts.reduce((a, b) => a > b ? a : b) + 2).toDouble();
    final dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerTheme.color!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Statistik Tiket',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
              Text('7 Hari Terakhir',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 4),
          Text('Total ${tickets.length} tiket',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400])),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: Theme.of(context).dividerTheme.color!,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 2,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toInt()}',
                        style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400]),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i < 0 || i >= dayLabels.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(dayLabels[i],
                              style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[400])),
                        );
                      },
                    ),
                  ),
                  rightTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                barGroups: List.generate(7, (i) {
                  final isMax = counts[i] == counts.reduce((a, b) => a > b ? a : b);
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: counts[i],
                        width: 22,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        gradient: LinearGradient(
                          colors: isMax
                              ? [AppTheme.primaryDark, AppTheme.primaryLight]
                              : [AppTheme.primary.withOpacity(0.5), AppTheme.primaryLight.withOpacity(0.4)],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ],
                  );
                }),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppTheme.primary,
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      '${rod.toY.toInt()} tiket',
                      GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets kecil ──

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  const _IconBtn({required this.icon, required this.onTap, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Theme.of(context).dividerTheme.color!),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 20),
            if (showDot)
              Positioned(
                top: 8, right: 8,
                child: Container(
                  width: 7, height: 7,
                  decoration: const BoxDecoration(
                    color: Colors.red, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Gradient gradient;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.85), size: 22),
            const SizedBox(height: 12),
            Text('$value',
                style: GoogleFonts.inter(
                    fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 12, color: Colors.white.withOpacity(0.85))),
          ],
        ),
      ),
    );
  }
}

class _RecentItem extends StatelessWidget {
  final String title;
  final String id;
  final String status;
  final VoidCallback onTap;

  const _RecentItem({
    required this.title, required this.id,
    required this.status, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.getStatusColor(status);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerTheme.color!),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.confirmation_number_outlined, color: c, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('#$id', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(status,
                  style: GoogleFonts.inter(
                      fontSize: 11, fontWeight: FontWeight.w600, color: c)),
            ),
          ],
        ),
      ),
    );
  }
}