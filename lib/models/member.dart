import 'package:flutter/material.dart';

enum MemberRole {
  leadDev,
  researcher,
  architect,
  frontendDev,
  backendDev,
  uiDesigner,
}

enum ProjectStatus {
  onTrack,
  reviewing,
  delayed,
  completed,
}

class Member {
  final String id;
  final String name;
  final String email;
  final String domain;
  final Color domainColor;
  final MemberRole role;
  final int attendance;
  final ProjectStatus projectStatus;
  final DateTime? createdAt;
  final String? profileImageUrl;

  Member({
    required this.id,
    required this.name,
    required this.email,
    required this.domain,
    required this.domainColor,
    required this.role,
    required this.attendance,
    required this.projectStatus,
    this.createdAt,
    this.profileImageUrl,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Unknown',
      email: json['email'] as String? ?? '',
      domain: json['domain'] as String? ?? 'Frontend',
      domainColor: Color(json['domain_color'] != null ? (json['domain_color'] as int) : 0xFFFFFFFF),
      role: _parseRole(json['role']),
      attendance: (json['attendance'] as num?)?.toInt() ?? 0,
      projectStatus: _parseStatus(json['project_status']),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }

  static MemberRole _parseRole(dynamic role) {
    try {
      return MemberRole.values.firstWhere((e) => e.name == role?.toString());
    } catch (_) {
      return MemberRole.researcher; // Default
    }
  }

  static ProjectStatus _parseStatus(dynamic status) {
    try {
      return ProjectStatus.values.firstWhere((e) => e.name == status?.toString());
    } catch (_) {
      return ProjectStatus.onTrack; // Default
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'domain': domain,
      'domain_color': domainColor.value,
      'role': role.name,
      'attendance': attendance,
      'project_status': projectStatus.name,
      'created_at': createdAt?.toIso8601String(),
      'profile_image_url': profileImageUrl,
    };
  }

  String get roleString {
    switch (role) {
      case MemberRole.leadDev: return 'Lead Dev';
      case MemberRole.researcher: return 'Researcher';
      case MemberRole.architect: return 'Architect';
      case MemberRole.frontendDev: return 'Frontend Dev';
      case MemberRole.backendDev: return 'Backend Dev';
      case MemberRole.uiDesigner: return 'UI Designer';
    }
  }

  Color get statusColor {
    switch (projectStatus) {
      case ProjectStatus.onTrack: return Colors.green;
      case ProjectStatus.reviewing: return Colors.orange;
      case ProjectStatus.delayed: return Colors.red;
      case ProjectStatus.completed: return Colors.blue;
    }
  }

  String get statusString {
    switch (projectStatus) {
      case ProjectStatus.onTrack: return 'On Track';
      case ProjectStatus.reviewing: return 'Reviewing';
      case ProjectStatus.delayed: return 'Delayed';
      case ProjectStatus.completed: return 'Completed';
    }
  }
}
