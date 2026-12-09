import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ticket.dart';

class TicketApiService {
  TicketApiService({
    http.Client? client,
    this.baseUrl = 'https://jsonplaceholder.typicode.com',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const List<({String building, double lat, double lng})> _campusLocations = [
    (building: 'Lab Komputer 1, Gedung B', lat: -6.186486, lng: 106.790512),
    (building: 'Lab Jaringan, Gedung C Lt. 3', lat: -6.186910, lng: 106.791124),
    (building: 'Ruang Kuliah 304, Gedung A', lat: -6.186125, lng: 106.790198),
    (building: 'Perpustakaan Pusat Lt. 2', lat: -6.187204, lng: 106.790845),
    (building: 'Lab Rekayasa Perangkat Lunak', lat: -6.186740, lng: 106.791410),
    (building: 'Ruang Server & NOC Kampus', lat: -6.186330, lng: 106.790670),
  ];

  static const List<({String title, TicketCategory category, TicketStatus status})>
      _campusTemplates = [
    (
      title: 'Projector HDMI port not detected in Lab B1',
      category: TicketCategory.hardware,
      status: TicketStatus.open,
    ),
    (
      title: 'Campus Wi-Fi Eduroam drops every 10 minutes',
      category: TicketCategory.network,
      status: TicketStatus.inProgress,
    ),
    (
      title: 'Android Studio SDK license error on lab PCs',
      category: TicketCategory.software,
      status: TicketStatus.open,
    ),
    (
      title: 'Ethernet switch port 12 blinking amber',
      category: TicketCategory.network,
      status: TicketStatus.resolved,
    ),
    (
      title: 'Workstation PC-09 fails to boot past BIOS',
      category: TicketCategory.hardware,
      status: TicketStatus.inProgress,
    ),
    (
      title: 'Database client throws TLS handshake error',
      category: TicketCategory.software,
      status: TicketStatus.resolved,
    ),
  ];

  Future<List<Ticket>> fetchInitialTickets({
    String defaultNim = '20240801111',
  }) async {
    final uri = Uri.parse('$baseUrl/posts?_limit=6');
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('REST API returned status ${response.statusCode}');
    }

    final List<dynamic> rawList = jsonDecode(response.body) as List<dynamic>;
    final now = DateTime.now();

    return List<Ticket>.generate(rawList.length, (index) {
      final item = rawList[index] as Map<String, dynamic>;
      final template = _campusTemplates[index % _campusTemplates.length];
      final location = _campusLocations[index % _campusLocations.length];
      final apiId = item['id'] ?? (index + 1);
      final apiBody = (item['body'] ?? '').toString().replaceAll('\n', ' ').trim();

      return Ticket(
        id: 'IT-${apiId.toString().padLeft(3, '0')}',
        title: template.title,
        description: apiBody.isNotEmpty
            ? '${template.title}. API log: $apiBody'
            : template.title,
        category: template.category,
        status: template.status,
        buildingName: location.building,
        latitude: location.lat,
        longitude: location.lng,
        reporterNim: defaultNim,
        createdAt: now.subtract(Duration(hours: (index + 1) * 3)),
      );
    });
  }

  Future<bool> submitTicketToApi(Ticket ticket) async {
    try {
      final uri = Uri.parse('$baseUrl/posts');
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(ticket.toJson()),
          )
          .timeout(const Duration(seconds: 6));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateStatusOnApi(Ticket ticket) async {
    try {
      final numericId = int.tryParse(ticket.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
      final uri = Uri.parse('$baseUrl/posts/$numericId');
      final response = await _client
          .patch(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'status': ticket.status.code}),
          )
          .timeout(const Duration(seconds: 6));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteTicketOnApi(String ticketId) async {
    try {
      final numericId = int.tryParse(ticketId.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
      final uri = Uri.parse('$baseUrl/posts/$numericId');
      final response = await _client
          .delete(uri)
          .timeout(const Duration(seconds: 6));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
