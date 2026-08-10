import 'package:flutter/material.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../../services/app_config.dart';
import '../../../../services/app_localizations.dart';
import '../../../../utils/project_type_helpers.dart';
import '../../../../utils/ui_helpers.dart';

class CreateProjectNameInputCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController descController;
  final String type;
  final ValueChanged<String?> onTypeChanged;

  const CreateProjectNameInputCard({
    super.key,
    required this.nameController,
    required this.descController,
    required this.type,
    required this.onTypeChanged,
  });

  void _showAddCustomTypeDialog(BuildContext context) {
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
                    onTypeChanged(name);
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

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      title: AppLocalizations.tr(context, 'general_info_section'),
      icon: Icons.info_outline,
      child: Column(
        children: [
          TextFormField(
            controller: nameController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: AppLocalizations.tr(context, 'project_name_label'),
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            validator: (val) => val == null || val.isEmpty
                ? AppLocalizations.tr(context, 'project_name_required_err')
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: descController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: AppLocalizations.tr(context, 'desc_label'),
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: appConfig,
            builder: (context, child) {
              final typesList = appConfig.projectTypeList;
              final selectedValue = typesList.contains(type) ? type : (typesList.isNotEmpty ? typesList.first : null);

              return DropdownButtonFormField<String>(
                initialValue: selectedValue,
                dropdownColor: Theme.of(context).cardColor,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  labelText: AppLocalizations.tr(context, 'project_type_label'),
                  labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                items: [
                  ...typesList.map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Row(
                        children: [
                          Icon(
                            ProjectTypeHelpers.getIconForType(t),
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(ProjectTypeHelpers.getTypeLabel(context, t)),
                        ],
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: '__ADD_CUSTOM__',
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.tr('add_custom_type_option'),
                          style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val == '__ADD_CUSTOM__') {
                    _showAddCustomTypeDialog(context);
                  } else {
                    onTypeChanged(val);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
