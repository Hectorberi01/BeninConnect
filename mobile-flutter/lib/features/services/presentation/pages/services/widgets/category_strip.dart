import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/presentation/mappers/category_icons.dart';
import 'package:flutter/material.dart';

/// Catégories principales en rangée horizontale.
class CategoryStrip extends StatelessWidget {
  const CategoryStrip({super.key, required this.categories, required this.onSelected});

  final List<ServiceCategory> categories;
  final ValueChanged<ServiceCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 116,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          return Semantics(
            button: true,
            label: category.name,
            child: InkWell(
              onTap: () => onSelected(category),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 92,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border, width: 0.5),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: colors.primaryLight, shape: BoxShape.circle),
                      child: Icon(CategoryIcons.of(category.icon), color: colors.primary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      category.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(color: colors.text, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
