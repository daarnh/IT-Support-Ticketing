import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ticket.dart';
import '../services/local_json_storage.dart';
import '../services/location_service.dart';
import '../services/ticket_api_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    TicketApiService? apiService,
    TicketStorage? storage,
    LocationProvider? locationProvider,
    this.persistPreferences = true,
  })  : apiService = apiService ?? TicketApiService(),
        storage = storage ?? LocalJsonTicketStorage(),
        locationProvider = locationProvider ?? GeolocatorLocationProvider();

  static const String studentNim = '20240801111';
  static const String _prefThemeKey = 'campus_it_theme_dark';
  static const String _prefLocaleKey = 'campus_it_locale_code';
  static const String _prefReporterNameKey = 'campus_it_reporter_name';

  final TicketApiService apiService;
  final TicketStorage storage;
  final LocationProvider locationProvider;
  final bool persistPreferences;

  List<Ticket> _tickets = [];
  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;
  ThemeMode _themeMode = ThemeMode.light;
  // Default language is English for Odd NIM (20240801111)
  Locale _locale = const Locale('en');
  String _reporterName = 'Student $studentNim';

  List<Ticket> get tickets => List.unmodifiable(_tickets);
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  Locale get locale => _locale;
  String get reporterName => _reporterName;

  int countByStatus(TicketStatus status) =>
      _tickets.where((t) => t.status == status).length;

  int countByCategory(TicketCategory category) =>
      _tickets.where((t) => t.category == category).length;

  Ticket? findById(String id) {
    for (final ticket in _tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (persistPreferences) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final isDark = prefs.getBool(_prefThemeKey) ?? false;
        _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
        final savedLocale = prefs.getString(_prefLocaleKey) ?? 'en';
        _locale = Locale(savedLocale == 'id' ? 'id' : 'en');
        _reporterName = prefs.getString(_prefReporterNameKey) ?? 'Student $studentNim';
      } catch (_) {
        // Keep defaults when preferences storage is unavailable.
      }
    }

    try {
      final localTickets = await storage.readTickets();
      if (localTickets.isNotEmpty) {
        _tickets = localTickets;
      } else {
        final remoteTickets = await apiService.fetchInitialTickets(
          defaultNim: studentNim,
        );
        _tickets = remoteTickets;
        await storage.writeTickets(_tickets);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> refreshFromApi() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final remoteTickets = await apiService.fetchInitialTickets(
        defaultNim: studentNim,
      );
      final localOnly = _tickets
          .where((local) => !remoteTickets.any((remote) => remote.id == local.id))
          .toList();
      _tickets = [...localOnly, ...remoteTickets];
      await storage.writeTickets(_tickets);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (_tickets.isEmpty) {
        _errorMessage = e.toString();
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Ticket> createTicket({
    required String title,
    required String description,
    required TicketCategory category,
    required String buildingName,
    double? latitude,
    double? longitude,
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      final nextNumber = _tickets.length + 101;
      final ticket = Ticket(
        id: 'IT-$nextNumber',
        title: title.trim(),
        description: description.trim(),
        category: category,
        status: TicketStatus.open,
        buildingName: buildingName.trim(),
        latitude: latitude,
        longitude: longitude,
        reporterNim: studentNim,
        createdAt: DateTime.now(),
      );

      _tickets = [ticket, ..._tickets];
      await storage.writeTickets(_tickets);
      await apiService.submitTicketToApi(ticket);
      return ticket;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> updateTicketStatus(String ticketId, TicketStatus newStatus) async {
    _isMutating = true;
    notifyListeners();

    try {
      Ticket? updatedTicket;
      _tickets = _tickets.map((t) {
        if (t.id == ticketId) {
          updatedTicket = t.copyWith(status: newStatus);
          return updatedTicket!;
        }
        return t;
      }).toList();

      await storage.writeTickets(_tickets);
      if (updatedTicket != null) {
        await apiService.updateStatusOnApi(updatedTicket!);
      }
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteTicket(String ticketId) async {
    _isMutating = true;
    notifyListeners();

    try {
      _tickets = _tickets.where((t) => t.id != ticketId).toList();
      await storage.writeTickets(_tickets);
      await apiService.deleteTicketOnApi(ticketId);
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();

    if (persistPreferences) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_prefThemeKey, _themeMode == ThemeMode.dark);
      } catch (_) {}
    }
  }

  Future<void> setLocale(String languageCode) async {
    final normalized = languageCode == 'id' ? 'id' : 'en';
    _locale = Locale(normalized);
    notifyListeners();

    if (persistPreferences) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefLocaleKey, normalized);
      } catch (_) {}
    }
  }

  Future<void> updateReporterName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _reporterName = trimmed;
    notifyListeners();

    if (persistPreferences) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefReporterNameKey, _reporterName);
      } catch (_) {}
    }
  }
}
