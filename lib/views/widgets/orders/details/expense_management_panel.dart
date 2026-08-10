import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/app_format.dart';
import '../../../../services/app_localizations.dart';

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
          currencyCode: widget.order.currency,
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
          currencyCode: widget.order.currency,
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
              AppLocalizations.tr(context, 'order_expenses'),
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
                label: Text(AppLocalizations.tr(context, 'add_expense_btn')),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...widget.order.expenses.asMap().entries.map((entry) {
          final index = entry.key;
          final expense = entry.value;
          final double evalVal = expense.evaluate(widget.order.goodsTotal);
          final String operantStr = expense.operant == '-' ? AppLocalizations.tr(context, 'sub_operant') : AppLocalizations.tr(context, 'add_operant');
          final String formattedEval = AppFormat.formatWithCodeAndSymbol(evalVal.abs(), widget.order.currency, AppFormat.getSymbol(widget.order.currency));
          final String subtitleText = expense.isPercentage
              ? '$operantStr: ${expense.value}% ($formattedEval)'
              : '$operantStr: ${AppFormat.formatWithCodeAndSymbol(expense.value, widget.order.currency, AppFormat.getSymbol(widget.order.currency))}';

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${expense.name} ${expense.isPercentage ? '(${expense.value}%)' : ''}'),
              subtitle: Text(subtitleText),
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
  final String currencyCode;
  final ValueChanged<OrderExpense> onSave;

  const _ExpenseEditorDialog({
    required this.initialExpense,
    required this.currencyCode,
    required this.onSave,
  });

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
      title: Text(widget.initialExpense.name.isEmpty
          ? AppLocalizations.tr(context, 'add_sub_expense_title')
          : AppLocalizations.tr(context, 'edit_sub_expense_title')),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: InputDecoration(labelText: AppLocalizations.tr(context, 'expense_name_label')),
                validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.tr(context, 'required_err') : null,
                onSaved: (v) => _name = v!.trim(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _operant,
                      items: [
                        DropdownMenuItem(
                          value: '+',
                          child: Text(
                            AppLocalizations.tr(context, 'add_operant'),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        DropdownMenuItem(
                          value: '-',
                          child: Text(
                            AppLocalizations.tr(context, 'sub_operant'),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                      onChanged: (v) { if (v != null) setState(() => _operant = v); },
                      decoration: InputDecoration(
                        labelText: AppLocalizations.tr(context, 'expense_type_label'),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<bool>(
                      isExpanded: true,
                      initialValue: _isPercentage,
                      items: [
                        DropdownMenuItem(
                          value: false,
                          child: Text(
                            widget.currencyCode,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        DropdownMenuItem(
                          value: true,
                          child: const Text('%'),
                        ),
                      ],
                      onChanged: (v) { if (v != null) setState(() => _isPercentage = v); },
                      decoration: InputDecoration(
                        labelText: AppLocalizations.tr(context, 'expense_unit_label'),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              TextFormField(
                initialValue: _value.toString(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: InputDecoration(labelText: AppLocalizations.tr(context, 'expense_value_label')),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return AppLocalizations.tr(context, 'required_err');
                  if (double.tryParse(v) == null) return AppLocalizations.tr(context, 'invalid_err');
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
          child: Text(AppLocalizations.tr(context, 'cancel')),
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
          child: Text(AppLocalizations.tr(context, 'save_uom_btn')),
        ),
      ],
    );
  }
}
