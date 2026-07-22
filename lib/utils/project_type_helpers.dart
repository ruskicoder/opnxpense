import 'package:flutter/material.dart';
import '../services/app_config.dart';
import '../services/app_localizations.dart';

class ProjectTypeHelpers {
  static const Map<String, IconData> iconPalette = {
    'shopping_bag': Icons.shopping_bag_outlined,
    'construction': Icons.construction,
    'computer': Icons.computer,
    'precision_manufacturing': Icons.precision_manufacturing,
    'campaign': Icons.campaign_outlined,
    'local_shipping': Icons.local_shipping_outlined,
    'build': Icons.build_outlined,
    'home': Icons.home_outlined,
    'category': Icons.category_outlined,
    'devices': Icons.devices,
    'memory': Icons.memory,
    'event': Icons.event,
    'work': Icons.work_outline,
    'storefront': Icons.storefront_outlined,
    'factory': Icons.factory_outlined,
    'warehouse': Icons.warehouse_outlined,
    'restaurant': Icons.restaurant,
    'palette': Icons.palette_outlined,
    'fitness_center': Icons.fitness_center,
    'school': Icons.school_outlined,
    'medical_services': Icons.medical_services_outlined,
    'directions_car': Icons.directions_car_outlined,
    'flight': Icons.flight,
    'science': Icons.science_outlined,
  };

  static IconData getIconData(String iconKey) {
    return iconPalette[iconKey] ?? Icons.category_outlined;
  }

  static IconData getIconForType(String typeName) {
    final iconKey = appConfig.getIconKeyForType(typeName);
    return getIconData(iconKey);
  }

  static String getTypeLabel(BuildContext context, String typeName) {
    switch (typeName) {
      case 'Procurement & Sourcing':
      case 'Mua sắm & Cung ứng':
        return AppLocalizations.tr(context, 'project_type_procurement');
      case 'Construction & Renovation':
      case 'Xây dựng & Sửa chữa':
        return AppLocalizations.tr(context, 'project_type_construction');
      case 'Technology & IT':
      case 'Công nghệ & IT':
        return AppLocalizations.tr(context, 'project_type_tech_it');
      case 'Manufacturing & Industrial':
      case 'Sản xuất & Gia công':
        return AppLocalizations.tr(context, 'project_type_manufacturing');
      case 'Events & Marketing':
      case 'Sự kiện & Marketing':
        return AppLocalizations.tr(context, 'project_type_events_mkt');
      case 'Logistics & Supply':
      case 'Vận tải & Kho vận':
        return AppLocalizations.tr(context, 'project_type_logistics');
      case 'Maintenance & Machinery':
      case 'Bảo trì & Thiết bị':
        return AppLocalizations.tr(context, 'project_type_maintenance');
      case 'Personal & Household':
      case 'Cá nhân & Gia đình':
        return AppLocalizations.tr(context, 'project_type_personal');
      case 'General & Other':
      case 'Khác':
        return AppLocalizations.tr(context, 'project_type_other');
      default:
        return typeName;
    }
  }
}
