import '../../models/project_models.dart';
import '../project_controller_base.dart';

mixin ProjectMixin on ProjectControllerBase {
  /// Thêm một dự án mới vào SQLite
  Future<void> addProject(Project project) async {
    await db.saveProject(project);
    projectsList.add(project);
    notifyListeners();
  }

  /// Cập nhật thông tin dự án hiện có
  Future<void> updateProject(Project project) async {
    await db.saveProject(project);
    final index = projectsList.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      projectsList[index] = project;
      notifyListeners();
    }
  }

  /// Xóa dự án và các dữ liệu liên quan
  Future<void> deleteProject(String projectId) async {
    await db.deleteProject(projectId);
    projectsList.removeWhere((p) => p.id == projectId);
    ordersMap.remove(projectId);
    itemsMap.remove(projectId);
    paymentsMap.remove(projectId);
    notifyListeners();
  }

  // Các phương thức liên quan đến thành viên (member) không còn cần thiết
  // cho Standalone Utility App, nhưng để trống hoặc ném Exception
  // nếu có code cũ gọi đến. Ở đây ta loại bỏ chúng để tránh lỗi compile.
}
