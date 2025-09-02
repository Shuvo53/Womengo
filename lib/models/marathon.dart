class Marathon {
  final String id;
  final String title;
  final String description;
  final String distance; // e.g., "5K", "10K", "21K", "42K"
  final DateTime date;
  final String location;
  final String organizerId;
  final String organizerName;
  final int maxParticipants;
  final int currentParticipants;
  final double registrationFee;
  final String category; // e.g., "Road", "Trail", "Charity", "Competitive"
  final String status; // "upcoming", "ongoing", "completed", "cancelled"
  final List<String> participants;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Marathon({
    required this.id,
    required this.title,
    required this.description,
    required this.distance,
    required this.date,
    required this.location,
    required this.organizerId,
    required this.organizerName,
    required this.maxParticipants,
    this.currentParticipants = 0,
    this.registrationFee = 0.0,
    required this.category,
    this.status = 'upcoming',
    this.participants = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'distance': distance,
      'date': date.toIso8601String(),
      'location': location,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'maxParticipants': maxParticipants,
      'currentParticipants': currentParticipants,
      'registrationFee': registrationFee,
      'category': category,
      'status': status,
      'participants': participants,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Marathon.fromMap(Map<String, dynamic> map) {
    return Marathon(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      distance: map['distance'] ?? '',
      date: DateTime.parse(map['date']),
      location: map['location'] ?? '',
      organizerId: map['organizerId'] ?? '',
      organizerName: map['organizerName'] ?? '',
      maxParticipants: map['maxParticipants'] ?? 0,
      currentParticipants: map['currentParticipants'] ?? 0,
      registrationFee: (map['registrationFee'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
      status: map['status'] ?? 'upcoming',
      participants: List<String>.from(map['participants'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  Marathon copyWith({
    String? id,
    String? title,
    String? description,
    String? distance,
    DateTime? date,
    String? location,
    String? organizerId,
    String? organizerName,
    int? maxParticipants,
    int? currentParticipants,
    double? registrationFee,
    String? category,
    String? status,
    List<String>? participants,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Marathon(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      distance: distance ?? this.distance,
      date: date ?? this.date,
      location: location ?? this.location,
      organizerId: organizerId ?? this.organizerId,
      organizerName: organizerName ?? this.organizerName,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      registrationFee: registrationFee ?? this.registrationFee,
      category: category ?? this.category,
      status: status ?? this.status,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

