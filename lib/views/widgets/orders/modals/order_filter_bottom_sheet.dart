import 'package:flutter/material.dart';
import '../../../../../models/project_models.dart';
import '../../../../../main.dart';

class OrderFilterCriteria {
  String? projectId;
  String? supplier;
  List<OrderStatus> statuses;
  String dateRange; // 'Tất cả', 'Hôm nay', 'Tuần này', 'Tháng này'
  String sortBy; // 'newest', 'oldest', 'highest_amount', 'lowest_amount'

  OrderFilterCriteria({
    this.projectId,
    this.supplier,
    this.statuses = const [],
    this.dateRange = 'Tất cả',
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
      _dateRange = 'Tất cả';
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
                'Bộ lọc & Sắp xếp',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: _reset,
                child: Text('Đặt lại', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Sắp xếp theo'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildChoiceChip('Mới nhất', 'newest', _sortBy, (v) => setState(() => _sortBy = 'newest')),
                      _buildChoiceChip('Cũ nhất', 'oldest', _sortBy, (v) => setState(() => _sortBy = 'oldest')),
                      _buildChoiceChip('Giá trị cao nhất', 'highest_amount', _sortBy, (v) => setState(() => _sortBy = 'highest_amount')),
                      _buildChoiceChip('Giá trị thấp nhất', 'lowest_amount', _sortBy, (v) => setState(() => _sortBy = 'lowest_amount')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (widget.showProjectFilter) ...[
                    _buildSectionTitle('Dự án'),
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
                          hint: Text('Tất cả dự án', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                          dropdownColor: Theme.of(context).dividerColor,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Tất cả dự án')),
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

                  _buildSectionTitle('Trạng thái đơn hàng'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: OrderStatus.values.map((status) {
                      final isSelected = _selectedStatuses.contains(status);
                      return FilterChip(
                        label: Text(_getStatusName(status)),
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

                  _buildSectionTitle('Thời gian'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Tất cả', 'Hôm nay', 'Tuần này', 'Tháng này'].map((range) {
                      return _buildChoiceChip(range, range, _dateRange, (v) => setState(() => _dateRange = range));
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  if (suppliers.isNotEmpty) ...[
                    _buildSectionTitle('Nhà cung cấp'),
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
                          hint: Text('Tất cả nhà cung cấp', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                          dropdownColor: Theme.of(context).dividerColor,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Tất cả nhà cung cấp')),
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
              child: const Text('Áp dụng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

  String _getStatusName(OrderStatus status) {
    switch (status) {
      case OrderStatus.notStarted:
        return 'Chưa bắt đầu';
      case OrderStatus.processing:
        return 'Đang xử lý';
      case OrderStatus.shipping:
        return 'Đang giao hàng';
      case OrderStatus.completed:
        return 'Hoàn tất';
      case OrderStatus.cancelled:
        return 'Đã hủy';
      case OrderStatus.failed:
        return 'Thất bại';
      case OrderStatus.resolving:
        return 'Đang giải quyết';
    }
  }
}
