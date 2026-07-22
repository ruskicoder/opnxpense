import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';
import '../../widgets/projects/create_project_name_input_card.dart';
import '../../widgets/projects/create_project_budget_input_card.dart';
import '../../widgets/projects/create_project_bottom_bar.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _budgetController = TextEditingController();

  ProjectStatus _status = ProjectStatus.inProgress;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  late String _type;

  @override
  void initState() {
    super.initState();
    _type = appConfig.projectTypeList.isNotEmpty ? appConfig.projectTypeList.first : 'Mua sắm & Cung ứng';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _saveProject() {
    if (_formKey.currentState!.validate()) {
      final newProject = Project(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        budget:
            double.tryParse(
              _budgetController.text.replaceAll('.', '').replaceAll(',', ''),
            ) ??
            0.0,
        currency: appConfig.currencyCode,
        startDate: _startDate,
        endDate: _endDate,
        status: _status,
        type: _type,
      );

      projectController.addProject(newProject);
      Navigator.pop(context);
    }
  }



  @override
  Widget build(BuildContext context) {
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
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).colorScheme.onSurface, size: 20),
                        ),
                      ),
                      Text(
                        AppLocalizations.tr('add_new_project'),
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
                            descController: _descController,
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
                                      colorScheme: ColorScheme.light(
                                        primary: Color(0xFF11998E),
                                        onPrimary: Theme.of(context).colorScheme.onSurface,
                                        onSurface: Colors.black,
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
                                      colorScheme: ColorScheme.light(
                                        primary: Color(0xFF11998E),
                                        onPrimary: Theme.of(context).colorScheme.onSurface,
                                        onSurface: Colors.black,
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
      bottomNavigationBar: CreateProjectBottomBar(onSave: _saveProject),
    );
  }
}
