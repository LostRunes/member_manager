import 'member.dart';

class Project {
  final String id;
  final String name;
  final String domain;
  final String description;
  final List<String> assigneeIds;
  final ProjectStatus status;
  final double progress;
  final DateTime deadline;

  Project({
    required this.id,
    required this.name,
    required this.domain,
    required this.description,
    required this.assigneeIds,
    required this.status,
    required this.progress,
    required this.deadline,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      name: json['name'] as String,
      domain: json['domain'] as String,
      description: json['description'] as String,
      assigneeIds: List<String>.from(json['assignee_ids'] as List),
      status: ProjectStatus.values.firstWhere((e) => e.name == json['status']),
      progress: (json['progress'] as num).toDouble(),
      deadline: DateTime.parse(json['deadline'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'domain': domain,
      'description': description,
      'assignee_ids': assigneeIds,
      'status': status.name,
      'progress': progress,
      'deadline': deadline.toIso8601String(),
    };
  }

  Project copyWith({
    String? name,
    String? domain,
    String? description,
    List<String>? assigneeIds,
    ProjectStatus? status,
    double? progress,
    DateTime? deadline,
  }) {
    return Project(
      id: id,
      name: name ?? this.name,
      domain: domain ?? this.domain,
      description: description ?? this.description,
      assigneeIds: assigneeIds ?? this.assigneeIds,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      deadline: deadline ?? this.deadline,
    );
  }
}
