import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/member.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: _buildAppBar(context, isDark, appState),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(context),
              const SizedBox(height: 24),
              _buildAnalyticsCards(context, isDark, appState),
              const SizedBox(height: 24),
              _buildChartsSection(context, isDark, appState),
              const SizedBox(height: 24),
              _buildRecentActivityTable(context, isDark, appState),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark, AppState appState) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.terminal,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Tech Club Admin',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        'Management System',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Theme.of(context).colorScheme.primary.withOpacity(0.6)
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          color: Colors.grey,
          onPressed: () {
            Navigator.pushNamed(context, '/notifications');
          },
        ),
        const SizedBox(width: 8),
        Container(
          height: 32,
          width: 1,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () => Navigator.pushNamed(context, '/profile'),
          child: Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    appState.userName,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    appState.userRole,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.6)
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Container(
                margin: const EdgeInsets.only(right: 16),
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                ),
                child: Icon(
                  Icons.account_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Executive Summary',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Overview of the club's current standing and growth.",
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildAnalyticsCards(BuildContext context, bool isDark, AppState appState) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              context,
              isDark,
              title: 'Total Members',
              value: appState.totalMembers.toString(),
              icon: Icons.groups,
              trend: '+5%',
              trendUp: true,
            ),
            _buildStatCard(
              context,
              isDark,
              title: 'Active Projects',
              value: appState.activeProjects.toString(),
              icon: Icons.category,
            ),
            _buildStatCard(
              context,
              isDark,
              title: 'Attendance Rate',
              value: '${appState.avgAttendance.toStringAsFixed(1)}%',
              icon: Icons.calendar_today,
              trend: '+2%',
              trendUp: true,
            ),
            _buildStatCard(
              context,
              isDark,
              title: 'Upcoming Meetings',
              value: appState.meetings.length.toString(),
              icon: Icons.assignment_turned_in,
              trend: '+1',
              trendUp: true,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    bool isDark, {
    required String title,
    required String value,
    required IconData icon,
    String? trend,
    bool trendUp = true,
  }) {
    final cardColor = isDark ? const Color(0xFF201D12).withOpacity(0.5) : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
              if (trend != null)
                Row(
                  children: [
                    Icon(
                      trendUp ? Icons.trending_up : Icons.trending_down,
                      color: trendUp ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trend,
                      style: TextStyle(
                        color: trendUp ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                )
              else
                const Text('—', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDark
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.6)
                      : Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection(BuildContext context, bool isDark, AppState appState) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 800;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: isWide ? 1 : 0,
              child: _buildChartPlaceholder(
                context,
                isDark,
                title: 'Domain Performance',
                subtitle: 'Active participation per sector',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: appState.domainStats.map((stat) {
                    final isHighest = stat.domain == appState.domainStats.reduce((a, b) => a.memberCount > b.memberCount ? a : b).domain;
                    // Max height should be around 1.0 for the highest bar
                    final maxMembers = appState.domainStats.isEmpty ? 1 : appState.domainStats.map((s) => s.memberCount).reduce((a, b) => a > b ? a : b);
                    final fraction = stat.memberCount / maxMembers;
                    
                    return _buildBar(context, stat.domain.toUpperCase(), fraction.clamp(0.2, 1.0), isPrimary: isHighest);
                  }).toList(),
                ),
              ),
            ),
            if (isWide) const SizedBox(width: 16) else const SizedBox(height: 16),
            Expanded(
              flex: isWide ? 1 : 0,
              child: _buildChartPlaceholder(
                context,
                isDark,
                title: 'Attendance Statistics',
                subtitle: 'Weekly tracking analysis',
                child: AttendanceTrendChart(appState: appState),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBar(BuildContext context, String label, double heightFraction, {bool isPrimary = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 150 * heightFraction,
          decoration: BoxDecoration(
            color: isPrimary
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.primary.withOpacity(0.2),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildChartPlaceholder(
    BuildContext context,
    bool isDark, {
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    final cardColor = isDark ? const Color(0xFF201D12).withOpacity(0.5) : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);

    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.6)
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              Icon(Icons.more_horiz, color: Colors.grey[500]),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildRecentActivityTable(BuildContext context, bool isDark, AppState appState) {
    final cardColor = isDark ? const Color(0xFF201D12).withOpacity(0.5) : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);
    final headerColor = isDark ? Theme.of(context).colorScheme.primary.withOpacity(0.05) : Colors.grey[50]!;

    final sortedMembers = List<Member>.from(appState.members);
    sortedMembers.sort((a, b) => (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000)));
    final recentMembers = sortedMembers.take(3).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        
        return Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Member Updates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/activity-log');
                      },
                      child: Text(
                        'View All',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                Divider(height: 1, color: borderColor),
                Container(
                  color: headerColor,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(flex: 2, child: _buildTableHeader(context, isDark, 'Member Name')),
                      Expanded(flex: 2, child: _buildTableHeader(context, isDark, 'Domain')),
                      Expanded(flex: 2, child: _buildTableHeader(context, isDark, 'Role')),
                      Expanded(flex: 1, child: _buildTableHeader(context, isDark, 'Status')),
                      Expanded(flex: 1, child: _buildTableHeader(context, isDark, 'Last Sync')),
                    ],
                  ),
                ),
              ],
              Divider(height: 1, color: borderColor),
              ...recentMembers.map((member) {
                return Column(
                  children: [
                    if (isMobile)
                      _buildMobileActivityCard(context, isDark, member, borderColor)
                    else
                      _buildTableRow(
                        context,
                        isDark,
                        name: member.name,
                        domain: member.domain,
                        role: member.roleString,
                        status: member.statusString,
                        statusColor: member.statusColor,
                        date: 'Today',
                      ),
                    Divider(height: 1, color: borderColor),
                  ],
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableHeader(BuildContext context, bool isDark, String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        color: isDark
            ? Theme.of(context).colorScheme.primary.withOpacity(0.6)
            : Colors.grey[600],
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildTableRow(
    BuildContext context,
    bool isDark, {
    required String name,
    required String domain,
    required String role,
    required String status,
    required Color statusColor,
    required String date,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                        : Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    size: 16,
                    color: isDark ? Theme.of(context).colorScheme.primary : Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 8),
                Text(name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(domain, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Text(role, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileActivityCard(BuildContext context, bool isDark, Member member, Color borderColor) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                      : Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person,
                  size: 16,
                  color: isDark ? Theme.of(context).colorScheme.primary : Colors.grey[600],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(member.roleString, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: member.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  member.statusString,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: member.statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                member.domain,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Today', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class AttendanceTrendChart extends StatelessWidget {
  final AppState appState;

  const AttendanceTrendChart({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    if (appState.members.isEmpty) {
      return const Center(child: Text('No attendance data available'));
    }

    // Prepare distribution data (e.g., 0-25%, 26-50%, 51-75%, 76-100%)
    final distribution = [0, 0, 0, 0];
    for (var m in appState.members) {
      if (m.attendance <= 25) distribution[0]++;
      else if (m.attendance <= 50) distribution[1]++;
      else if (m.attendance <= 75) distribution[2]++;
      else distribution[3]++;
    }

    return CustomPaint(
      size: Size.infinite,
      painter: AttendanceChartPainter(
        data: distribution,
        color: Theme.of(context).colorScheme.primary,
        isDark: Theme.of(context).brightness == Brightness.dark,
      ),
    );
  }
}

class AttendanceChartPainter extends CustomPainter {
  final List<int> data;
  final Color color;
  final bool isDark;

  AttendanceChartPainter({required this.data, required this.color, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final highestPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final maxVal = data.reduce((a, b) => a > b ? a : b).toDouble();
    if (maxVal == 0) return;

    final spacing = size.width / (data.length * 2 + 1);
    final barWidth = spacing;
    
    for (int i = 0; i < data.length; i++) {
      final val = data[i];
      final barHeight = (val / maxVal) * size.height * 0.8;
      
      final rect = Rect.fromLTWH(
        spacing + (i * 2 * spacing),
        size.height - barHeight,
        barWidth,
        barHeight,
      );

      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rrect, val == maxVal ? highestPaint : paint);

      // Labels
      final textPainter = TextPainter(
        text: TextSpan(
          text: ['0-25', '26-50', '51-75', '76+'][i],
          style: const TextStyle(color: Colors.grey, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          spacing + (i * 2 * spacing) + (barWidth / 2) - (textPainter.width / 2),
          size.height + 4,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
