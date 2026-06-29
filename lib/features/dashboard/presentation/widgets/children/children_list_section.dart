import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/models/child_model.dart';
import '../common/section_header.dart';
import 'child_vertical_card.dart';

/// Section list anak di halaman dashboard.
class ChildrenListSection extends StatelessWidget {
  final List<ChildModel> children;
  final ValueChanged<String> onChildTap;
  final ValueChanged<String> onEdit;
  final ValueChanged<ChildModel> onDelete;
  final VoidCallback onAddChild;

  const ChildrenListSection({
    super.key,
    required this.children,
    required this.onChildTap,
    required this.onEdit,
    required this.onDelete,
    required this.onAddChild,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(label: 'ANAKKU', accentColor: AppColors.primary),
        const SizedBox(height: 14),
        ...children.map(
          (child) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ChildVerticalCard(
              child: child,
              onTap: () => onChildTap(child.id),
            ),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onAddChild,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.5), style: BorderStyle.solid),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Text('Tambah Anak', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}