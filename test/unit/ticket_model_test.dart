import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ujian_praktikum_pemob/models/ticket.dart';
import 'package:ujian_praktikum_pemob/services/local_json_storage.dart';
import 'package:ujian_praktikum_pemob/services/location_service.dart';
import 'package:ujian_praktikum_pemob/services/ticket_api_service.dart';
import 'package:ujian_praktikum_pemob/state/app_controller.dart';

class _FakeLocationProvider implements LocationProvider {
  @override
  Future<LocationCaptureResult> captureCurrentLocation() async {
    return const LocationCaptureResult(latitude: -6.1865, longitude: 106.7905);
  }
}

void main() {
  group('Stage 1 - Unit Tests: Ticket Model & Serialization', () {
    test('serializes and deserializes Ticket to/from JSON accurately', () {
      final createdAt = DateTime.utc(2026, 12, 9, 9, 30);
      final ticket = Ticket(
        id: 'IT-001',
        title: 'Router Lab C3 offline',
        description: 'No internet on rack 2 switches',
        category: TicketCategory.network,
        status: TicketStatus.inProgress,
        buildingName: 'Lab Jaringan Gedung C',
        latitude: -6.186910,
        longitude: 106.791124,
        reporterNim: '20240801111',
        createdAt: createdAt,
      );

      final restored = Ticket.fromJson(ticket.toJson());
      expect(restored.id, 'IT-001');
      expect(restored.title, 'Router Lab C3 offline');
      expect(restored.category, TicketCategory.network);
      expect(restored.status, TicketStatus.inProgress);
      expect(restored.buildingName, 'Lab Jaringan Gedung C');
      expect(restored.latitude, closeTo(-6.186910, 0.000001));
      expect(restored.longitude, closeTo(106.791124, 0.000001));
      expect(restored.hasCoordinates, isTrue);
      expect(restored.reporterNim, '20240801111');
      expect(restored.createdAt.toUtc(), createdAt);
    });

    test('parses TicketCategory and TicketStatus fallbacks safely', () {
      expect(TicketCategory.fromCode('software'), TicketCategory.software);
      expect(TicketCategory.fromCode('unknown'), TicketCategory.hardware);
      expect(TicketStatus.fromCode('in_progress'), TicketStatus.inProgress);
      expect(TicketStatus.fromCode('resolved'), TicketStatus.resolved);
      expect(TicketStatus.fromCode('invalid'), TicketStatus.open);
    });
  });

  group('Stage 1 - Unit Tests: REST API & Controller CRUD', () {
    test('fetches initial tickets from REST API and persists to storage', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/posts')) {
          return http.Response(
            jsonEncode([
              {'id': 1, 'title': 'post 1', 'body': 'Switch port error log'},
              {'id': 2, 'title': 'post 2', 'body': 'Wi-Fi auth timeout log'},
            ]),
            200,
          );
        }
        return http.Response('{}', 201);
      });

      final storage = InMemoryTicketStorage();
      final controller = AppController(
        apiService: TicketApiService(client: mockClient),
        storage: storage,
        locationProvider: _FakeLocationProvider(),
        persistPreferences: false,
      );

      await controller.initialize();

      expect(controller.tickets.length, 2);
      expect(controller.locale.languageCode, 'en');
      expect(controller.isDarkMode, isFalse);
      final persisted = await storage.readTickets();
      expect(persisted.length, 2);
    });

    test('creates, updates status, and deletes ticket cleanly', () async {
      final mockClient = MockClient((_) async => http.Response('{}', 200));
      final storage = InMemoryTicketStorage();
      final controller = AppController(
        apiService: TicketApiService(client: mockClient),
        storage: storage,
        locationProvider: _FakeLocationProvider(),
        persistPreferences: false,
      );

      final created = await controller.createTicket(
        title: 'Printer Lab A1 jammed',
        description: 'Paper tray sensor stuck',
        category: TicketCategory.hardware,
        buildingName: 'Lab A1',
        latitude: -6.1861,
        longitude: 106.7902,
      );

      expect(controller.tickets.length, 1);
      expect(controller.countByStatus(TicketStatus.open), 1);

      await controller.updateTicketStatus(created.id, TicketStatus.resolved);
      expect(controller.findById(created.id)?.status, TicketStatus.resolved);
      expect(controller.countByStatus(TicketStatus.resolved), 1);

      await controller.deleteTicket(created.id);
      expect(controller.tickets, isEmpty);
    });
  });
}
