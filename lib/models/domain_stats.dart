class DomainStats {
  final String domain;
  final int memberCount;
  final double avgAttendance;
  final int activeProjects;

  DomainStats({
    required this.domain,
    required this.memberCount,
    required this.avgAttendance,
    required this.activeProjects,
  });

  factory DomainStats.fromJson(Map<String, dynamic> json) {
    return DomainStats(
      domain: json['domain'] as String,
      memberCount: json['member_count'] as int,
      avgAttendance: (json['avg_attendance'] as num).toDouble(),
      activeProjects: json['active_projects'] as int? ?? 0,
    );
  }
}
