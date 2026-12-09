import 'package:flutter/material.dart';
import '../models/ticket.dart';

class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;

  bool get isIndonesian => languageCode == 'id';

  static AppStrings of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return AppStrings(code == 'id' ? 'id' : 'en');
  }

  String get appName => 'Campus IT Desk';

  // Splash / Onboarding
  String get splashSubtitle => isIndonesian
      ? 'Sistem pelaporan kendala Hardware, Software, dan Jaringan di lingkungan kampus.'
      : 'Campus issue reporting desk for Hardware, Software, and Network incidents.';
  String get studentIdentityLabel =>
      isIndonesian ? 'Identitas Mahasiswa' : 'Student Identity';
  String get nimBadgeLabel =>
      isIndonesian ? 'NIM Ganjil (Tema Teal, Daftar List)' : 'Odd NIM (Teal Theme, List View)';
  String get enterServiceCta =>
      isIndonesian ? 'Buka Layanan IT Support' : 'Open IT Support Desk';
  String get splashFeatureApi =>
      isIndonesian ? 'Sinkronisasi REST API & JSON Lokal' : 'REST API Sync & Local JSON Storage';
  String get splashFeatureLbs =>
      isIndonesian ? 'Pencatatan Koordinat Gedung/Lab (LBS)' : 'Building & Lab GPS Coordinates (LBS)';
  String get splashFeatureTracking =>
      isIndonesian ? 'Pemantauan Status Open, In Progress, Resolved' : 'Status Tracking: Open, In Progress, Resolved';

  // Navigation
  String get navTickets => isIndonesian ? 'Tiket' : 'Tickets';
  String get navReport => isIndonesian ? 'Buat Laporan' : 'New Report';
  String get navSummary => isIndonesian ? 'Ringkasan' : 'Summary';

  // AppBar & Theme
  String get toggleThemeTooltip =>
      isIndonesian ? 'Ganti Mode Terang / Gelap' : 'Switch Light / Dark Mode';
  String get syncApiTooltip =>
      isIndonesian ? 'Muat Ulang dari REST API' : 'Reload from REST API';
  String get themeChangedLight =>
      isIndonesian ? 'Mode terang aktif' : 'Light mode enabled';
  String get themeChangedDark =>
      isIndonesian ? 'Mode gelap aktif' : 'Dark mode enabled';

  // Ticket List
  String get ticketListTitle =>
      isIndonesian ? 'Daftar Tiket IT' : 'IT Support Tickets';
  String get filterAll => isIndonesian ? 'Semua' : 'All';
  String get loadingTickets =>
      isIndonesian ? 'Memuat daftar tiket laporan...' : 'Loading IT support tickets...';
  String get emptyTicketsTitle =>
      isIndonesian ? 'Belum ada tiket laporan' : 'No tickets found';
  String get emptyTicketsBody => isIndonesian
      ? 'Buat laporan baru untuk mencatat kendala IT di gedung atau lab kampus.'
      : 'Create a new report to log an IT issue in a campus building or lab.';
  String get errorTicketsTitle =>
      isIndonesian ? 'Gagal memuat data tiket' : 'Could not load tickets';
  String get retryButton => isIndonesian ? 'Coba Lagi' : 'Retry';
  String get createTicketButton =>
      isIndonesian ? 'Buat Laporan Baru' : 'Create New Report';
  String get syncSuccessMessage => isIndonesian
      ? 'Data tiket berhasil disinkronkan dari REST API.'
      : 'Tickets synced from REST API.';
  String get syncFallbackMessage => isIndonesian
      ? 'Tidak terhubung ke API. Menampilkan data tersimpan lokal.'
      : 'API unreachable. Showing locally saved tickets.';

  // Category labels
  String categoryLabel(TicketCategory category) {
    switch (category) {
      case TicketCategory.hardware:
        return 'Hardware';
      case TicketCategory.software:
        return 'Software';
      case TicketCategory.network:
        return isIndonesian ? 'Jaringan' : 'Network';
    }
  }

  // Status labels
  String statusLabel(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
    }
  }

  // Create Ticket Screen
  String get createScreenTitle =>
      isIndonesian ? 'Buat Laporan Tiket Baru' : 'New IT Issue Report';
  String get titleFieldLabel =>
      isIndonesian ? 'Judul Kendala' : 'Issue Title';
  String get titleFieldHint => isIndonesian
      ? 'Contoh: Proyektor Lab B203 tidak menampilkan gambar'
      : 'Example: Projector in Lab B203 has no signal';
  String get titleRequiredError => isIndonesian
      ? 'Judul kendala wajib diisi.'
      : 'Issue title is required.';
  String get descriptionFieldLabel =>
      isIndonesian ? 'Deskripsi Masalah' : 'Problem Description';
  String get descriptionFieldHint => isIndonesian
      ? 'Jelaskan gejala kendala, perangkat terdampak, dan waktu kejadian.'
      : 'Describe symptoms, affected device, and when it started.';
  String get descriptionRequiredError => isIndonesian
      ? 'Deskripsi masalah wajib diisi.'
      : 'Problem description is required.';
  String get categoryFieldLabel =>
      isIndonesian ? 'Kategori Masalah' : 'Issue Category';
  String get buildingFieldLabel =>
      isIndonesian ? 'Gedung / Laboratorium' : 'Building / Laboratory';
  String get buildingFieldHint => isIndonesian
      ? 'Contoh: Lab Jaringan, Gedung Fakultas Ilmu Komputer Lt. 3'
      : 'Example: Network Lab, Computer Science Building Floor 3';
  String get buildingRequiredError => isIndonesian
      ? 'Nama gedung atau lab wajib diisi.'
      : 'Building or lab name is required.';
  String get lbsSectionTitle =>
      isIndonesian ? 'Koordinat Lokasi (LBS)' : 'Location Coordinates (LBS)';
  String get captureLocationButton =>
      isIndonesian ? 'Ambil Koordinat GPS' : 'Capture GPS Coordinates';
  String get capturingLocation =>
      isIndonesian ? 'Mengambil koordinat lokasi...' : 'Acquiring GPS coordinates...';
  String get coordinatesNotCaptured => isIndonesian
      ? 'Koordinat belum diambil. Tekan tombol di bawah untuk mencatat lokasi gedung/lab.'
      : 'Coordinates not captured yet. Press the button below to record building/lab GPS.';
  String get coordinatesCapturedSnack => isIndonesian
      ? 'Koordinat lokasi berhasil dicatat.'
      : 'Location coordinates captured.';
  String get submitTicketButton =>
      isIndonesian ? 'Kirim Laporan Tiket' : 'Submit Issue Ticket';
  String get submittingTicket =>
      isIndonesian ? 'Menyimpan laporan...' : 'Saving ticket...';
  String get ticketCreatedSnack => isIndonesian
      ? 'Laporan tiket berhasil dibuat dan disimpan.'
      : 'Issue ticket created and saved.';

  // Detail & Update Status Screen
  String get detailScreenTitle =>
      isIndonesian ? 'Detail & Status Tiket' : 'Ticket Detail & Status';
  String get descriptionSection =>
      isIndonesian ? 'Deskripsi Kendala' : 'Issue Description';
  String get locationSection =>
      isIndonesian ? 'Lokasi Gedung / Lab (LBS)' : 'Building / Lab Location (LBS)';
  String get coordinatesLabel =>
      isIndonesian ? 'Koordinat GPS' : 'GPS Coordinates';
  String get reporterLabel =>
      isIndonesian ? 'Pelapor (NIM)' : 'Reporter (NIM)';
  String get createdAtLabel =>
      isIndonesian ? 'Waktu Laporan' : 'Reported At';
  String get updateStatusSection =>
      isIndonesian ? 'Ubah Status Penanganan' : 'Update Resolution Status';
  String get statusUpdatedSnack => isIndonesian
      ? 'Status tiket berhasil diperbarui.'
      : 'Ticket status updated.';
  String get deleteTicketButton =>
      isIndonesian ? 'Hapus Laporan' : 'Delete Ticket';
  String get deleteDialogTitle =>
      isIndonesian ? 'Hapus tiket ini?' : 'Delete this ticket?';
  String get deleteDialogBody => isIndonesian
      ? 'Laporan yang dihapus akan hilang dari penyimpanan lokal dan tidak dapat dikembalikan.'
      : 'This ticket will be removed from local storage and cannot be undone.';
  String get cancelAction => isIndonesian ? 'Batal' : 'Cancel';
  String get confirmDeleteAction => isIndonesian ? 'Hapus' : 'Delete';
  String get ticketDeletedSnack => isIndonesian
      ? 'Laporan tiket berhasil dihapus.'
      : 'Ticket deleted.';

  // Summary & Settings Screen
  String get summaryScreenTitle =>
      isIndonesian ? 'Ringkasan & Pengaturan' : 'Summary & Settings';
  String get statusOverviewTitle =>
      isIndonesian ? 'Rekap Status Tiket' : 'Ticket Status Recap';
  String get totalTicketsLabel =>
      isIndonesian ? 'Total Tiket' : 'Total Tickets';
  String get categoryBreakdownTitle =>
      isIndonesian ? 'Distribusi Kategori' : 'Category Breakdown';
  String get languageSectionTitle =>
      isIndonesian ? 'Bahasa Aplikasi' : 'Application Language';
  String get languageChangedSnack => isIndonesian
      ? 'Bahasa diubah ke Bahasa Indonesia.'
      : 'Language switched to English.';
  String get appearanceSectionTitle =>
      isIndonesian ? 'Tampilan Tema' : 'Theme Appearance';
  String get darkModeLabel => isIndonesian ? 'Mode Gelap' : 'Dark Mode';
  String get darkModeSubtitle => isIndonesian
      ? 'Gunakan tampilan gelap dengan aksen Teal'
      : 'Use dark surface with Teal accent';
  String get profileSectionTitle =>
      isIndonesian ? 'Profil Pelapor' : 'Reporter Profile';
  String get reporterNameLabel =>
      isIndonesian ? 'Nama Pelapor' : 'Reporter Name';
  String get saveProfileButton =>
      isIndonesian ? 'Simpan Profil' : 'Save Profile';
  String get profileSavedSnack => isIndonesian
      ? 'Profil pelapor berhasil diperbarui.'
      : 'Reporter profile updated.';
}
