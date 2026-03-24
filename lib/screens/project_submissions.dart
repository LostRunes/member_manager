import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/project.dart';
import '../models/member.dart';

class ProjectSubmissions extends StatelessWidget {
  const ProjectSubmissions({super.key});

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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TechClub Central',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  'Admin Portal',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            color: Colors.grey,
            onPressed: () {
              showSearch(
                context: context,
                delegate: ProjectSearchDelegate(appState),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            color: Colors.grey,
            onPressed: () {
              Navigator.pushNamed(context, '/notifications');
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 16, left: 4),
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
              ),
            ),
            child: const Icon(Icons.person, size: 20, color: Colors.grey),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderStats(context, isDark, appState),
              const SizedBox(height: 24),
              _buildFilterTabs(context, appState),
              const SizedBox(height: 24),
              _buildSubmissionsTable(context, isDark, appState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderStats(BuildContext context, bool isDark, AppState appState) {
    final total = appState.projects.length;
    final active = appState.projects.where((p) => p.status == ProjectStatus.onTrack).length;
    final pending = appState.projects.where((p) => p.status == ProjectStatus.reviewing).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Project Submissions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text(
          'Review and update progress for the current club cycle.',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = constraints.maxWidth > 500 ? 3 : 2;
            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.0,
              children: [
                _buildStatBox(context, isDark, 'Total Projects', total.toString(), Theme.of(context).colorScheme.primary),
                _buildStatBox(context, isDark, 'Active', active.toString(), Colors.green),
                _buildStatBox(context, isDark, 'Pending', pending.toString(), Colors.orange),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatBox(BuildContext context, bool isDark, String title, String value, Color valueColor) {
    final bgColor = isDark
        ? const Color(0xFF201D12).withOpacity(0.4)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
        : Colors.grey.withOpacity(0.2);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: valueColor),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(BuildContext context, AppState appState) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          _buildTab(context, 'All Projects', appState.selectedProjectStatusFilter == 'All', () => appState.setProjectStatusFilter('All')),
          const SizedBox(width: 24),
          _buildTab(context, 'Active', appState.selectedProjectStatusFilter == 'Active', () => appState.setProjectStatusFilter('Active')),
          const SizedBox(width: 24),
          _buildTab(context, 'Pending', appState.selectedProjectStatusFilter == 'Pending', () => appState.setProjectStatusFilter('Pending')),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, String text, bool isActive, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isActive ? Theme.of(context).colorScheme.primary : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmissionsTable(BuildContext context, bool isDark, AppState appState) {
    final bgColor = isDark
        ? const Color(0xFF201D12).withOpacity(0.2)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
        : Colors.grey.withOpacity(0.2);

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 700;

        final filteredProjects = appState.projects.where((project) {
          final matchesStatus = appState.selectedProjectStatusFilter == 'All' ||
              (appState.selectedProjectStatusFilter == 'Active' && project.status == ProjectStatus.onTrack) ||
              (appState.selectedProjectStatusFilter == 'Pending' && project.status == ProjectStatus.reviewing);
          return matchesStatus;
        }).toList();

        if (!isWide) {
          // Mobile View
          return Column(
            children: filteredProjects.map((project) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMobileCard(context, isDark, project, appState),
              );
            }).toList(),
          );
        }

        // Desktop View
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? Theme.of(context).colorScheme.primary.withOpacity(0.05) : Colors.grey.shade50,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: const Row(
                  children: [
                    Expanded(flex: 3, child: Text("PROJECT NAME", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1))),
                    Expanded(flex: 2, child: Text("DOMAIN", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1))),
                    Expanded(flex: 2, child: Text("ASSIGNEES", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1))),
                    Expanded(flex: 2, child: Text("STATUS", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1))),
                    Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text("ACTIVE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)))),
                  ],
                ),
              ),
              Divider(height: 1, color: borderColor),
              ...filteredProjects.map((project) {
                return Column(
                  children: [
                    _buildTableRow(context, isDark, project, appState),
                    if (project != filteredProjects.last) Divider(height: 1, color: borderColor),
                  ],
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableRow(BuildContext context, bool isDark, Project project, AppState appState) {
    final isActive = project.status == ProjectStatus.onTrack;
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.description_outlined, size: 16, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(project.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(project.domain.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 2,
            child: Text('${project.assigneeIds.length} Members', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green : Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isActive ? 'Active' : 'Pending',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isActive ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: Switch(
                value: isActive,
                onChanged: (val) {
                  appState.updateProjectStatus(
                    project.id, 
                    val ? ProjectStatus.onTrack : ProjectStatus.reviewing
                  );
                },
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileCard(BuildContext context, bool isDark, Project project, AppState appState) {
    final bgColor = isDark
        ? const Color(0xFF201D12).withOpacity(0.2)
        : Colors.white;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
        : Colors.grey.withOpacity(0.2);
    final isActive = project.status == ProjectStatus.onTrack;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.description_outlined, size: 20, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(project.domain, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive ? Colors.green : Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isActive ? 'Active' : 'Pending',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isActive ? Colors.green : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Switch(
            value: isActive,
            onChanged: (val) {
              appState.updateProjectStatus(
                project.id, 
                val ? ProjectStatus.onTrack : ProjectStatus.reviewing
              );
            },
            activeColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
class ProjectSearchDelegate extends SearchDelegate {
  final AppState appState;

  ProjectSearchDelegate(this.appState);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final filtered = appState.projects.where((p) {
      return p.name.toLowerCase().contains(query.toLowerCase()) ||
          p.domain.toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('No projects found.'));
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final project = filtered[index];
        return ListTile(
          title: Text(project.name),
          subtitle: Text(project.domain),
          onTap: () {
            close(context, null);
          },
        );
      },
    );
  }
  Widget _buildAssigneeStack(BuildContext context, List<String> assigneeIds, AppState appState) {
    if (assigneeIds.isEmpty) return const Text('No Assignees', style: TextStyle(fontSize: 11, color: Colors.grey));

    final displayedIds = assigneeIds.take(3).toList();
    final hasMore = assigneeIds.length > 3;

    return Row(
      children: [
        SizedBox(
          width: 60,
          height: 30,
          child: Stack(
            children: [
              for (int i = 0; i < displayedIds.length; i++)
                Positioned(
                  left: i * 15.0,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                      child: Text(
                        appState.members.where((m) => m.id == displayedIds[i]).firstOrNull?.name.substring(0, 1) ?? '?',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (hasMore)
          Text(
            '+${assigneeIds.length - 3}',
            style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}
