import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/member.dart';

class MemberManagement extends StatelessWidget {
  const MemberManagement({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appState = Provider.of<AppState>(context);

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
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.terminal,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                  fontFamily: 'Inter',
                ),
                children: [
                  const TextSpan(text: 'Tech Club '),
                  TextSpan(
                    text: 'Ops',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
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
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: Container(
              margin: const EdgeInsets.only(right: 16, left: 8),
              height: 32,
              width: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'JD',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsGrid(context, isDark, appState),
              const SizedBox(height: 24),
              _buildManagementHeader(context),
              const SizedBox(height: 16),
              _buildFiltersAndSearch(context, isDark, appState),
              const SizedBox(height: 24),
              _buildMembersList(context, isDark, appState),
              const SizedBox(height: 16),
              _buildPagination(context, isDark, appState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, bool isDark, AppState appState) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.5,
          children: [
            _buildStatCard(
              context,
              isDark,
              title: 'Total Members',
              value: appState.totalMembers.toString(),
              icon: Icons.group,
              subtitle: '+4 this month',
              subtitleIcon: Icons.trending_up,
              subtitleColor: Colors.green,
            ),
            _buildStatCard(
              context,
              isDark,
              title: 'Active Projects',
              value: appState.activeProjects.toString(),
              icon: Icons.account_tree,
              subtitle: 'On Track',
            ),
            _buildStatCard(
              context,
              isDark,
              title: 'Avg. Attendance',
              value: '${appState.avgAttendance.toStringAsFixed(1)}%',
              icon: Icons.event_available,
              subtitle: 'Target 90%',
              subtitleIcon: Icons.check_circle,
              subtitleColor: Colors.green,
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
    required String subtitle,
    IconData? subtitleIcon,
    Color? subtitleColor,
  }) {
    final bgColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);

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
              blurRadius: 4,
              offset: const Offset(0, 2),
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
              Text(
                title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (subtitleIcon != null) ...[
                Icon(subtitleIcon, color: subtitleColor ?? Colors.grey, size: 12),
                const SizedBox(width: 4),
              ],
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: subtitleColor ?? Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManagementHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 500;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: isWide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Member Directory', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  'Manage roles, domains and project assignments',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
            if (!isWide) const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showAddMemberDialog(context, Provider.of<AppState>(context, listen: false)),
              icon: const Icon(Icons.person_add, size: 18),
              label: const Text('Add Member'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: const Color(0xFF201D12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFiltersAndSearch(BuildContext context, bool isDark, AppState appState) {
    final bgColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
        : Colors.grey.withOpacity(0.2);

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 600;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(
              flex: isWide ? 1 : 0,
              child: TextField(
                onChanged: (value) => appState.setSearchQuery(value),
                decoration: InputDecoration(
                  hintText: 'Search by name, domain, or role...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: bgColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),
            ),
            if (isWide) const SizedBox(width: 16) else const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: appState.selectedDomain,
                        isExpanded: true,
                        dropdownColor: Theme.of(context).colorScheme.surface,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        items: const [
                          DropdownMenuItem(value: 'All Domains', child: Text('All Domains')),
                          DropdownMenuItem(value: 'Frontend', child: Text('Frontend')),
                          DropdownMenuItem(value: 'Backend', child: Text('Backend')),
                          DropdownMenuItem(value: 'AI/ML', child: Text('AI/ML')),
                          DropdownMenuItem(value: 'UI/UX', child: Text('UI/UX')),
                          DropdownMenuItem(value: 'Entrepreneurship', child: Text('Entrepreneurship')),
                        ],
                        onChanged: (v) {
                          if (v != null) appState.setSelectedDomain(v);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: appState.selectedStatus,
                        isExpanded: true,
                        dropdownColor: Theme.of(context).colorScheme.surface,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        items: const [
                          DropdownMenuItem(value: 'Status', child: Text('Status')),
                          DropdownMenuItem(value: 'Active', child: Text('Active')),
                          DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                        ],
                        onChanged: (v) {
                          if (v != null) appState.setSelectedStatus(v);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMembersList(BuildContext context, bool isDark, AppState appState) {
    final bgColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);

    final members = appState.filteredMembers;

    if (members.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const Text('No members found matching your criteria.', style: TextStyle(color: Colors.grey)),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: members.length,
        separatorBuilder: (context, index) => Divider(height: 1, color: borderColor),
        itemBuilder: (context, index) {
          final member = members[index];
            return _buildMemberRow(
              context,
              isDark,
              member: member,
              borderColor: borderColor,
              onDelete: () => appState.deleteMember(member.id),
              appState: appState,
            );
        },
      ),
    );
  }

  Widget _buildMemberRow(
    BuildContext context,
    bool isDark, {
    required Member member,
    required Color borderColor,
    required VoidCallback onDelete,
    required AppState appState,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 800;
          
          if (isWide) {
            return Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.grey[300],
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(member.email, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: member.domainColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        member.domain.toUpperCase(),
                        style: TextStyle(color: member.domainColor, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                Expanded(flex: 2, child: Text(member.roleString, style: const TextStyle(fontSize: 13))),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: member.attendance / 100,
                          backgroundColor: isDark ? Theme.of(context).colorScheme.primary.withOpacity(0.2) : Colors.grey[200],
                          color: Theme.of(context).colorScheme.primary,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${member.attendance}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: member.statusColor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(member.statusString, style: TextStyle(color: member.statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_note),
                      color: Colors.grey,
                      iconSize: 20,
                      onPressed: () => _showEditMemberDialog(context, appState, member),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.grey,
                      iconSize: 20,
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            );
          } else {
            // Mobile stacked card
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.grey[300],
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(member.email, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_note),
                          color: Colors.grey,
                          iconSize: 20,
                          onPressed: () => _showEditMemberDialog(context, appState, member),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.grey,
                          iconSize: 20,
                          onPressed: onDelete,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Domain', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: member.domainColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        member.domain.toUpperCase(),
                        style: TextStyle(color: member.domainColor, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Role', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text(member.roleString, style: const TextStyle(fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Project', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Row(
                      children: [
                        Container(width: 6, height: 6, decoration: BoxDecoration(color: member.statusColor, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text(member.statusString, style: TextStyle(color: member.statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Attendance', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: member.attendance / 100,
                        backgroundColor: isDark ? Theme.of(context).colorScheme.primary.withOpacity(0.2) : Colors.grey[200],
                        color: Theme.of(context).colorScheme.primary,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${member.attendance}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildPagination(BuildContext context, bool isDark, AppState appState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Showing ${appState.filteredMembers.length} of ${appState.totalMembers} entries', 
          style: const TextStyle(color: Colors.grey, fontSize: 12)
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left), 
              color: Colors.grey, 
              onPressed: () {
                // Local pagination logic could go here, but for now we just show a message that it's functioning locally
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Viewing first page of members.')),
                );
              },
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('1', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF201D12))),
            ),
            const SizedBox(width: 8),
            const Text('2', style: TextStyle(color: Colors.grey)),
            const SizedBox(width: 8),
            const Text('3', style: TextStyle(color: Colors.grey)),
            IconButton(
              icon: const Icon(Icons.chevron_right), 
              color: Colors.grey, 
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No more pages available.')),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
  void _showAddMemberDialog(BuildContext context, AppState appState) {
    _showMemberDialog(context, appState);
  }

  void _showEditMemberDialog(BuildContext context, AppState appState, Member member) {
    _showMemberDialog(context, appState, member: member);
  }

  void _showMemberDialog(BuildContext context, AppState appState, {Member? member}) {
    final nameController = TextEditingController(text: member?.name ?? '');
    final emailController = TextEditingController(text: member?.email ?? '');
    String domain = member?.domain ?? 'Frontend';
    String role = member?.roleString ?? 'Researcher';
    
    final List<String> availableDomains = ['Frontend', 'Backend', 'AI/ML', 'UI/UX', 'Entrepreneurship'];
    if (!availableDomains.contains(domain)) availableDomains.add(domain);
    
    final List<String> availableRoles = ['Lead Dev', 'Researcher', 'Architect', 'Frontend Dev', 'Backend Dev', 'UI Designer'];
    if (!availableRoles.contains(role)) availableRoles.add(role);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(member == null ? 'Add Member' : 'Edit Member'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
                DropdownButtonFormField<String>(
                  value: domain,
                  items: availableDomains.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (v) => setDialogState(() => domain = v!),
                  decoration: const InputDecoration(labelText: 'Domain'),
                ),
                DropdownButtonFormField<String>(
                  value: role,
                  items: availableRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setDialogState(() => role = v!),
                  decoration: const InputDecoration(labelText: 'Role'),
                ),
              ],
            ),
          ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && emailController.text.isNotEmpty) {
                final newMember = Member(
                  id: member?.id ?? 'temp_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameController.text,
                  email: emailController.text,
                  domain: domain,
                  domainColor: Colors.blue, // Default
                  role: MemberRole.values.firstWhere(
                    (e) => e.name.toLowerCase() == role.replaceAll(' ', '').toLowerCase(), 
                    orElse: () => MemberRole.researcher
                  ),
                  attendance: member?.attendance ?? 0,
                  projectStatus: member?.projectStatus ?? ProjectStatus.onTrack,
                );
                if (member == null) {
                  appState.addMember(newMember);
                } else {
                  appState.addMember(newMember); 
                }
                Navigator.pop(context);
              }
            },
            child: Text(member == null ? 'Add' : 'Update'),
          ),
        ],
      )),
    );
  }
}
