import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/currency_formatter.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';
import '../../widgets/projects/create_project_name_input_card.dart';
import '../../widgets/projects/create_project_budget_input_card.dart';

class EditProjectScreen extends StatefulWidget {
  final String projectId;
  const EditProjectScreen({super.key, required this.projectId});

  @override
  State<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends State<EditProjectScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _budgetController;

  late DateTime _startDate;
  late DateTime _endDate;
  late ProjectStatus _status;
  late String _type;

  Project? _project;

  @override
  void initState() {
    super.initState();
    _project = projectController.projects.firstWhere(
      (p) => p.id == widget.projectId,
    );

    _nameController = TextEditingController(text: _project!.name);
    _descriptionController = TextEditingController(text: _project!.description);
    _budgetController = TextEditingController(
      text: CurrencyInputFormatter.formatDouble(_project!.budget),
    );

    _startDate = _project!.startDate;
    _endDate = _project!.endDate;
    _status = _project!.status;
    _type = _project!.type;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _saveProject() {
    if (_formKey.currentState!.validate() && _project != null) {
      final updatedProject = _project!.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        budget:
            double.tryParse(
              _budgetController.text.replaceAll('.', '').replaceAll(',', ''),
            ) ??
            0.0,
        startDate: _startDate,
        endDate: _endDate,
        status: _status,
        type: _type,
        currency: appConfig.currencyCode,
      );

      projectController.updateProject(updatedProject);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_project == null) return const Scaffold();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Custom Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).dividerColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).colorScheme.onSurface, size: 20),
                        ),
                      ),
                      Text(
                        AppLocalizations.tr('edit_project'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                
                // Form Content
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CreateProjectNameInputCard(
                            nameController: _nameController,
                            descController: _descriptionController,
                            type: _type,
                            onTypeChanged: (val) {
                               if (val != null) setState(() => _type = val);
                            },
                          ),
                          const SizedBox(height: 16),
                          CreateProjectBudgetInputCard(
                            budgetController: _budgetController,
                            status: _status,
                            onStatusChanged: (val) {
                               if (val != null) setState(() => _status = val);
                            },
                            startDate: _startDate,
                            onStartDateTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _startDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: ColorScheme.dark(
                                        primary: Theme.of(context).colorScheme.primary,
                                        onPrimary: Colors.black,
                                        surface: Theme.of(context).cardColor,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (date != null) setState(() => _startDate = date);
                            },
                            endDate: _endDate,
                            onEndDateTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _endDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: ColorScheme.dark(
                                        primary: Theme.of(context).colorScheme.primary,
                                        onPrimary: Colors.black,
                                        surface: Theme.of(context).cardColor,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (date != null) setState(() => _endDate = date);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).padding.bottom > 0
              ? MediaQuery.of(context).padding.bottom
              : 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: _saveProject,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Theme.of(context).colorScheme.primary, Color(0xFF38EF7D)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save, color: Theme.of(context).colorScheme.onSurface, size: 24),
                    SizedBox(width: 10),
                    Text(
                      AppLocalizations.tr('update_project'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
