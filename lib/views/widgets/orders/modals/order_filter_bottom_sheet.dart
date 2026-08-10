import 'package:flutter/material.dart';
import '../../../../../models/project_models.dart';
import '../../../../../main.dart';
import '../../../../../services/app_localizations.dart';
import '../../../../../utils/status_helpers.dart';

class OrderFilterCriteria {
  String? projectId;
  String? supplier;
  List<OrderStatus> statuses;
  String dateRange; // 'all', 'today', 'week', 'month'
  String sortBy; // 'newest', 'oldest', 'highest_amount', 'lowest_amount'

  OrderFilterCriteria({
    this.projectId,
    this.supplier,
    this.statuses = const [],
    this.dateRange = 'all',
    this.sortBy = 'newest',
  });
}

class OrderFilterBottomSheet extends StatefulWidget {
  final OrderFilterCriteria initialCriteria;
  final bool showProjectFilter;

  const OrderFilterBottomSheet({
    super.key,
    required this.initialCriteria,
    this.showProjectFilter = true,
  });

  @override
  State<OrderFilterBottomSheet> createState() => _OrderFilterBottomSheetState();
}

class _OrderFilterBottomSheetState extends State<OrderFilterBottomSheet> {
  late String? _selectedProjectId;
  late String? _selectedSupplier;
  late List<OrderStatus> _selectedStatuses;
  late String _dateRange;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialCriteria.projectId;
    _selectedSupplier = widget.initialCriteria.supplier;
    _selectedStatuses = List.from(widget.initialCriteria.statuses);
    _dateRange = widget.initialCriteria.dateRange;
    _sortBy = widget.initialCriteria.sortBy;
  }

  void _apply() {
    Navigator.pop(
      context,
      OrderFilterCriteria(
        projectId: _selectedProjectId,
        supplier: _selectedSupplier,
        statuses: _selectedStatuses,
        dateRange: _dateRange,
        sortBy: _sortBy,
      ),
    );
  }

  void _reset() {
    setState(() {
      _selectedProjectId = null;
      _selectedSupplier = null;
      _selectedStatuses = [];
      _dateRange = 'all';
      _sortBy = 'newest';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get unique suppliers from all orders for the dropdown
    final allOrders = projectController.orders;
    final suppliers = allOrders.map((e) => e.supplier).toSet().toList();
    suppliers.sort();

    return Container(
      padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 32),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.tr(context, 'filter_sort'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: _reset,
                child: Text(
                  AppLocalizations.tr(context, 'filter_reset'),
                  style: TextStyle(color: Theme.of(context).colorScheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(AppLocalizations.tr(context, 'sort_by')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildChoiceChip(AppLocalizations.tr(context, 'sort_newest'), 'newest', _sortBy, (v) => setState(() => _sortBy = 'newest')),
                      _buildChoiceChip(AppLocalizations.tr(context, 'sort_oldest'), 'oldest', _sortBy, (v) => setState(() => _sortBy = 'oldest')),
                      _buildChoiceChip(AppLocalizations.tr(context, 'sort_highest'), 'highest_amount', _sortBy, (v) => setState(() => _sortBy = 'highest_amount')),
                      _buildChoiceChip(AppLocalizations.tr(context, 'sort_lowest'), 'lowest_amount', _sortBy, (v) => setState(() => _sortBy = 'lowest_amount')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (widget.showProjectFilter) ...[
                    _buildSectionTitle(AppLocalizations.tr(context, 'project')),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          isExpanded: true,
                          value: _selectedProjectId,
                          hint: Text(AppLocalizations.tr(context, 'all_projects'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                          dropdownColor: Theme.of(context).dividerColor,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                          items: [
                            DropdownMenuItem(value: null, child: Text(AppLocalizations.tr(context, 'all_projects'))),
                            ...projectController.projects.map(
                              (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                            ),
                          ],
                          onChanged: (val) => setState(() => _selectedProjectId = val),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  _buildSectionTitle(AppLocalizations.tr(context, 'order_status')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: OrderStatus.values.map((status) {
                      final isSelected = _selectedStatuses.contains(status);
                      return FilterChip(
                        label: Text(orderStatusToString(status)),
                        selected: isSelected,
                        selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                        checkmarkColor: Theme.of(context).colorScheme.primary,
                        backgroundColor: Theme.of(context).dividerColor,
                        labelStyle: TextStyle(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor),
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedStatuses.add(status);
                            } else {
                              _selectedStatuses.remove(status);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(AppLocalizations.tr(context, 'time_filter')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['all', 'today', 'week', 'month'].map((range) {
                      String label = '';
                      if (range == 'all') {
                        label = AppLocalizations.tr(context, 'date_all');
                      } else if (range == 'today') {
                        label = AppLocalizations.tr(context, 'date_today');
                      } else if (range == 'week') {
                        label = AppLocalizations.tr(context, 'date_week');
                      } else if (range == 'month') {
                        label = AppLocalizations.tr(context, 'date_month');
                      }
                      return _buildChoiceChip(label, range, _dateRange, (v) => setState(() => _dateRange = range));
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  if (suppliers.isNotEmpty) ...[
                    _buildSectionTitle(AppLocalizations.tr(context, 'supplier_label')),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          isExpanded: true,
                          value: _selectedSupplier,
                          hint: Text(AppLocalizations.tr(context, 'all_suppliers'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                          dropdownColor: Theme.of(context).dividerColor,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                          items: [
                            DropdownMenuItem(value: null, child: Text(AppLocalizations.tr(context, 'all_suppliers'))),
                            ...suppliers.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                          ],
                          onChanged: (val) => setState(() => _selectedSupplier = val),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(AppLocalizations.tr(context, 'apply_filter'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  Widget _buildChoiceChip(String label, String value, String groupValue, ValueChanged<bool> onSelected) {
    final isSelected = value == groupValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(color: isSelected ? Theme.of(context).scaffoldBackgroundColor : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
      backgroundColor: Theme.of(context).dividerColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor),
      ),
      onSelected: onSelected,
    );
  }
}
