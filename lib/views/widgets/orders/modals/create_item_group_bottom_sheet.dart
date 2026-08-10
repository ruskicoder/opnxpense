import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/ui_helpers.dart';
import '../../../../services/app_localizations.dart';

class CreateItemGroupBottomSheet extends StatefulWidget {
  final Order order;
  final List<String> selectedItemIds;
  final ItemGroup? group;

  const CreateItemGroupBottomSheet({
    super.key,
    required this.order,
    required this.selectedItemIds,
    this.group,
  });

  @override
  State<CreateItemGroupBottomSheet> createState() => _CreateItemGroupBottomSheetState();
}

class _CreateItemGroupBottomSheetState extends State<CreateItemGroupBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  List<OrderExpense> _expenses = [];

  @override
  void initState() {
    super.initState();
    if (widget.group != null) {
      _nameController.text = widget.group!.name;
      _expenses = [
        ...widget.group!.addExpenses,
        ...widget.group!.subExpenses,
      ];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addExpense() {
    setState(() {
      _expenses.add(OrderExpense(
        name: '',
        value: 0,
        isPercentage: false,
        operant: '+',
      ));
    });
  }

  List<ItemGroup> cleanGroups(List<ItemGroup> groups, List<String> movedItemIds, {String? targetGroupId}) {
    List<ItemGroup> newGroups = [];
    for (var g in groups) {
      if (g.id == targetGroupId) {
        final newItemIds = {...g.itemIds, ...movedItemIds}.toList();
        newGroups.add(g.copyWith(itemIds: newItemIds));
      } else {
        final newItemIds = g.itemIds.where((id) => !movedItemIds.contains(id)).toList();
        if (newItemIds.isNotEmpty) {
          newGroups.add(g.copyWith(itemIds: newItemIds));
        }
      }
    }
    return newGroups;
  }

  void _saveGroup() async {
    if (_formKey.currentState!.validate()) {
      if (_nameController.text.trim().isEmpty) {
        AppUI.showToast(context, AppLocalizations.tr(context, 'group_name_required'), type: ToastType.warning);
        return;
      }
      
      final groupId = widget.group?.id ?? const Uuid().v4();
      
      final newGroup = ItemGroup(
        id: groupId,
        name: _nameController.text.trim(),
        itemIds: widget.selectedItemIds,
        addExpenses: _expenses.where((e) => e.operant == '+').toList(),
        subExpenses: _expenses.where((e) => e.operant == '-').toList(),
      );

      List<ItemGroup> cleanedGroups = cleanGroups(widget.order.groups, widget.selectedItemIds, targetGroupId: widget.group?.id);
      
      if (widget.group == null) {
        cleanedGroups.add(newGroup);
      } else {
        int idx = cleanedGroups.indexWhere((g) => g.id == groupId);
        if (idx != -1) {
          cleanedGroups[idx] = newGroup;
        } else {
          cleanedGroups.add(newGroup);
        }
      }

      final updatedOrder = widget.order.copyWith(
        groups: cleanedGroups,
      );

      await projectController.updateOrder(updatedOrder);
      await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.group == null
                      ? AppLocalizations.tr(context, 'create_item_group_title')
                      : AppLocalizations.tr(context, 'edit_item_group_title'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Flexible(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppLocalizations.tr(context, 'selected_items_count')
                          .replaceAll('{count}', widget.selectedItemIds.length.toString()),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      decoration: InputDecoration(
                        labelText: AppLocalizations.tr(context, 'group_name_label'),
                        filled: true,
                        fillColor: Theme.of(context).dividerColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? AppLocalizations.tr(context, 'group_name_required') : null,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.tr(context, 'group_expenses_label'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _addExpense,
                          icon: const Icon(Icons.add),
                          label: Text(AppLocalizations.tr(context, 'add_expense_btn')),
                        ),
                      ],
                    ),
                    ..._expenses.asMap().entries.map((entry) {
                      final i = entry.key;
                      final exp = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            DropdownButton<String>(
                              isDense: true,
                              value: exp.operant,
                              items: const [
                                DropdownMenuItem(value: '+', child: Text('+')),
                                DropdownMenuItem(value: '-', child: Text('-')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _expenses[i] = _expenses[i].copyWith(operant: val));
                              },
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                initialValue: exp.name,
                                decoration: InputDecoration(labelText: AppLocalizations.tr(context, 'expense_name_label'), isDense: true),
                                onChanged: (val) => _expenses[i] = _expenses[i].copyWith(name: val),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                initialValue: exp.value.toString(),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                                decoration: InputDecoration(labelText: AppLocalizations.tr(context, 'expense_value_label'), isDense: true),
                                onChanged: (val) => _expenses[i] = _expenses[i].copyWith(value: double.tryParse(val) ?? 0),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<bool>(
                              isDense: true,
                              value: exp.isPercentage,
                              items: [
                                DropdownMenuItem(value: false, child: Text(widget.order.currency, overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: true, child: const Text('%')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _expenses[i] = _expenses[i].copyWith(isPercentage: val));
                              },
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => _expenses.removeAt(i)),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _saveGroup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(AppLocalizations.tr(context, 'save_group_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
