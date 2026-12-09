import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import 'create_ticket_screen.dart';
import 'summary_settings_screen.dart';
import 'ticket_list_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
    this.initialIndex = 0,
  });

  final AppController controller;
  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  String _titleForIndex(AppStrings strings) {
    switch (_currentIndex) {
      case 0:
        return strings.ticketListTitle;
      case 1:
        return strings.createScreenTitle;
      case 2:
        return strings.summaryScreenTitle;
      default:
        return strings.appName;
    }
  }

  Future<void> _syncFromApi() async {
    final strings = AppStrings.of(context);
    final synced = await widget.controller.refreshFromApi();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            synced ? strings.syncSuccessMessage : strings.syncFallbackMessage,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_titleForIndex(strings)),
            actions: [
              if (_currentIndex == 0)
                IconButton(
                  key: const Key('appbar_sync_button'),
                  tooltip: strings.syncApiTooltip,
                  onPressed: widget.controller.isLoading ? null : _syncFromApi,
                  icon: const Icon(Icons.sync_rounded),
                ),
              IconButton(
                key: const Key('appbar_theme_toggle'),
                tooltip: strings.toggleThemeTooltip,
                onPressed: () async {
                  await widget.controller.toggleTheme();
                  if (!context.mounted) return;
                  final msg = widget.controller.isDarkMode
                      ? strings.themeChangedDark
                      : strings.themeChangedLight;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(msg)));
                },
                icon: Icon(
                  widget.controller.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              TicketListScreen(
                controller: widget.controller,
                onCreatePressed: () {
                  Navigator.pushNamed(context, '/create');
                },
              ),
              CreateTicketScreen(
                controller: widget.controller,
                onSubmittedInTab: () {
                  setState(() => _currentIndex = 0);
                },
              ),
              SummarySettingsScreen(controller: widget.controller),
            ],
          ),
          floatingActionButton: _currentIndex == 0
              ? FloatingActionButton.extended(
                  key: const Key('fab_create_ticket'),
                  onPressed: () {
                    Navigator.pushNamed(context, '/create');
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(strings.navReport),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            key: const Key('main_bottom_nav'),
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.list_alt_outlined),
                selectedIcon: const Icon(Icons.list_alt_rounded),
                label: strings.navTickets,
              ),
              NavigationDestination(
                icon: const Icon(Icons.add_box_outlined),
                selectedIcon: const Icon(Icons.add_box_rounded),
                label: strings.navReport,
              ),
              NavigationDestination(
                icon: const Icon(Icons.analytics_outlined),
                selectedIcon: const Icon(Icons.analytics_rounded),
                label: strings.navSummary,
              ),
            ],
          ),
        );
      },
    );
  }
}
