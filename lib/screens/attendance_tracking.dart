import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/meeting.dart';

class AttendanceTracking extends StatefulWidget {
  const AttendanceTracking({super.key});

  @override
  State<AttendanceTracking> createState() => _AttendanceTrackingState();
}

class _AttendanceTrackingState extends State<AttendanceTracking> {
  String? _selectedMeetingId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialAttendance();
    });
  }

  void _fetchInitialAttendance() {
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.meetings.isNotEmpty) {
      final id = _selectedMeetingId ?? appState.meetings.first.id;
      appState.fetchMeetingAttendance(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Default to first meeting if none selected and data is available
    if (_selectedMeetingId == null && appState.meetings.isNotEmpty) {
      _selectedMeetingId = appState.meetings.first.id;
    }

    Meeting? selectedMeeting;
    if (appState.meetings.isNotEmpty) {
      final index = appState.meetings.indexWhere((m) => m.id == _selectedMeetingId);
      if (index != -1) {
        selectedMeeting = appState.meetings[index];
      } else {
        selectedMeeting = appState.meetings.first;
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Attendance Tracking',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month, color: Theme.of(context).colorScheme.primary),
            onPressed: () {
              appState.setTabIndex(4);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: appState.meetings.isEmpty
            ? _buildNoMeetingsState()
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMeetingSelection(isDark, appState),
                          const SizedBox(height: 16),
                          _buildStatsSummary(appState, selectedMeeting),
                          const SizedBox(height: 24),
                          _buildTeamMembersList(isDark, appState, selectedMeeting),
                        ],
                      ),
                    ),
                  ),
                  _buildStickyFooter(isDark, appState, selectedMeeting),
                ],
              ),
      ),
    );
  }

  Widget _buildNoMeetingsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_note, size: 64, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text('No meetings available to track.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMeetingSelection(bool isDark, AppState appState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Session',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            'ACTIVE MEETING',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : Theme.of(context).colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedMeetingId,
                isExpanded: true,
                icon: Icon(Icons.expand_more, color: Theme.of(context).colorScheme.primary),
                dropdownColor: Theme.of(context).colorScheme.surface,
                items: appState.meetings.map((meeting) {
                  return DropdownMenuItem(
                    value: meeting.id,
                    child: Text(meeting.title),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedMeetingId = value;
                    });
                    appState.fetchMeetingAttendance(value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'DOMAIN FILTER',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : Theme.of(context).colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: appState.attendanceDomainFilter,
                isExpanded: true,
                icon: Icon(Icons.filter_list, color: Theme.of(context).colorScheme.primary),
                dropdownColor: Theme.of(context).colorScheme.surface,
                items: ['All Domains', ...appState.domainStats.map((s) => s.domain)].map((domain) {
                  return DropdownMenuItem(
                    value: domain,
                    child: Text(domain),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    appState.setAttendanceDomainFilter(value);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary(AppState appState, Meeting? selectedMeeting) {
    final total = appState.members.length;
    final attendanceMap = selectedMeeting != null ? appState.getAttendanceForMeeting(selectedMeeting.id) : {};
    final present = attendanceMap.values.where((v) => v).length;
    final absent = total - present;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatBox(
              title: 'Total Team',
              value: total.toString(),
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatBox(
              title: 'Present',
              value: present.toString(),
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatBox(
              title: 'Absent',
              value: absent.toString(),
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({required String title, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMembersList(bool isDark, AppState appState, Meeting? selectedMeeting) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Team Members',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => appState.setAttendanceSortBy(value),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'Name (A-Z)', child: Text('Name (A-Z)')),
                  const PopupMenuItem(value: 'Name (Z-A)', child: Text('Name (Z-A)')),
                  const PopupMenuItem(value: 'Role', child: Text('Role')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Sort: ${appState.attendanceSortBy}',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.sort, size: 14, color: Theme.of(context).colorScheme.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (selectedMeeting == null) return;
                    final memberIds = appState.attendanceFilteredMembers.map((m) => m.id).toList();
                    appState.markAllAttendance(selectedMeeting.id, memberIds, true);
                  },
                  icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                  label: const Text('Mark All Present', style: TextStyle(fontSize: 12, color: Colors.green)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Colors.green),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (selectedMeeting == null) return;
                    final memberIds = appState.attendanceFilteredMembers.map((m) => m.id).toList();
                    appState.markAllAttendance(selectedMeeting.id, memberIds, false);
                  },
                  icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                  label: const Text('Mark All Absent', style: TextStyle(fontSize: 12, color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: appState.attendanceFilteredMembers.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final member = appState.attendanceFilteredMembers[index];
              final attendanceMap = selectedMeeting != null ? appState.getAttendanceForMeeting(selectedMeeting.id) : {};
              final isPresent = attendanceMap[member.id.toString()] == true;
              
              return _buildMemberRow(
                isDark,
                initials: member.name.substring(0, 1).toUpperCase(),
                name: member.name,
                role: member.roleString,
                isPresent: isPresent,
                onStatusChanged: () {
                  if (selectedMeeting != null) {
                    appState.toggleMeetingAttendance(selectedMeeting.id, member.id);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMemberRow(
    bool isDark, {
    required String initials,
    required String name,
    required String role,
    required bool isPresent,
    required VoidCallback onStatusChanged,
  }) {
    final bgColor = isDark
        ? Colors.white.withOpacity(0.05)
        : Theme.of(context).colorScheme.primary.withOpacity(0.05);
    final borderColor = Theme.of(context).colorScheme.primary.withOpacity(0.05);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: !isPresent
                  ? Colors.grey.withOpacity(0.2)
                  : Theme.of(context).colorScheme.primary.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: !isPresent
                    ? Colors.grey.withOpacity(0.3)
                    : Theme.of(context).colorScheme.primary.withOpacity(0.3),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: !isPresent ? Colors.grey : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: !isPresent ? Colors.grey : null,
                  ),
                ),
                Text(
                  role,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                _buildToggleButton(
                  text: 'Present',
                  isActive: isPresent,
                  activeBgColor: Colors.green,
                  activeTextColor: Colors.white,
                  onTap: onStatusChanged,
                ),
                const SizedBox(width: 4),
                _buildToggleButton(
                  text: 'Absent',
                  isActive: !isPresent,
                  activeBgColor: Colors.red,
                  activeTextColor: Colors.white,
                  onTap: onStatusChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required String text,
    required bool isActive,
    required Color activeBgColor,
    required Color activeTextColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? activeBgColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isActive ? activeTextColor : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildStickyFooter(bool isDark, AppState appState, Meeting? selectedMeeting) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            if (selectedMeeting == null) return;
            final attendanceMap = appState.getAttendanceForMeeting(selectedMeeting.id);
            final present = attendanceMap.values.where((v) => v).length;
            final total = appState.members.length;
            
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Submit Attendance'),
                content: Text('Session: ${selectedMeeting.title}\n\nPresent: $present\nAbsent: ${total - present}\nTotal: $total\n\nAre you sure you want to finalize this attendance report?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Attendance report finalized and saved!')),
                      );
                    },
                    child: const Text('Finalize'),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: const Color(0xFF201D12),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Submit Attendance Report',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
