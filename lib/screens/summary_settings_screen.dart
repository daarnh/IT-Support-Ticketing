import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ticket.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class SummarySettingsScreen extends StatefulWidget {
  const SummarySettingsScreen({
    super.key,
    required this.controller,
    this.isStandaloneRoute = false,
  });

  final AppController controller;
  final bool isStandaloneRoute;

  @override
  State<SummarySettingsScreen> createState() => _SummarySettingsScreenState();
}

class _SummarySettingsScreenState extends State<SummarySettingsScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.controller.reporterName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final strings = AppStrings.of(context);
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) return;

    await widget.controller.updateReporterName(trimmed);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(strings.profileSavedSnack)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    final body = AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final total = widget.controller.tickets.length;
        final openCount = widget.controller.countByStatus(TicketStatus.open);
        final inProgressCount =
            widget.controller.countByStatus(TicketStatus.inProgress);
        final resolvedCount =
            widget.controller.countByStatus(TicketStatus.resolved);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.statusOverviewTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              strings.totalTicketsLabel,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '$total',
                              key: const Key('summary_total_count'),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: _StatusMetricTile(
                                key: const Key('summary_open_count'),
                                label: strings.statusLabel(TicketStatus.open),
                                count: openCount,
                                bgColor: AppTheme.statusBackground(
                                  TicketStatus.open,
                                  brightness,
                                ),
                                fgColor: AppTheme.statusForeground(
                                  TicketStatus.open,
                                  brightness,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatusMetricTile(
                                key: const Key('summary_inprogress_count'),
                                label: strings.statusLabel(TicketStatus.inProgress),
                                count: inProgressCount,
                                bgColor: AppTheme.statusBackground(
                                  TicketStatus.inProgress,
                                  brightness,
                                ),
                                fgColor: AppTheme.statusForeground(
                                  TicketStatus.inProgress,
                                  brightness,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatusMetricTile(
                                key: const Key('summary_resolved_count'),
                                label: strings.statusLabel(TicketStatus.resolved),
                                count: resolvedCount,
                                bgColor: AppTheme.statusBackground(
                                  TicketStatus.resolved,
                                  brightness,
                                ),
                                fgColor: AppTheme.statusForeground(
                                  TicketStatus.resolved,
                                  brightness,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.categoryBreakdownTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final category in TicketCategory.values) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  AppTheme.categoryIcon(category),
                                  size: 18,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    strings.categoryLabel(category),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  '${widget.controller.countByCategory(category)}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  strings.languageSectionTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SegmentedButton<String>(
                      key: const Key('language_segmented_button'),
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment<String>(
                          value: 'en',
                          label: Text('English (EN)'),
                        ),
                        ButtonSegment<String>(
                          value: 'id',
                          label: Text('Bahasa Indonesia (ID)'),
                        ),
                      ],
                      selected: {widget.controller.locale.languageCode},
                      onSelectionChanged: (selection) async {
                        final code = selection.first;
                        await widget.controller.setLocale(code);
                        if (!context.mounted) return;
                        final updatedStrings = AppStrings(code);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(updatedStrings.languageChangedSnack),
                            ),
                          );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: SwitchListTile(
                    key: const Key('settings_dark_mode_switch'),
                    title: Text(
                      strings.darkModeLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(strings.darkModeSubtitle),
                    value: widget.controller.isDarkMode,
                    onChanged: (_) => widget.controller.toggleTheme(),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  strings.profileSectionTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: const Text(
                                '111',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.controller.reporterName,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'NIM ${AppController.studentNim}',
                                    key: const Key('profile_nim_text'),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('reporter_name_input'),
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: strings.reporterNameLabel,
                            prefixIcon: const Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          key: const Key('save_profile_button'),
                          onPressed: _saveProfile,
                          child: Text(strings.saveProfileButton),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!widget.isStandaloneRoute) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(title: Text(strings.summaryScreenTitle)),
      body: body,
    );
  }
}

class _StatusMetricTile extends StatelessWidget {
  const _StatusMetricTile({
    super.key,
    required this.label,
    required this.count,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final int count;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
