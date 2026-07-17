import 'package:flutter/material.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';

class UnitManagementScreen extends StatefulWidget {
  const UnitManagementScreen({super.key});

  @override
  State<UnitManagementScreen> createState() => _UnitManagementScreenState();
}

class _UnitManagementScreenState extends State<UnitManagementScreen> {
  final TextEditingController _customUnitController = TextEditingController();

  void _addCustomUnit() {
    final text = _customUnitController.text.trim();
    if (text.isNotEmpty) {
      if (appConfig.uomList.contains(text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.tr('unit_already_exists').replaceAll('{unit}', text),
              style: TextStyle(color: Theme.of(context).colorScheme.onError),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      } else {
        appConfig.addCustomUom(text);
        _customUnitController.clear();
      }
    }
  }

  void _toggleRegionalUom(String langCode, bool selected) {
    final current = List<String>.from(appConfig.activeRegionalUoms);
    if (selected) {
      if (!current.contains(langCode)) {
        current.add(langCode);
      }
    } else {
      current.remove(langCode);
    }
    appConfig.setActiveRegionalUoms(current);
  }

  String _getRegionLabel(String code) {
    switch (code) {
      case 'vi':
        return AppLocalizations.tr(context, 'uom_region_vi');
      case 'en':
        return AppLocalizations.tr(context, 'uom_region_en');
      case 'ru':
        return AppLocalizations.tr(context, 'uom_region_ru');
      case 'zh_CN':
        return AppLocalizations.tr(context, 'uom_region_zh_CN');
      case 'zh_TW':
        return AppLocalizations.tr(context, 'uom_region_zh_TW');
      case 'kp':
        return AppLocalizations.tr(context, 'uom_region_kp');
      default:
        return code;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppLocalizations.tr('uom_list_title'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: appConfig,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section 1: Global Systems
                _buildSectionHeader(AppLocalizations.tr('global_meas_systems')),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(AppLocalizations.tr('metric_system'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(AppLocalizations.tr('metric_system_desc')),
                        value: appConfig.metricEnabled,
                        onChanged: (val) => appConfig.toggleMetric(val),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(AppLocalizations.tr('imperial_system'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(AppLocalizations.tr('imperial_system_desc')),
                        value: appConfig.imperialEnabled,
                        onChanged: (val) => appConfig.toggleImperial(val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section 2: Regional Packages
                _buildSectionHeader(AppLocalizations.tr('regional_conventions')),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: ['vi', 'en', 'ru', 'zh_CN', 'zh_TW', 'kp'].map((code) {
                      final isSelected = appConfig.activeRegionalUoms.contains(code);
                      return CheckboxListTile(
                        title: Text(_getRegionLabel(code), style: const TextStyle(fontWeight: FontWeight.w500)),
                        value: isSelected,
                        onChanged: (val) {
                          if (val != null) {
                            _toggleRegionalUom(code, val);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // Section 3: Custom UoMs
                _buildSectionHeader(AppLocalizations.tr('custom_units')),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customUnitController,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        decoration: InputDecoration(
                          hintText: AppLocalizations.tr('add_unit_hint'),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        onSubmitted: (_) => _addCustomUnit(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: _addCustomUnit,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.add, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (appConfig.customUoms.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(
                      child: Text(AppLocalizations.tr('no_custom_units_yet'), style: const TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: appConfig.customUoms.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final unit = appConfig.customUoms[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: ListTile(
                          title: Text(unit, style: const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: IconButton(
                            icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                            onPressed: () {
                              appConfig.removeCustomUom(unit);
                            },
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
