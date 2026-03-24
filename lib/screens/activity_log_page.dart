import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class ActivityLogPage extends StatelessWidget {
  const ActivityLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Detailed Activity Log'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: appState.activityFeed.isEmpty
          ? const Center(child: Text('No recent activities found.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.activityFeed.length,
              itemBuilder: (context, index) {
                final activity = appState.activityFeed[index];
                final time = activity['time'] as DateTime;
                final dateStr = '${time.day}/${time.month}/${time.year}';
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: isDark ? const Color(0xFF201D12).withOpacity(0.5) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isDark
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (activity['color'] as Color).withOpacity(0.1),
                      child: Icon(activity['icon'] as IconData, color: activity['color'] as Color),
                    ),
                    title: Text(
                      activity['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      activity['subtitle'] as String,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      dateStr,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
