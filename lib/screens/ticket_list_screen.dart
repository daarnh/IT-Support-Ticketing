import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ticket.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({
    super.key,
    required this.controller,
    required this.onCreatePressed,
  });

  final AppController controller;
  final VoidCallback onCreatePressed;

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  TicketStatus? _selectedStatus;

  Future<void> _handleRefresh() async {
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final allTickets = widget.controller.tickets;
        final visibleTickets = _selectedStatus == null
            ? allTickets
            : allTickets.where((t) => t.status == _selectedStatus).toList();

        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  _FilterChipButton(
                    label: '${strings.filterAll} (${allTickets.length})',
                    selected: _selectedStatus == null,
                    onSelected: () => setState(() => _selectedStatus = null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in TicketStatus.values) ...[
                    _FilterChipButton(
                      label:
                          '${strings.statusLabel(status)} (${widget.controller.countByStatus(status)})',
                      selected: _selectedStatus == status,
                      onSelected: () => setState(() => _selectedStatus = status),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _buildBody(
                context: context,
                strings: strings,
                theme: theme,
                colors: colors,
                visibleTickets: visibleTickets,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required AppStrings strings,
    required ThemeData theme,
    required ColorScheme colors,
    required List<Ticket> visibleTickets,
  }) {
    if (widget.controller.isLoading && widget.controller.tickets.isEmpty) {
      return Center(
        key: const Key('ticket_list_loading'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                strings.loadingTickets,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.controller.errorMessage != null &&
        widget.controller.tickets.isEmpty) {
      return Center(
        key: const Key('ticket_list_error'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
              const SizedBox(height: 12),
              Text(
                strings.errorTicketsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.controller.errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('retry_tickets_button'),
                onPressed: _handleRefresh,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(strings.retryButton),
              ),
            ],
          ),
        ),
      );
    }

    if (visibleTickets.isEmpty) {
      return Center(
        key: const Key('ticket_list_empty'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 48,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                strings.emptyTicketsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                strings.emptyTicketsBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('empty_create_ticket_button'),
                onPressed: widget.onCreatePressed,
                icon: const Icon(Icons.add_rounded),
                label: Text(strings.createTicketButton),
              ),
            ],
          ),
        ),
      );
    }

    // ListView layout for Odd NIM (20240801111)
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.separated(
        key: const Key('ticket_listview'),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
        itemCount: visibleTickets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final ticket = visibleTickets[index];
          return _TicketListCard(
            ticket: ticket,
            onTap: () {
              Navigator.pushNamed(
                context,
                '/detail',
                arguments: ticket.id,
              );
            },
          );
        },
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      selectedColor: colors.primaryContainer,
      labelStyle: TextStyle(
        color: selected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _TicketListCard extends StatelessWidget {
  const _TicketListCard({
    required this.ticket,
    required this.onTap,
  });

  final Ticket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('ticket_item_${ticket.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '#${ticket.id}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    AppTheme.categoryIcon(ticket.category),
                    size: 15,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      strings.categoryLabel(ticket.category),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.statusBackground(ticket.status, brightness),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      strings.statusLabel(ticket.status),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.statusForeground(ticket.status, brightness),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ticket.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                ticket.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      ticket.buildingName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (ticket.hasCoordinates) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.gps_fixed_rounded,
                      size: 14,
                      color: colors.primary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
