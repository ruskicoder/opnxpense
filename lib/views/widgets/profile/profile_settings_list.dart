import 'package:flutter/material.dart';
import '../../../utils/ui_helpers.dart';
import '../../../main.dart';
import '../../../services/app_config.dart';
import '../../screens/profile/unit_management_screen.dart';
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
        title: const Text('Thiết lập tiền tệ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: const InputDecoration(labelText: 'Mã tiền tệ (VD: VND, USD)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: symCtrl,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: const InputDecoration(labelText: 'Kí hiệu hiển thị (VD: đ, \$)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              final code = codeCtrl.text.trim();
              final symbol = symCtrl.text.trim();
              if (code.isNotEmpty && symbol.isNotEmpty) {
                await appConfig.setCurrency(code, symbol);
                await projectController.saveCurrencyToDb(code, symbol);
              }
              Navigator.pop(context);
            },
            child: const Text('Lưu'),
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
              _buildThemeOption('system', 'Mặc định hệ thống'),
              _buildThemeOption('light', 'Giao diện Sáng'),
              _buildThemeOption('dark', 'Giao diện Tối'),
              _buildThemeOption('amoled', 'Giao diện AMOLED (Siêu tối)'),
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
        Navigator.pop(context);
      },
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Tiếng Việt'),
                trailing: appConfig.language == 'vi' ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
                onTap: () async {
                  await appConfig.setLanguage('vi');
                  await projectController.saveLanguageToDb('vi');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: appConfig.language == 'en' ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
                onTap: () async {
                  await appConfig.setLanguage('en');
                  await projectController.saveLanguageToDb('en');
                  Navigator.pop(context);
                },
              ),
            ],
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
        title: const Text('Nhập dữ liệu từ JSON'),
        content: TextField(
          controller: tc,
          maxLines: 6,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: 'Dán mã sao lưu JSON tại đây...',
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).dividerColor)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              final jsonStr = tc.text.trim();
              if (jsonStr.isNotEmpty) {
                try {
                  await projectController.importDatabaseJson(jsonStr);
                  Navigator.pop(context);
                  TopBanner.show(context, 'Nhập dữ liệu thành công!');
                } catch (e) {
                  AppUI.showToast(context, 'Lỗi định dạng JSON không hợp lệ!', type: ToastType.error);
                }
              }
            },
            child: const Text('Nhập'),
          )
        ],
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
            'Thiết lập & Cấu hình',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          _buildSectionHeader('Tùy chỉnh chung'),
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
                      title: 'Giao diện hiển thị',
                      subtitle: appConfig.theme == 'system' ? 'Mặc định hệ thống' : (isDark ? 'Giao diện Tối' : 'Giao diện Sáng'),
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
                      title: 'Ngôn ngữ / Language',
                      subtitle: appConfig.language == 'vi' ? 'Tiếng Việt' : 'English',
                      onTap: _showLanguagePicker,
                    );
                  }
                ),
              ],
            ),
          ),

          _buildSectionHeader('Tài chính & Đơn vị đo'),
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
                      title: 'Đơn vị tiền tệ',
                      subtitle: '${appConfig.currencyCode} (${appConfig.currencySymbol})',
                      onTap: _showCurrencyPicker,
                    );
                  }
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                ListenableBuilder(
                  listenable: appConfig,
                  builder: (context, child) {
                    return _buildListTile(
                      icon: Icons.architecture_outlined,
                      iconColor: const Color(0xFF38EF7D),
                      title: 'Quản lý Đơn vị đo (UoM)',
                      subtitle: '${appConfig.uomList.length} đơn vị có sẵn',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UnitManagementScreen()),
                        );
                      },
                    );
                  }
                ),
              ],
            ),
          ),

          _buildSectionHeader('Quản lý dữ liệu'),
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
                  title: 'Xuất cơ sở dữ liệu (JSON)',
                  subtitle: 'Sao lưu toàn bộ dữ liệu cấu trúc JSON',
                  onTap: () async {
                    final jsonStr = await projectController.exportDatabaseJson();
                    if (!mounted) return;
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: Theme.of(context).cardColor,
                        title: Text('Xuất dữ liệu thành công', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                        content: SizedBox(
                          height: 300,
                          width: double.maxFinite,
                          child: SingleChildScrollView(
                            child: SelectableText(jsonStr, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12)),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))
                        ],
                      ),
                    );
                  },
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                _buildListTile(
                  icon: Icons.upload_outlined,
                  iconColor: const Color(0xFF38EF7D),
                  title: 'Nhập dự án từ JSON',
                  subtitle: 'Nhập bản sao lưu JSON để khôi phục dữ liệu',
                  onTap: _showJsonImportDialog,
                ),
                Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor, indent: 56),
                _buildListTile(
                  icon: Icons.delete_outline,
                  iconColor: Theme.of(context).colorScheme.error,
                  titleColor: Theme.of(context).colorScheme.error,
                  title: 'Xóa toàn bộ dữ liệu',
                  subtitle: 'Đặt lại cơ sở dữ liệu SQLite về trống',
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
                            const Text('Xác nhận xóa'),
                          ],
                        ),
                        content: const Text(
                          'Bạn có chắc chắn muốn xóa toàn bộ dữ liệu (bao gồm tất cả dự án, đơn hàng, mặt hàng)? Hành động này không thể hoàn tác.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Hủy',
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
                              AppUI.showToast(context, 'Đã xóa toàn bộ dữ liệu thành công', type: ToastType.success);
                            },
                            child: const Text('Xóa tất cả'),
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
