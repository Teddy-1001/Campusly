import 'package:campusly/models/discussion_model.dart';
import 'package:flutter/material.dart';

import '../../../../config/app_colors.dart';

class DiscussionTypeFilter extends StatelessWidget {
  final DiscussionType? selectedType;
  final ValueChanged<DiscussionType?> onChanged;

  const DiscussionTypeFilter({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      _FilterItem(null, 'All'),
      _FilterItem(DiscussionType.poll, 'Polls'),
      _FilterItem(DiscussionType.reminder, 'Reminders'),
      _FilterItem(DiscussionType.classDiscussion, 'Class'),
      _FilterItem(DiscussionType.groupDiscussion, 'Groups'),
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = filters[index];
          final selected = selectedType == item.type;

          return GestureDetector(
            onTap: () => onChanged(item.type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                item.label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterItem {
  final DiscussionType? type;
  final String label;

  const _FilterItem(this.type, this.label);
}
