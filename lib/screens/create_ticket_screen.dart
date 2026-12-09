import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ticket.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({
    super.key,
    required this.controller,
    this.isStandaloneRoute = false,
    this.onSubmittedInTab,
  });

  final AppController controller;
  final bool isStandaloneRoute;
  final VoidCallback? onSubmittedInTab;

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _buildingController = TextEditingController();

  TicketCategory _selectedCategory = TicketCategory.hardware;
  double? _latitude;
  double? _longitude;
  bool _isCapturingLocation = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _buildingController.dispose();
    super.dispose();
  }

  Future<void> _captureLocation() async {
    final strings = AppStrings.of(context);
    setState(() => _isCapturingLocation = true);

    final result = await widget.controller.locationProvider
        .captureCurrentLocation();

    if (!mounted) return;
    setState(() {
      _isCapturingLocation = false;
      if (result.isSuccess) {
        _latitude = result.latitude;
        _longitude = result.longitude;
      }
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.isSuccess
                ? strings.coordinatesCapturedSnack
                : (result.errorMessage ?? 'Unable to capture coordinates.'),
          ),
        ),
      );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final strings = AppStrings.of(context);
    setState(() => _isSubmitting = true);

    try {
      await widget.controller.createTicket(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        buildingName: _buildingController.text,
        latitude: _latitude,
        longitude: _longitude,
      );

      if (!mounted) return;
      _titleController.clear();
      _descriptionController.clear();
      _buildingController.clear();
      setState(() {
        _selectedCategory = TicketCategory.hardware;
        _latitude = null;
        _longitude = null;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.ticketCreatedSnack)));

      if (widget.isStandaloneRoute) {
        Navigator.pop(context, true);
      } else {
        widget.onSubmittedInTab?.call();
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final formContent = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.titleFieldLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('ticket_title_input'),
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(hintText: strings.titleFieldHint),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return strings.titleRequiredError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Text(
                strings.categoryFieldLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<TicketCategory>(
                key: const Key('ticket_category_selector'),
                showSelectedIcon: false,
                segments: TicketCategory.values
                    .map(
                      (category) => ButtonSegment<TicketCategory>(
                        value: category,
                        icon: Icon(AppTheme.categoryIcon(category), size: 18),
                        label: Text(strings.categoryLabel(category)),
                      ),
                    )
                    .toList(),
                selected: {_selectedCategory},
                onSelectionChanged: (selection) {
                  setState(() => _selectedCategory = selection.first);
                },
              ),
              const SizedBox(height: 18),
              Text(
                strings.descriptionFieldLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('ticket_description_input'),
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: strings.descriptionFieldHint,
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return strings.descriptionRequiredError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Text(
                strings.buildingFieldLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('ticket_building_input'),
                controller: _buildingController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: strings.buildingFieldHint,
                  prefixIcon: const Icon(Icons.apartment_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return strings.buildingRequiredError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.my_location_outlined,
                            size: 20,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.lbsSectionTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_latitude != null && _longitude != null)
                        Container(
                          key: const Key('captured_coordinates_text'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Lat: ${_latitude!.toStringAsFixed(6)}, Lng: ${_longitude!.toStringAsFixed(6)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        )
                      else
                        Text(
                          strings.coordinatesNotCaptured,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const Key('capture_lbs_button'),
                        onPressed: _isCapturingLocation ? null : _captureLocation,
                        icon: _isCapturingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.gps_fixed_rounded),
                        label: Text(
                          _isCapturingLocation
                              ? strings.capturingLocation
                              : strings.captureLocationButton,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('submit_ticket_button'),
                onPressed: _isSubmitting ? null : _submitForm,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _isSubmitting
                      ? strings.submittingTicket
                      : strings.submitTicketButton,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!widget.isStandaloneRoute) {
      return formContent;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.createScreenTitle),
        actions: [
          IconButton(
            tooltip: strings.toggleThemeTooltip,
            onPressed: widget.controller.toggleTheme,
            icon: Icon(
              widget.controller.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: formContent,
    );
  }
}
