import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../cards/order_item_card.dart';
import '../../../screens/orders/edit_item_screen.dart';
import '../modals/create_item_group_bottom_sheet.dart';
import '../../../../utils/app_format.dart';
import '../../banners/snackbar_banner.dart';
import '../../../../services/app_localizations.dart';

class OrderItemsList extends StatefulWidget {
  final List<OrderItem> items;
  final Order order;

  const OrderItemsList({super.key, required this.items, required this.order});

  @override
  State<OrderItemsList> createState() => _OrderItemsListState();
}

class _OrderItemsListState extends State<OrderItemsList> {
  final Set<String> _selectedItemIds = {};
  int? _lastSelectedIndex;

  void _toggleSelection(String id, int index) {
    setState(() {
      if (_selectedItemIds.contains(id)) {
        _selectedItemIds.remove(id);
        _lastSelectedIndex = index;
      } else {
        if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.shiftLeft) ||
            HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.shiftRight)) {
          if (_lastSelectedIndex != null) {
            int minIdx = index < _lastSelectedIndex! ? index : _lastSelectedIndex!;
            int maxIdx = index > _lastSelectedIndex! ? index : _lastSelectedIndex!;
            for (int i = minIdx; i <= maxIdx; i++) {
              _selectedItemIds.add(widget.items[i].id);
            }
          } else {
            _selectedItemIds.add(id);
          }
        } else {
          _selectedItemIds.add(id);
        }
        _lastSelectedIndex = index;
      }
    });
  }

  void _selectAll(bool? select) {
    setState(() {
      if (select == true) {
        _selectedItemIds.addAll(widget.items.map((e) => e.id));
      } else {
        _selectedItemIds.clear();
      }
    });
  }

  void _deleteItem(OrderItem item) async {
    bool isWarning = widget.order.orderStatus == OrderStatus.completed;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isWarning ? '${AppLocalizations.tr('warning')}: ${AppLocalizations.tr('delete')}?' : AppLocalizations.tr('delete')),
        content: Text(isWarning ? AppLocalizations.tr('order_completed_edit_warn') : '${AppLocalizations.tr('delete_confirm')} ${item.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppLocalizations.tr('cancel'))),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(AppLocalizations.tr('delete'), style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await projectController.deleteItem(item.id);
      setState(() {
        _selectedItemIds.remove(item.id);
      });
    }
  }

  void _editItem(OrderItem item) async {
    if (widget.order.orderStatus == OrderStatus.completed) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(AppLocalizations.tr('warning')),
          content: Text(AppLocalizations.tr('order_completed_edit_warn')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppLocalizations.tr('cancel'))),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(AppLocalizations.tr('edit'), style: const TextStyle(color: Colors.orange))),
          ],
        ),
      );
      if (confirm != true) return;
    }
    
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditItemScreen(item: item, projectId: widget.order.projectId),
      ),
    );
  }

  void _createGroup() {
    if (_selectedItemIds.isEmpty) return;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateItemGroupBottomSheet(
        order: widget.order,
        selectedItemIds: _selectedItemIds.toList(),
      ),
    ).then((_) {
      setState(() {
        _selectedItemIds.clear();
      });
    });
  }

  void _ungroupSelectedItems() async {
    if (_selectedItemIds.isEmpty) return;

    List<ItemGroup> newGroups = [];
    for (var g in widget.order.groups) {
      final remainingItemIds = g.itemIds.where((id) => !_selectedItemIds.contains(id)).toList();
      if (remainingItemIds.isNotEmpty) {
        newGroups.add(g.copyWith(itemIds: remainingItemIds));
      }
    }

    final updatedOrder = widget.order.copyWith(groups: newGroups);
    await projectController.updateOrder(updatedOrder);
    await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);

    setState(() {
      _selectedItemIds.clear();
    });
    if (mounted) TopBanner.show(context, AppLocalizations.tr('ungroup_success'));
  }

  void _moveSelectedItemsToGroup() {
    if (_selectedItemIds.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.tr('move_to_group')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.order.groups.map((group) {
              return ListTile(
                title: Text(group.name),
                onTap: () async {
                  Navigator.pop(context);

                  List<ItemGroup> newGroups = [];
                  for (var g in widget.order.groups) {
                    var items = g.itemIds.where((id) => !_selectedItemIds.contains(id)).toList();
                    if (g.id == group.id) {
                      items = {...g.itemIds, ..._selectedItemIds}.toList();
                    }
                    if (items.isNotEmpty) {
                      newGroups.add(g.copyWith(itemIds: items));
                    }
                  }

                  final updatedOrder = widget.order.copyWith(groups: newGroups);
                  await projectController.updateOrder(updatedOrder);
                  await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);

                  if (!mounted) return;
                  setState(() {
                    _selectedItemIds.clear();
                  });
                  if (context.mounted) {
                    TopBanner.show(context, '${AppLocalizations.tr('moved_to_group_success')} ${group.name}');
                  }
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.tr('cancel')),
            ),
          ],
        );
      },
    );
  }

  void _editGroup(ItemGroup group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateItemGroupBottomSheet(
        order: widget.order,
        selectedItemIds: group.itemIds,
        group: group,
      ),
    );
  }

  void _deleteGroup(ItemGroup group) async {
    int index = widget.order.groups.indexOf(group);
    if (index == -1) return;
    
    bool isWarning = widget.order.orderStatus == OrderStatus.completed;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isWarning ? AppLocalizations.tr('delete_group_warning_title') : AppLocalizations.tr('delete')),
        content: Text(isWarning ? AppLocalizations.tr('delete_group_warning_content') : AppLocalizations.tr('delete_group_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppLocalizations.tr('cancel'))),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(AppLocalizations.tr('delete'), style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      final newGroups = List<ItemGroup>.from(widget.order.groups)..removeWhere((g) => g.id == group.id);
      final updatedOrder = widget.order.copyWith(groups: newGroups);
      await projectController.updateOrder(updatedOrder);
      await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final groupedItems = <ItemGroup, List<OrderItem>>{};
    final nonGroupedItems = <OrderItem>[];

    for (var group in widget.order.groups) {
      groupedItems[group] = widget.items.where((i) => group.itemIds.contains(i.id)).toList();
    }

    for (var item in widget.items) {
      bool inGroup = widget.order.groups.any((g) => g.itemIds.contains(item.id));
      if (!inGroup) {
        nonGroupedItems.add(item);
      }
    }

    bool allSelected = _selectedItemIds.length == widget.items.length && widget.items.isNotEmpty;

    // Selection compositions
    List<String> selectedGrouped = [];
    List<String> selectedUngrouped = [];
    Set<String> selectedGroupsIds = {};

    for (var itemId in _selectedItemIds) {
      bool isGrouped = false;
      for (var group in widget.order.groups) {
        if (group.itemIds.contains(itemId)) {
          selectedGrouped.add(itemId);
          selectedGroupsIds.add(group.id);
          isGrouped = true;
          break;
        }
      }
      if (!isGrouped) {
        selectedUngrouped.add(itemId);
      }
    }

    bool canEditGroups = widget.order.orderStatus != OrderStatus.completed &&
        widget.order.orderStatus != OrderStatus.cancelled &&
        widget.order.paymentStatus != PaymentStatus.completed &&
        widget.order.paymentStatus != PaymentStatus.cancelled;

    bool showCreateGroup = canEditGroups && _selectedItemIds.isNotEmpty && (selectedUngrouped.isNotEmpty || selectedGroupsIds.length >= 2);
    bool showUngroup = canEditGroups && _selectedItemIds.isNotEmpty && selectedGrouped.isNotEmpty;
    bool showMove = canEditGroups && _selectedItemIds.isNotEmpty && widget.order.groups.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${widget.items.length} ${AppLocalizations.tr('items_count')}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showCreateGroup)
                      TextButton.icon(
                        onPressed: _createGroup,
                        icon: const Icon(Icons.group_work_outlined),
                        label: Text(AppLocalizations.tr('group_work')),
                      ),
                    if (showMove)
                      TextButton.icon(
                        onPressed: _moveSelectedItemsToGroup,
                        icon: const Icon(Icons.drive_file_move_outlined),
                        label: Text(AppLocalizations.tr('move')),
                      ),
                    if (showUngroup)
                      TextButton.icon(
                        onPressed: _ungroupSelectedItems,
                        icon: const Icon(Icons.layers_clear_outlined),
                        label: Text(AppLocalizations.tr('ungroup')),
                      ),
                    Checkbox(
                      value: allSelected,
                      onChanged: _selectAll,
                      activeColor: Theme.of(context).colorScheme.primary,
                      checkColor: Theme.of(context).scaffoldBackgroundColor,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...groupedItems.entries.map((entry) {
          final group = entry.key;
          final groupItems = entry.value;
          
          double groupSubtotal = 0;
          for (var item in groupItems) {
            groupSubtotal += item.totalPrice;
          }
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          group.name,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canEditGroups) ...[
                            IconButton(
                              icon: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.primary),
                              onPressed: () => _editGroup(group),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(4),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _deleteGroup(group),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(4),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: groupItems.map((item) {
                      int globalIndex = widget.items.indexOf(item);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: OrderItemCard(
                          item: item,
                          orderCurrency: widget.order.currency,
                          isSelected: _selectedItemIds.contains(item.id),
                          onSelectChanged: (_) => _toggleSelection(item.id, globalIndex),
                          onEdit: () => _editItem(item),
                          onDelete: () => _deleteItem(item),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Display group addition expenses
                      ...group.addExpenses.map((exp) {
                        double val = exp.evaluate(groupSubtotal);
                        final String label = '${exp.name}${exp.isPercentage ? ' (${exp.value}%)' : ''}:';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('+ ${AppFormat.formatWithCodeAndSymbol(val, widget.order.currency, AppFormat.getSymbol(widget.order.currency))}', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                            ],
                          ),
                        );
                      }),
                      // Display group deduction expenses
                      ...group.subExpenses.map((exp) {
                        double val = exp.evaluate(groupSubtotal);
                        final String label = '${exp.name}${exp.isPercentage ? ' (${exp.value}%)' : ''}:';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('- ${AppFormat.formatWithCodeAndSymbol(val.abs(), widget.order.currency, AppFormat.getSymbol(widget.order.currency))}', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                            ],
                          ),
                        );
                      }),

                      if (group.addExpenses.isNotEmpty || group.subExpenses.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Divider(color: Theme.of(context).dividerColor),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.tr('group_total'),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            AppFormat.formatWithCodeAndSymbol(
                              group.calculateGroupTotal(groupSubtotal), 
                              widget.order.currency, 
                              AppFormat.getSymbol(widget.order.currency)
                            ),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        }),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: nonGroupedItems.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = nonGroupedItems[index];
            int globalIndex = widget.items.indexOf(item);
            return OrderItemCard(
              item: item,
              orderCurrency: widget.order.currency,
              isSelected: _selectedItemIds.contains(item.id),
              onSelectChanged: (_) => _toggleSelection(item.id, globalIndex),
              onEdit: () => _editItem(item),
              onDelete: () => _deleteItem(item),
            );
          },
        ),
      ],
    );
  }
}
