import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ujian_praktikum_pemob/main.dart';
import 'package:ujian_praktikum_pemob/models/ticket.dart';
import 'package:ujian_praktikum_pemob/services/local_json_storage.dart';
import 'package:ujian_praktikum_pemob/services/location_service.dart';
import 'package:ujian_praktikum_pemob/services/ticket_api_service.dart';
import 'package:ujian_praktikum_pemob/state/app_controller.dart';

class _StubLocationProvider implements LocationProvider {
  @override
  Future<LocationCaptureResult> captureCurrentLocation() async {
    return const LocationCaptureResult(
      latitude: -6.186512,
      longitude: 106.790845,
    );
  }
}

AppController _createTestController({List<Ticket>? seed}) {
  final mockClient = MockClient((_) async => http.Response('[]', 200));
  return AppController(
    apiService: TicketApiService(client: mockClient),
    storage: InMemoryTicketStorage(seed),
    locationProvider: _StubLocationProvider(),
    persistPreferences: false,
  );
}

List<Ticket> _sampleTickets() => [
      Ticket(
        id: 'IT-001',
        title: 'Projector Lab B1 no signal',
        description: 'HDMI cable connected but screen stays blank',
        category: TicketCategory.hardware,
        status: TicketStatus.open,
        buildingName: 'Lab Komputer 1, Gedung B',
        latitude: -6.186486,
        longitude: 106.790512,
        reporterNim: '20240801111',
        createdAt: DateTime(2026, 12, 9, 8, 0),
      ),
      Ticket(
        id: 'IT-002',
        title: 'Campus Wi-Fi disconnects in Gedung C',
        description: 'Packet loss spikes during practical session',
        category: TicketCategory.network,
        status: TicketStatus.inProgress,
        buildingName: 'Lab Jaringan, Gedung C',
        latitude: -6.186910,
        longitude: 106.791124,
        reporterNim: '20240801111',
        createdAt: DateTime(2026, 12, 9, 9, 0),
      ),
    ];

void main() {
  group('Stage 2 - Widget Tests: 5 Core Screens, Theme, Localization & States', () {
    testWidgets('Splash screen displays Odd NIM 20240801111 and navigates to Home',
        (tester) async {
      final controller = _createTestController(seed: _sampleTickets());
      await controller.initialize();

      await tester.pumpWidget(CampusItApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('splash_nim_text')), findsOneWidget);
      expect(find.text('NIM 20240801111'), findsOneWidget);
      expect(find.text('Open IT Support Desk'), findsOneWidget);

      await tester.tap(find.byKey(const Key('enter_service_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ticket_listview')), findsOneWidget);
      expect(find.text('Projector Lab B1 no signal'), findsOneWidget);
    });

    testWidgets('AppBar theme switch toggles Light and Dark mode', (tester) async {
      final controller = _createTestController(seed: _sampleTickets());
      await controller.initialize();

      await tester.pumpWidget(
        CampusItApp(controller: controller, initialRoute: '/home'),
      );
      await tester.pumpAndSettle();

      expect(controller.isDarkMode, isFalse);
      await tester.tap(find.byKey(const Key('appbar_theme_toggle')));
      await tester.pumpAndSettle();
      expect(controller.isDarkMode, isTrue);
    });

    testWidgets('Empty state renders when no tickets exist', (tester) async {
      final controller = _createTestController(seed: const []);
      await controller.initialize();

      await tester.pumpWidget(
        CampusItApp(controller: controller, initialRoute: '/home'),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ticket_list_empty')), findsOneWidget);
      expect(find.text('No tickets found'), findsOneWidget);
    });

    testWidgets('Create ticket form validates empty inputs and captures LBS',
        (tester) async {
      final controller = _createTestController(seed: _sampleTickets());
      await controller.initialize();

      await tester.pumpWidget(
        CampusItApp(controller: controller, initialRoute: '/create'),
      );
      await tester.pumpAndSettle();

      // Submit empty form to trigger validation
      await tester.ensureVisible(find.byKey(const Key('submit_ticket_button')));
      await tester.tap(find.byKey(const Key('submit_ticket_button')));
      await tester.pumpAndSettle();

      expect(find.text('Issue title is required.'), findsOneWidget);
      expect(find.text('Problem description is required.'), findsOneWidget);
      expect(find.text('Building or lab name is required.'), findsOneWidget);

      // Capture GPS coordinates via LBS button
      await tester.ensureVisible(find.byKey(const Key('capture_lbs_button')));
      await tester.tap(find.byKey(const Key('capture_lbs_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('captured_coordinates_text')), findsOneWidget);
      expect(find.textContaining('-6.186512'), findsOneWidget);
    });

    testWidgets('Summary & Settings switches language from EN to ID and shows counts',
        (tester) async {
      final controller = _createTestController(seed: _sampleTickets());
      await controller.initialize();

      await tester.pumpWidget(
        CampusItApp(controller: controller, initialRoute: '/settings'),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('summary_total_count')), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.text('Summary & Settings'), findsOneWidget);

      await tester.ensureVisible(find.text('Bahasa Indonesia (ID)'));
      await tester.tap(find.text('Bahasa Indonesia (ID)'));
      await tester.pumpAndSettle();

      expect(controller.locale.languageCode, 'id');
      expect(find.text('Ringkasan & Pengaturan'), findsOneWidget);
    });
  });

  group('Stage 3 - End-to-End Integration Flow Test', () {
    testWidgets(
      'Full flow: Splash -> List -> Create -> Detail -> Update Status -> Delete',
      (tester) async {
        final controller = _createTestController(seed: _sampleTickets());
        await controller.initialize();

        await tester.pumpWidget(CampusItApp(controller: controller));
        await tester.pumpAndSettle();

        // 1. Enter from Splash
        await tester.tap(find.byKey(const Key('enter_service_button')));
        await tester.pumpAndSettle();

        // 2. Open Create screen via FAB
        await tester.tap(find.byKey(const Key('fab_create_ticket')));
        await tester.pumpAndSettle();

        // 3. Fill form & capture LBS coordinates
        await tester.enterText(
          find.byKey(const Key('ticket_title_input')),
          'VS Code crashes on Lab D2',
        );
        await tester.enterText(
          find.byKey(const Key('ticket_description_input')),
          'Extension host exits with out-of-memory error',
        );
        await tester.enterText(
          find.byKey(const Key('ticket_building_input')),
          'Lab Software D2',
        );
        await tester.ensureVisible(find.byKey(const Key('capture_lbs_button')));
        await tester.tap(find.byKey(const Key('capture_lbs_button')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byKey(const Key('submit_ticket_button')));
        await tester.tap(find.byKey(const Key('submit_ticket_button')));
        await tester.pumpAndSettle();

        // 4. Verify new ticket appears in ListView and tap it
        expect(find.text('VS Code crashes on Lab D2'), findsOneWidget);
        await tester.tap(find.text('VS Code crashes on Lab D2'));
        await tester.pumpAndSettle();

        // 5. Update status to Resolved
        await tester.ensureVisible(find.text('Resolved'));
        await tester.tap(find.text('Resolved'));
        await tester.pumpAndSettle();
        expect(controller.countByStatus(TicketStatus.resolved), 1);

        // 6. Delete ticket via confirmation dialog
        await tester.ensureVisible(find.byKey(const Key('delete_ticket_button')));
        await tester.tap(find.byKey(const Key('delete_ticket_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('confirm_delete_button')));
        await tester.pumpAndSettle();

        expect(find.text('VS Code crashes on Lab D2'), findsNothing);
        expect(controller.tickets.length, 2);
      },
    );
  });
}
