import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../models/project_models.dart';
import '../services/notification_service.dart';
import '../models/notification_models.dart';
import '../services/sqlite_service.dart';
import 'dart:async';

abstract class ProjectControllerBase extends ChangeNotifier {
  final SQLiteService db = SQLiteService();

  List<Project> projectsList = [];
  Map<String, List<Order>> ordersMap = {};
  Map<String, List<OrderItem>> itemsMap = {};
  Map<String, List<Payment>> paymentsMap = {};
  List<AppNotification> notifications = [];

  List<Project> get projects => projectsList;
  List<Order> get orders => ordersMap.values.expand((x) => x).toList();
  List<OrderItem> get items => itemsMap.values.expand((x) => x).toList();
  List<Payment> get payments => paymentsMap.values.expand((x) => x).toList();

  void addNotification(AppNotification notification) {
    notifications.insert(0, notification);
    notifyListeners();
    
    // Show a local pop-up notification
    NotificationService().showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000, // Unique ID
      title: notification.title,
      body: notification.body,
    );
  }

  /// Khởi tạo dữ liệu từ SQLite
  Future<void> initData() async {}

  /// Tìm kiếm projectId dựa trên orderId bằng cách duyệt qua map orders
  String? getProjectIdForOrder(String orderId) {
    for (var entry in ordersMap.entries) {
      if (entry.value.any((o) => o.id == orderId)) {
        return entry.key;
      }
    }
    return null;
  }
}
