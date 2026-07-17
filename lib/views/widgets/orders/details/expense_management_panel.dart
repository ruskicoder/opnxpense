import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/app_format.dart';

class ExpenseManagementPanel extends StatefulWidget {
  final Order order;
  const ExpenseManagementPanel({super.key, required this.order});

  @override
  State<ExpenseManagementPanel> createState() => _ExpenseManagementPanelState();
}

class _ExpenseManagementPanelState extends State<ExpenseManagementPanel> {
  void _editExpense(int index, OrderExpense expense) {
    showDialog(
      context: context,
      builder: (context) {
        return _ExpenseEditorDialog(
          initialExpense: expense,
          onSave: (edited) async {
            final newExpenses = List<OrderExpense>.from(widget.order.expenses);
            newExpenses[index] = edited;
            final updatedOrder = widget.order.copyWith(expenses: newExpenses);
            await projectController.updateOrder(updatedOrder);
            await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);
          },
        );
      },
    );
  }

  void _addExpense() {
    showDialog(
      context: context,
      builder: (context) {
        return _ExpenseEditorDialog(
          initialExpense: OrderExpense(name: '', value: 0, isPercentage: false, operant: '+'),
          onSave: (added) async {
            final newExpenses = List<OrderExpense>.from(widget.order.expenses)..add(added);
            final updatedOrder = widget.order.copyWith(expenses: newExpenses);
            await projectController.updateOrder(updatedOrder);
            await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);
          },
        );
      },
    );
  }

  void _deleteExpense(int index) async {
    final newExpenses = List<OrderExpense>.from(widget.order.expenses)..removeAt(index);
    final updatedOrder = widget.order.copyWith(expenses: newExpenses);
    await projectController.updateOrder(updatedOrder);
    await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);
  }

  @override
  Widget build(BuildContext context) {
    bool canEdit = widget.order.orderStatus != OrderStatus.completed &&
        widget.order.orderStatus != OrderStatus.cancelled &&
        widget.order.paymentStatus != PaymentStatus.completed &&
        widget.order.paymentStatus != PaymentStatus.cancelled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Phụ phí đơn hàng',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            if (canEdit)
              TextButton.icon(
                onPressed: _addExpense,
                icon: const Icon(Icons.add),
                label: const Text('Thêm phí'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...widget.order.expenses.asMap().entries.map((entry) {
          final index = entry.key;
          final expense = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${expense.name} ${expense.isPercentage ? '(${expense.value}%)' : ''}'),
              subtitle: Text('${expense.operant == '-' ? 'Trừ' : 'Cộng'}: ${AppFormat.currency(expense.isPercentage ? 0 : expense.value)}'),
              trailing: canEdit ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.primary),
                    onPressed: () => _editExpense(index, expense),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteExpense(index),
                  ),
                ],
              ) : null,
            ),
          );
        }),
      ],
    );
  }
}

class _ExpenseEditorDialog extends StatefulWidget {
  final OrderExpense initialExpense;
  final ValueChanged<OrderExpense> onSave;

  const _ExpenseEditorDialog({required this.initialExpense, required this.onSave});

  @override
  State<_ExpenseEditorDialog> createState() => _ExpenseEditorDialogState();
}

class _ExpenseEditorDialogState extends State<_ExpenseEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late double _value;
  late bool _isPercentage;
  late String _operant;

  @override
  void initState() {
    super.initState();
    _name = widget.initialExpense.name;
    _value = widget.initialExpense.value;
    _isPercentage = widget.initialExpense.isPercentage;
    _operant = widget.initialExpense.operant;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialExpense.name.isEmpty ? 'Thêm Phụ Phí' : 'Sửa Phụ Phí'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Tên phụ phí'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Bắt buộc' : null,
                onSaved: (v) => _name = v!.trim(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _operant,
                      items: const [
                        DropdownMenuItem(value: '+', child: Text('Cộng (+)')),
                        DropdownMenuItem(value: '-', child: Text('Trừ (-)')),
                      ],
                      onChanged: (v) { if (v != null) setState(() => _operant = v); },
                      decoration: const InputDecoration(labelText: 'Loại'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<bool>(
                      value: _isPercentage,
                      items: const [
                        DropdownMenuItem(value: false, child: Text('VND')),
                        DropdownMenuItem(value: true, child: Text('%')),
                      ],
                      onChanged: (v) { if (v != null) setState(() => _isPercentage = v); },
                      decoration: const InputDecoration(labelText: 'Đơn vị'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _value.toString(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: const InputDecoration(labelText: 'Giá trị'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Bắt buộc';
                  if (double.tryParse(v) == null) return 'Không hợp lệ';
                  return null;
                },
                onSaved: (v) => _value = double.parse(v!),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              Navigator.pop(context);
              widget.onSave(OrderExpense(
                name: _name,
                value: _value,
                isPercentage: _isPercentage,
                operant: _operant,
              ));
            }
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
