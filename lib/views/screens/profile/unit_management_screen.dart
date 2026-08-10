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
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ExpansionTile(
                        title: Text(AppLocalizations.tr('metric_system'), style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(AppLocalizations.tr('metric_system_desc')),
                        trailing: Switch(
                          value: appConfig.metricEnabled,
                          onChanged: (val) => appConfig.toggleMetric(val),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ['m', 'cm', 'mm', 'km', 'kg', 'g', 'mg', 't', 'l', 'ml', 'm²', 'm³', 'kWh', 'W', 'bar'].map((uom) {
                                final isEnabled = appConfig.metricEnabled && !appConfig.disabledUoms.contains(uom);
                                return FilterChip(
                                  label: Text(uom),
                                  selected: isEnabled,
                                  onSelected: appConfig.metricEnabled
                                      ? (selected) => appConfig.toggleUomItem(uom, selected)
                                      : null,
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 1),
                      ExpansionTile(
                        title: Text(AppLocalizations.tr('imperial_system'), style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(AppLocalizations.tr('imperial_system_desc')),
                        trailing: Switch(
                          value: appConfig.imperialEnabled,
                          onChanged: (val) => appConfig.toggleImperial(val),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ['inch', 'ft', 'yd', 'mi', 'lb', 'oz', 'gal', 'qt', 'pt', 'sq ft', 'fl oz', 'cu ft', 'cu yd'].map((uom) {
                                final isEnabled = appConfig.imperialEnabled && !appConfig.disabledUoms.contains(uom);
                                return FilterChip(
                                  label: Text(uom),
                                  selected: isEnabled,
                                  onSelected: appConfig.imperialEnabled
                                      ? (selected) => appConfig.toggleUomItem(uom, selected)
                                      : null,
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section 2: Regional Packages
                _buildSectionHeader(AppLocalizations.tr('regional_conventions')),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: ['vi', 'en', 'ru', 'zh_CN', 'zh_TW', 'kp'].map((code) {
                      final isSelected = appConfig.activeRegionalUoms.contains(code);
                      final units = _getRegionalUnitsForCode(code);
                      final activeCount = units.where((u) => !appConfig.disabledUoms.contains(u)).length;

                      return ExpansionTile(
                        key: PageStorageKey('reg_$code'),
                        title: Text(_getRegionLabel(code), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('$activeCount / ${units.length} units ${isSelected ? '' : '(Disabled)'}'),
                        trailing: Checkbox(
                          value: isSelected,
                          onChanged: (val) {
                            if (val != null) _toggleRegionalUom(code, val);
                          },
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: units.map((uom) {
                                final isEnabled = isSelected && !appConfig.disabledUoms.contains(uom);
                                return FilterChip(
                                  label: Text(uom),
                                  selected: isEnabled,
                                  onSelected: isSelected
                                      ? (selected) => appConfig.toggleUomItem(uom, selected)
                                      : null,
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // Section 3: Active Units Grouped by Domain Categories
                _buildSectionHeader('Active Units by Category'),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: appConfig.uomListGroupedByCategory.entries.map((entry) {
                      final catName = entry.key;
                      final units = entry.value;
                      return ExpansionTile(
                        key: PageStorageKey('cat_$catName'),
                        title: Text(catName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${units.length} units active'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: units.map((uom) {
                                return Chip(
                                  label: Text(uom),
                                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // Section 4: Custom UoMs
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
                          subtitle: Text('Category: ${appConfig.getCategoryForUom(unit)}'),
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

  List<String> _getRegionalUnitsForCode(String code) {
    switch (code) {
      case 'vi':
        return [
          'Cái', 'Chiếc', 'Bộ', 'Cặp', 'Đôi', 'Hộp', 'Thùng', 'Gói', 'Túi', 'Bao', 'Lon', 'Chai', 'Bình', 'Két', 'Lô', 'Kiện', 'Cuộn', 'Tấm', 'Thanh', 'Vỉ', 'Viên', 'Cây', 'Lọ', 'Tuýp', 'Tệp', 'Bó', 'Ram', 'Quyển', 'Sấp', 'Tập', 'Khay', 'Kệ', 'Pallet', 'Container', 'Sọt', 'Rổ', 'Giỏ', 'Hũ', 'Can', 'Phuy',
          'Lần', 'Lượt', 'Chuyến', 'Ca', 'Công', 'Buổi', 'Suất', 'Vé', 'Hợp đồng', 'Dự án', 'Gói dịch vụ', 'Bước', 'Giai đoạn', 'Lần bảo trì', 'Lần kiểm tra', 'Mô-đun', 'Bài', 'Trận', 'Hiệp', 'Lượt xem', 'Lượt tải',
          'Ký', 'Lít', 'Mét', 'Mét vuông', 'Mét khối', 'Giờ', 'Ngày', 'Tháng', 'Năm'
        ];
      case 'en':
        return [
          'pcs', 'unit', 'box', 'case', 'carton', 'pack', 'package', 'bag', 'sack', 'can', 'tin', 'bottle', 'jar', 'crate', 'pallet', 'container', 'lot', 'batch', 'set', 'pair', 'couple', 'roll', 'spool', 'coil', 'sheet', 'panel', 'bar', 'rod', 'tube', 'vial', 'ampoule', 'tray', 'blister', 'bundle', 'ream', 'book', 'pad', 'bucket', 'drum', 'barrel', 'basket',
          'times', 'turn', 'trip', 'shift', 'man-day', 'man-hour', 'session', 'portion', 'ticket', 'pass', 'project', 'contract', 'service', 'step', 'phase', 'maintenance', 'inspection', 'module', 'lesson', 'match', 'view', 'download', 'event', 'subscription',
          'sec', 'min', 'hr', 'day', 'wk', 'mo', 'yr'
        ];
      case 'ru':
        return [
          'шт', 'кор', 'упак', 'пачка', 'пакет', 'мешок', 'бан', 'бут', 'флакон', 'ампула', 'ящик', 'палл', 'контейнер', 'лот', 'парти', 'компл', 'пара', 'рул', 'лист', 'панель', 'брус', 'труба', 'блистер', 'книга', 'ведро', 'бочка', 'канистра',
          'раз', 'очередь', 'рейс', 'смена', 'чел-день', 'чел-час', 'сеанс', 'порция', 'билет', 'абонемент', 'проект', 'контракт', 'услуга', 'этап', 'фаза', 'обслуживание', 'проверка', 'модуль', 'урок', 'просмотр', 'скачивание'
        ];
      case 'zh_CN':
        return [
          '个', '件', '只', '支', '台', '套', '双', '对', '盒', '箱', '包', '袋', '罐', '瓶', '桶', '批', '托盘', '集装箱', '卷', '张', '条', '根', '片', '板', '管', '托', '捆', '本', '册',
          '次', '趟', '班', '工', '人日', '人时', '场', '份', '张票', '套餐', '项目', '合同', '服务', '步骤', '阶段', '维护', '检查', '模块', '课', '次浏览', '次下载'
        ];
      case 'zh_TW':
        return [
          '個', '件', '隻', '支', '台', '套', '雙', '對', '盒', '箱', '包', '袋', '罐', '瓶', '桶', '批', '托盤', '集裝箱', '卷', '張', '條', '根', '片', '板', '管', '託', '綑', '本', '冊',
          '次', '趟', '班', '工', '人日', '人時', '場', '份', '張票', '套餐', '專案', '合約', '服務', '步驟', '階段', '維護', '檢查', '模組', '課', '次瀏覽', '次下載'
        ];
      case 'kp':
        return [
          '개', '점', '대', '세트', '켤레', '쌍', '갑', '상자', '포', '봉지', '통', '병', '바구니', '파렛트', '컨테이너', '로트', '배치', '롤', '장', '개비', '막대', '관', '묶음', '권', '드럼',
          '회', '차례', '교대', '인일', '인시', '세션', '인분', '티켓', '플랜', '프로젝트', '계약', '서비스', '단계', '정비', '점검', '모듈', '수업', '조회', '다운로드'
        ];
      default:
        return [];
    }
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
