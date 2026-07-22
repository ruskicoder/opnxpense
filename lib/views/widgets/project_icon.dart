import 'package:flutter/material.dart';
import '../../models/project_models.dart';
import '../../utils/project_type_helpers.dart';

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
      iconData = ProjectTypeHelpers.getIconForType(type);
      color = Theme.of(context).colorScheme.primary;
      bgColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.12);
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
