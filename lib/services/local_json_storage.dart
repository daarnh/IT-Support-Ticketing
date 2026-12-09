import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/ticket.dart';

abstract class TicketStorage {
  Future<List<Ticket>> readTickets();
  Future<void> writeTickets(List<Ticket> tickets);
}

class LocalJsonTicketStorage implements TicketStorage {
  LocalJsonTicketStorage({this.fileName = 'campus_it_tickets.json'});

  final String fileName;

  Future<File> _resolveFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  @override
  Future<List<Ticket>> readTickets() async {
    try {
      final file = await _resolveFile();
      if (!await file.exists()) {
        return [];
      }
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) {
        return [];
      }
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Ticket.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> writeTickets(List<Ticket> tickets) async {
    final file = await _resolveFile();
    final payload = tickets.map((t) => t.toJson()).toList();
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
  }
}

class InMemoryTicketStorage implements TicketStorage {
  InMemoryTicketStorage([List<Ticket>? seed])
      : _tickets = List<Ticket>.from(seed ?? const []);

  List<Ticket> _tickets;

  @override
  Future<List<Ticket>> readTickets() async => List<Ticket>.from(_tickets);

  @override
  Future<void> writeTickets(List<Ticket> tickets) async {
    _tickets = List<Ticket>.from(tickets);
  }
}
