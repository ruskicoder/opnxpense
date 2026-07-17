import 'package:flutter/material.dart';
import '../../models/project_models.dart';

class ProjectIcon extends StatelessWidget {
  final String type;
  final ProjectStatus status;
  final double size;

  const ProjectIcon({
    super.key,
    required this.type,
    this.status = ProjectStatus.inProgress,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color color;
    Color bgColor;

    bool isClosed =
        status == ProjectStatus.completed || status == ProjectStatus.cancelled;

    if (isClosed) {
      iconData = Icons.archive_outlined;
      color = Colors.black54;
      bgColor = const Color(0xFFE0E0E0);
    } else {
      switch (type) {
        case 'Xây dựng':
          iconData = Icons.construction;
          color = const Color(0xFFFF9800);
          bgColor = const Color(0xFFFFF3E0);
          break;
        case 'Sự kiện':
          iconData = Icons.event;
          color = const Color(0xFFE91E63);
          bgColor = const Color(0xFFFCE4EC);
          break;
        case 'Phần mềm':
          iconData = Icons.computer;
          color = const Color(0xFF2196F3);
          bgColor = const Color(0xFFE3F2FD);
          break;
        case 'Sản xuất':
          iconData = Icons.precision_manufacturing;
          color = const Color(0xFF9C27B0);
          bgColor = const Color(0xFFF3E5F5);
          break;
        case 'Đi chợ':
          iconData = Icons.shopping_cart_outlined;
          color = const Color(0xFFFF5722);
          bgColor = const Color(0xFFFBE9E7);
          break;
        case 'Mua sắm':
          iconData = Icons.checkroom_outlined;
          color = const Color(0xFF00BCD4);
          bgColor = const Color(0xFFE0F7FA);
          break;
        case 'Khác':
        default:
          iconData = Icons.memory;
          color = const Color(0xFF6FC24B);
          bgColor = const Color(0xFFE8F5E9);
          break;
      }
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(iconData, color: color, size: size * 0.5),
    );
  }
}
