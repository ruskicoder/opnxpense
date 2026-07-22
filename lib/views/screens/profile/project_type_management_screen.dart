import 'package:flutter/material.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';
import '../../../utils/project_type_helpers.dart';
import '../../../utils/ui_helpers.dart';

class ProjectTypeManagementScreen extends StatefulWidget {
  const ProjectTypeManagementScreen({super.key});

  @override
  State<ProjectTypeManagementScreen> createState() => _ProjectTypeManagementScreenState();
}

class _ProjectTypeManagementScreenState extends State<ProjectTypeManagementScreen> {
  void _showAddTypeDialog() {
    final nameController = TextEditingController();
    String selectedIconKey = 'shopping_bag';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                AppLocalizations.tr('add_custom_project_type'),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.tr('type_name_label'),
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      decoration: InputDecoration(
                        hintText: AppLocalizations.tr('type_name_hint'),
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.tr('select_icon_label'),
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: ProjectTypeHelpers.iconPalette.entries.map((entry) {
                          final isSelected = entry.key == selectedIconKey;
                          return InkWell(
                            onTap: () {
                              setModalState(() {
                                selectedIconKey = entry.key;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2) : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                size: 22,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(AppLocalizations.tr('cancel')),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      AppUI.showToast(context, AppLocalizations.tr('type_name_required_err'), type: ToastType.error);
                      return;
                    }
                    if (appConfig.projectTypeList.contains(name)) {
                      AppUI.showToast(
                        context,
                        AppLocalizations.tr('type_already_exists').replaceAll('{type}', name),
                        type: ToastType.warning,
                      );
                      return;
                    }
                    appConfig.addCustomProjectType(name, selectedIconKey);
                    Navigator.pop(dialogContext);
                  },
                  child: Text(AppLocalizations.tr('save_changes_btn')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppLocalizations.tr('project_type_management_title'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTypeDialog,
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.tr('add_custom_project_type')),
      ),
      body: ListenableBuilder(
        listenable: appConfig,
        builder: (context, child) {
          final defaultTypes = appConfig.defaultProjectTypesList;
          final customTypes = appConfig.customProjectTypes;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(AppLocalizations.tr('default_project_types')),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: defaultTypes.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final typeName = defaultTypes[index];
                      final iconData = ProjectTypeHelpers.getIconForType(typeName);
                      final label = ProjectTypeHelpers.getTypeLabel(context, typeName);
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(iconData, color: Theme.of(context).colorScheme.primary, size: 20),
                        ),
                        title: Text(
                          label,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(AppLocalizations.tr('custom_project_types')),
                customTypes.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Center(
                          child: Text(
                            AppLocalizations.tr('no_data_available'),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: customTypes.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final typeName = customTypes.keys.elementAt(index);
                            final iconKey = customTypes[typeName]!;
                            final iconData = ProjectTypeHelpers.getIconData(iconKey);

                            return ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(iconData, color: Theme.of(context).colorScheme.primary, size: 20),
                              ),
                              title: Text(
                                typeName,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                onPressed: () => appConfig.removeCustomProjectType(typeName),
                              ),
                            );
                          },
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}
