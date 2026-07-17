import '../../models/project_models.dart';
import '../project_controller_base.dart';
import 'order_mixin.dart';

mixin ItemMixin on ProjectControllerBase, OrderMixin {
  List<OrderItem> getItemsForOrder(String orderId) {
    return items.where((i) => i.orderId == orderId).toList();
  }

  Future<void> addItemToOrder(OrderItem item, {String? projectId}) async {
    projectId ??= getProjectIdForOrder(item.orderId);
    if (projectId == null) return;

    await db.saveItem(item);
    
    if (itemsMap[projectId] == null) {
      itemsMap[projectId] = [];
    }
    itemsMap[projectId]!.add(item);
    
    await recalculateOrderTotal(projectId, item.orderId);
    notifyListeners();
  }

  Future<void> updateItem(OrderItem item) async {
    String? projectId = getProjectIdForOrder(item.orderId);
    if (projectId == null) return;

    await db.saveItem(item);

    if (itemsMap[projectId] != null) {
      final index = itemsMap[projectId]!.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        itemsMap[projectId]![index] = item;
      }
    }

    await recalculateOrderTotal(projectId, item.orderId);
    notifyListeners();
  }

  Future<void> deleteItem(String itemId) async {
    try {
      var item = items.firstWhere((i) => i.id == itemId);
      String? projectId = getProjectIdForOrder(item.orderId);
      if (projectId == null) return;

      await db.deleteItem(itemId);

      itemsMap[projectId]?.removeWhere((i) => i.id == itemId);

      await recalculateOrderTotal(projectId, item.orderId);
      notifyListeners();
    } catch (_) {
      // Item not found in local memory
    }
  }
}
