import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/meeting.dart';

class HomepageDomains extends StatelessWidget {
  const HomepageDomains({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final stats = appState.domainStats;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.terminal,
                color: Color(0xFF201D12),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'TechClub',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, appState),
              const SizedBox(height: 32),
              if (stats.isEmpty)
                const Center(child: Text("No domains found."))
              else
                _buildDomainGrid(context, isDark, stats),
              const SizedBox(height: 32),
              _buildUpcomingMeetings(context, isDark, appState.meetings, appState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppState appState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'System Overview',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Welcome back, manager. Here is what's happening today.",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: () {
            print('New Session button pressed - switching to tab 4');
            appState.setTabIndex(4);
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('New Session', style: TextStyle(fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: const Color(0xFF201D12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDomainGrid(BuildContext context, bool isDark, List<dynamic> stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.grid_view, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            const Text('Active Domains', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: stats.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final stat = stats[index];
                return _buildDomainCard(
                  context,
                  isDark,
                  stat.domain,
                  '${stat.memberCount} Members',
                  stat.avgAttendance,
                  stat.activeProjects,
                  _getIconForDomain(stat.domain),
                );
              },
            );
          },
        ),
      ],
    );
  }

  IconData _getIconForDomain(String domain) {
    switch (domain.toLowerCase()) {
      case 'web dev':
      case 'fullstack':
        return Icons.code;
      case 'ai/ml':
      case 'data science':
        return Icons.psychology;
      case 'java':
      case 'backend':
        return Icons.coffee;
      case 'ui/ux':
      case 'design':
        return Icons.draw;
      case 'mobile':
      case 'app dev':
        return Icons.app_shortcut;
      case 'devops':
      case 'cloud':
        return Icons.cloud;
      default:
        return Icons.terminal;
    }
  }

  Widget _buildDomainCard(
    BuildContext context,
    bool isDark,
    String title,
    String subtitle,
    double avgAttendance,
    int activeProjects,
    IconData icon,
  ) {
    final bgColor = isDark ? Theme.of(context).colorScheme.primary.withOpacity(0.05) : Colors.white;
    final borderColor = isDark ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Colors.grey.withOpacity(0.2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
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
              if (activeProjects > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$activeProjects Projects',
                    style: const TextStyle(color: Colors.green, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 10)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 10, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 4),
              Text(
                '${avgAttendance.toStringAsFixed(1)}% Att.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingMeetings(BuildContext context, bool isDark, List<Meeting> meetings, AppState appState) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.event, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                const Text('Upcoming Meetings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            InkWell(
              onTap: () {
                print('View Calendar button pressed - switching to tab 4');
                appState.setTabIndex(4);
              },
              child: Text(
                'View Calendar',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (meetings.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('No upcoming meetings scheduled.', style: TextStyle(color: Colors.grey))),
          )
        else
          ...meetings.take(3).map((meeting) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMeetingItem(context, isDark, meeting, appState),
              )),
      ],
    );
  }

  Widget _buildMeetingItem(BuildContext context, bool isDark, Meeting meeting, AppState appState) {
    final bgColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);

    final dateFormat = DateFormat('MMM');
    final dayFormat = DateFormat('dd');
    final timeFormat = DateFormat('h:mm a');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dateFormat.format(meeting.dateTime).toUpperCase(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
                Text(
                  dayFormat.format(meeting.dateTime),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meeting.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        meeting.isVirtual ? 'VIRTUAL' : 'OFFLINE',
                        style: const TextStyle(
                          color: Color(0xFF201D12),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.schedule, size: 12, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(timeFormat.format(meeting.dateTime), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Attendees', style: TextStyle(fontSize: 10, color: Colors.grey)),
              Text('${appState.getAttendanceForMeeting(meeting.id).values.where((v) => v).length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () {
              _showMeetingDetails(context, meeting, appState);
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
  void _showMeetingDetails(BuildContext context, Meeting meeting, AppState appState) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meeting Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(meeting.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(meeting.description, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.location_on, color: Theme.of(context).colorScheme.primary, size: 16),
                const SizedBox(width: 8),
                Text(meeting.location, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.people, color: Theme.of(context).colorScheme.primary, size: 16),
                const SizedBox(width: 8),
                Text('${appState.getAttendanceForMeeting(meeting.id).values.where((v) => v).length} Attendees'),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
