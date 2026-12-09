enum TicketCategory {
  hardware,
  software,
  network;

  String get code => name;

  static TicketCategory fromCode(String? value) {
    switch (value?.toLowerCase()) {
      case 'hardware':
        return TicketCategory.hardware;
      case 'software':
        return TicketCategory.software;
      case 'network':
        return TicketCategory.network;
      default:
        return TicketCategory.hardware;
    }
  }
}

enum TicketStatus {
  open,
  inProgress,
  resolved;

  String get code {
    switch (this) {
      case TicketStatus.open:
        return 'open';
      case TicketStatus.inProgress:
        return 'in_progress';
      case TicketStatus.resolved:
        return 'resolved';
    }
  }

  static TicketStatus fromCode(String? value) {
    switch (value?.toLowerCase()) {
      case 'open':
        return TicketStatus.open;
      case 'in_progress':
      case 'inprogress':
        return TicketStatus.inProgress;
      case 'resolved':
        return TicketStatus.resolved;
      default:
        return TicketStatus.open;
    }
  }
}

class Ticket {
  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.buildingName,
    required this.latitude,
    required this.longitude,
    required this.reporterNim,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final TicketCategory category;
  final TicketStatus status;
  final String buildingName;
  final double? latitude;
  final double? longitude;
  final String reporterNim;
  final DateTime createdAt;

  bool get hasCoordinates => latitude != null && longitude != null;

  String get formattedCoordinates {
    if (!hasCoordinates) return '-';
    return '${latitude!.toStringAsFixed(6)}, ${longitude!.toStringAsFixed(6)}';
  }

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    TicketCategory? category,
    TicketStatus? status,
    String? buildingName,
    double? latitude,
    double? longitude,
    String? reporterNim,
    DateTime? createdAt,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      buildingName: buildingName ?? this.buildingName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      reporterNim: reporterNim ?? this.reporterNim,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.code,
      'status': status.code,
      'buildingName': buildingName,
      'latitude': latitude,
      'longitude': longitude,
      'reporterNim': reporterNim,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: TicketCategory.fromCode(json['category']?.toString()),
      status: TicketStatus.fromCode(json['status']?.toString()),
      buildingName: (json['buildingName'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      reporterNim: (json['reporterNim'] ?? '20240801111').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
