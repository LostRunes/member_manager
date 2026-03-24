class Meeting {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String location;
  final bool isVirtual;

  Meeting({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.location,
    this.isVirtual = false,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Untitled Meeting',
      description: json['description'] as String? ?? '',
      dateTime: json['date_time'] != null ? DateTime.parse(json['date_time'] as String) : DateTime.now(),
      location: json['location'] as String? ?? 'No Location',
      isVirtual: json['is_virtual'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date_time': dateTime.toIso8601String(),
      'location': location,
      'is_virtual': isVirtual,
    };
  }

  Meeting copyWith({
    String? title,
    String? description,
    DateTime? dateTime,
    String? location,
    bool? isVirtual,
  }) {
    return Meeting(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      isVirtual: isVirtual ?? this.isVirtual,
    );
  }
}
