import 'package:flutter/material.dart';
import '../../../utils/ui_helpers.dart';
import '../../../main.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';
import '../../screens/profile/unit_management_screen.dart';
import '../../screens/profile/project_type_management_screen.dart';
import '../banners/snackbar_banner.dart';

class ProfileSettingsList extends StatefulWidget {
  const ProfileSettingsList({super.key});

  @override
  State<ProfileSettingsList> createState() => _ProfileSettingsListState();
}

class _ProfileSettingsListState extends State<ProfileSettingsList> {
  void _showCurrencyPicker() {
    final codeCtrl = TextEditingController(text: appConfig.currencyCode);
    final symCtrl = TextEditingController(text: appConfig.currencySymbol);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(AppLocalizations.tr('currency')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(labelText: AppLocalizations.tr('currency_code_hint')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: symCtrl,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(labelText: AppLocalizations.tr('currency_symbol_hint')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.tr('cancel')),
          ),
          TextButton(
            onPressed: () async {
              final code = codeCtrl.text.trim();
              final symbol = symCtrl.text.trim();
              if (code.isNotEmpty && symbol.isNotEmpty) {
                final oldCode = appConfig.currencyCode;
                Navigator.pop(context);
                if (oldCode != code) {
                  _promptCurrencyConversion(oldCode, code, symbol);
                } else {
                  await appConfig.setCurrency(code, symbol);
                  await projectController.saveCurrencyToDb(code, symbol);
                }
              } else {
                Navigator.pop(context);
              }
            },
            child: Text(AppLocalizations.tr('save')),
          ),
        ],
      ),
    );
  }
  void _showThemeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildThemeOption('system', AppLocalizations.tr('system_default')),
              _buildThemeOption('light', AppLocalizations.tr('theme_light')),
              _buildThemeOption('dark', AppLocalizations.tr('theme_dark')),
              _buildThemeOption('amoled', AppLocalizations.tr('theme_amoled')),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(String key, String label) {
    return ListTile(
      title: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
      trailing: appConfig.theme == key ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
      onTap: () async {
        await appConfig.setTheme(key);
        await projectController.saveThemeToDb(key);
        if (mounted) Navigator.pop(context);
      },
    );
  }

  String _getDefaultCurrencyForLanguage(String lang) {
    switch (lang) {
      case 'vi': return 'VND';
      case 'en': return 'USD';
      case 'kp': return 'KPW';
      case 'ru': return 'RUB';
      case 'zh_CN': return 'CNY';
      case 'zh_TW': return 'TWD';
      default: return 'USD';
    }
  }

  String _getDefaultSymbolForCurrency(String currency) {
    switch (currency) {
      case 'VND': return 'đ';
      case 'USD': return '\$';
      case 'KPW': return '₩';
      case 'RUB': return '₽';
      case 'CNY': return '¥';
      case 'TWD': return 'NT\$';
      default: return '\$';
    }
  }

  String _getLanguageDisplayName(String code) {
    final Map<String, String> languages = {
      'vi': 'Tiếng Việt',
      'en': 'English',
      'ru': 'Русский',
      'zh_CN': '简体中文 (Simplified Chinese)',
      'zh_TW': '繁體中文 (Traditional Chinese)',
      'kp': '조선말 (North Korean)',
    };
    return languages[code] ?? code;
  }

  Future<void> _handleLanguageChange(String newLang) async {
    final oldLang = appConfig.language;
    if (oldLang == newLang) return;

    await appConfig.setLanguage(newLang);
    await projectController.saveLanguageToDb(newLang);

    final targetCurrency = _getDefaultCurrencyForLanguage(newLang);
    final oldCurrency = appConfig.currencyCode;

    if (oldCurrency != targetCurrency) {
      if (mounted) {
        final bool? confirmSwitch = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Theme.of(context).cardColor,
            title: Text(AppLocalizations.tr('currency')),
            content: Text(AppLocalizations.tr('switch_currency_prompt')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppLocalizations.tr('cancel')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(AppLocalizations.tr('confirm')),
              ),
            ],
          ),
        );

        if (confirmSwitch == true) {
          final targetSymbol = _getDefaultSymbolForCurrency(targetCurrency);
          _promptCurrencyConversion(oldCurrency, targetCurrency, targetSymbol);
        }
      }
    }
  }

  void _showLanguagePicker() {
    final List<Map<String, String>> langs = [
      {'code': 'vi', 'name': 'Tiếng Việt'},
      {'code': 'en', 'name': 'English'},
      {'code': 'ru', 'name': 'Русский'},
      {'code': 'zh_CN', 'name': '简体中文 (Simplified Chinese)'},
      {'code': 'zh_TW', 'name': '繁體中文 (Traditional Chinese)'},
      {'code': 'kp', 'name': '조선말 (North Korean)'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: langs.map((l) {
              final code = l['code']!;
              final name = l['name']!;
              return ListTile(
                title: Text(name, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                trailing: appConfig.language == code ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
                onTap: () async {
                  Navigator.pop(context);
                  await _handleLanguageChange(code);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showJsonImportDialog() {
    final tc = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(AppLocalizations.tr('import_json')),
        content: TextField(
          controller: tc,
          maxLines: 6,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: AppLocalizations.tr('paste_json_hint'),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).dividerColor)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.tr('cancel'))),
          TextButton(
            onPressed: () async {
              final jsonStr = tc.text.trim();
              if (jsonStr.isNotEmpty) {
                try {
                  await projectController.importDatabaseJson(jsonStr);
                  if (mounted) Navigator.pop(context);
                  if (mounted) {
                    TopBanner.show(context, AppLocalizations.tr('import_success'));
                  }
                } catch (e) {
                  if (mounted) {
                    AppUI.showToast(context, AppLocalizations.tr('invalid_json_err'), type: ToastType.error);
                  }
                }
              }
            },
            child: Text(AppLocalizations.tr('import')),
          )
        ],
      ),
    );
  }

  void _promptCurrencyConversion(String oldCurrency, String targetCurrency, String targetSymbol) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(dialogContext).cardColor,
        title: Text(AppLocalizations.tr('currency_conversion_title')),
        content: Text(
          AppLocalizations.tr('currency_conversion_body')
              .replaceAll('{old}', oldCurrency)
              .replaceAll('{new}', targetCurrency),
          style: TextStyle(color: Theme.of(dialogContext).colorScheme.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final rootNav = Navigator.of(context, rootNavigator: true);
              Navigator.pop(dialogContext); // Close selection dialog
              _showLoadingDialog();
              try {
                await projectController.convertDefaultCurrencyOptionA(oldCurrency, targetCurrency);
                await appConfig.setCurrency(targetCurrency, targetSymbol);
                await projectController.saveCurrencyToDb(targetCurrency, targetSymbol);
              } catch (_) {}
              if (mounted) rootNav.pop(); // Close loading dialog safely
            },
            child: Text(AppLocalizations.tr('option_a_convert_all')),
          ),
          ElevatedButton(
            onPressed: () async {
              final rootNav = Navigator.of(context, rootNavigator: true);
              Navigator.pop(dialogContext); // Close selection dialog
              _showLoadingDialog();
              try {
                await projectController.convertDefaultCurrencyOptionB(oldCurrency, targetCurrency);
                await appConfig.setCurrency(targetCurrency, targetSymbol);
                await projectController.saveCurrencyToDb(targetCurrency, targetSymbol);
              } catch (_) {}
              if (mounted) rootNav.pop(); // Close loading dialog safely
            },
            child: Text(AppLocalizations.tr('option_b_convert_partial')),
          ),
        ],
      ),
    );
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(
              AppLocalizations.tr('converting_data'),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 24),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? iconColor,
    Color? titleColor,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor ?? Theme.of(context).colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing else const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFD1D5DB),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.tr('settings'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          _buildSectionHeader(AppLocalizations.tr('general_pref')),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                ListenableBuilder(
                  listenable: appConfig,
                  builder: (context, child) {
                    final isDark = appConfig.theme == 'dark' || appConfig.theme == 'amoled';
                    return _buildListTile(
                      icon: Icons.palette_outlined,
                      iconColor: const Color(0xFF38EF7D),
                      title: AppLocalizations.tr('theme'),
                      subtitle: appConfig.theme == 'system'
                          ? AppLocalizations.tr('system_default')
                          : (isDark ? AppLocalizations.tr('theme_dark') : AppLocalizations.tr('theme_light')),
                      onTap: _showThemeSelector,
                    );
                  },
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                ListenableBuilder(
                  listenable: appConfig,
                  builder: (context, child) {
                    return _buildListTile(
                      icon: Icons.language_outlined,
                      iconColor: const Color(0xFF38EF7D),
                      title: AppLocalizations.tr('language'),
                      subtitle: _getLanguageDisplayName(appConfig.language),
                      onTap: _showLanguagePicker,
                    );
                  }
                ),
              ],
            ),
          ),

          _buildSectionHeader(AppLocalizations.tr('financial_units')),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                ListenableBuilder(
                  listenable: appConfig,
                  builder: (context, child) {
                    return _buildListTile(
                      icon: Icons.currency_exchange_outlined,
                      iconColor: const Color(0xFF38EF7D),
                      title: AppLocalizations.tr('currency'),
                      subtitle: '${appConfig.currencyCode} (${appConfig.currencySymbol})',
                      onTap: _showCurrencyPicker,
                    );
                  }
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                ListenableBuilder(
                  listenable: appConfig,
                  builder: (context, child) {
                    final unitsCountLabel = AppLocalizations.tr(context, 'active_units_count')
                        .replaceAll('{count}', appConfig.uomList.length.toString());
                    return _buildListTile(
                      icon: Icons.architecture_outlined,
                      iconColor: const Color(0xFF38EF7D),
                      title: AppLocalizations.tr('uom'),
                      subtitle: unitsCountLabel,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UnitManagementScreen()),
                        );
                      },
                    );
                  },
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                ListenableBuilder(
                  listenable: appConfig,
                  builder: (context, child) {
                    return _buildListTile(
                      icon: Icons.category_outlined,
                      iconColor: const Color(0xFF38EF7D),
                      title: AppLocalizations.tr('project_type_management'),
                      subtitle: AppLocalizations.tr('project_type_management_title'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ProjectTypeManagementScreen()),
                        );
                      },
                    );
                  }
                ),
              ],
            ),
          ),

          _buildSectionHeader(AppLocalizations.tr('data_mgmt')),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                _buildListTile(
                  icon: Icons.download_outlined,
                  iconColor: const Color(0xFF38EF7D),
                  title: AppLocalizations.tr('export_json'),
                  subtitle: AppLocalizations.tr('export_json_desc'),
                  onTap: () async {
                    final jsonStr = await projectController.exportDatabaseJson();
                    if (!context.mounted) return;
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: Theme.of(dialogContext).cardColor,
                        title: Text(AppLocalizations.tr('export_json'), style: TextStyle(color: Theme.of(dialogContext).colorScheme.onSurface)),
                        content: SizedBox(
                          height: 300,
                          width: double.maxFinite,
                          child: SingleChildScrollView(
                            child: SelectableText(jsonStr, style: TextStyle(color: Theme.of(dialogContext).colorScheme.onSurface, fontSize: 12)),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(AppLocalizations.tr('close')))
                        ],
                      ),
                    );
                  },
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                _buildListTile(
                  icon: Icons.upload_outlined,
                  iconColor: const Color(0xFF38EF7D),
                  title: AppLocalizations.tr('import_json'),
                  subtitle: AppLocalizations.tr('import_json_desc'),
                  onTap: _showJsonImportDialog,
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                _buildListTile(
                  icon: Icons.delete_outline,
                  iconColor: Theme.of(context).colorScheme.error,
                  titleColor: Theme.of(context).colorScheme.error,
                  title: AppLocalizations.tr('clear_db'),
                  subtitle: AppLocalizations.tr('clear_db_confirm'),
                  trailing: const SizedBox.shrink(),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Theme.of(context).cardColor,
                        title: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
                            const SizedBox(width: 8),
                            Text(AppLocalizations.tr('confirm')),
                          ],
                        ),
                        content: Text(
                          AppLocalizations.tr('clear_db_confirm'),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              AppLocalizations.tr('cancel'),
                              style: TextStyle(
                                color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.error,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              await projectController.clearAllData();
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              final toastMsg = AppLocalizations.tr(context, 'db_cleared_success');
                              AppUI.showToast(context, toastMsg, type: ToastType.success);
                            },
                            child: Text(AppLocalizations.tr('delete')),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
