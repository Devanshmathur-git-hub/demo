import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class JsonViewer extends StatelessWidget {
  final dynamic value;
  final int depth;

  const JsonViewer({super.key, required this.value, this.depth = 0});

  @override
  Widget build(BuildContext context) {
    if (value == null) {
      return Text('—',
          style:
              AppTextStyles.caption.copyWith(color: AppColors.mutedForeground));
    }

    if (value is Map) {
      final entries = (value as Map).entries.toList()
        ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));
      return Column(
        children: entries.map((e) {
          final key = e.key.toString();
          final v = e.value;
          final isLeaf = v == null || v is String || v is num || v is bool;
          if (isLeaf) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      key,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.mutedForeground),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SelectableText(
                      v == null ? '—' : v.toString(),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.foreground),
                    ),
                  ),
                ],
              ),
            );
          }

          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.only(left: 12.0 + (depth * 6)),
              title: Text(key, style: AppTextStyles.labelMedium),
              subtitle: Text(
                v is List ? '${v.length} item(s)' : 'Object',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.mutedForeground),
              ),
              children: [
                const SizedBox(height: 6),
                JsonViewer(value: v, depth: depth + 1),
                const SizedBox(height: 6)
              ],
            ),
          );
        }).toList(),
      );
    }

    if (value is List) {
      final list = value as List;
      if (list.isEmpty) {
        return Text('—',
            style: AppTextStyles.caption
                .copyWith(color: AppColors.mutedForeground));
      }
      return Column(
        children: List.generate(list.length, (i) {
          final v = list[i];
          final isLeaf = v == null || v is String || v is num || v is bool;
          if (isLeaf) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text('#${i + 1}',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.mutedForeground)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SelectableText(
                      v == null ? '—' : v.toString(),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.foreground),
                    ),
                  ),
                ],
              ),
            );
          }

          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.only(left: 12.0 + (depth * 6)),
              title: Text('#${i + 1}', style: AppTextStyles.labelMedium),
              subtitle: Text(
                v is List ? '${v.length} item(s)' : 'Object',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.mutedForeground),
              ),
              children: [
                const SizedBox(height: 6),
                JsonViewer(value: v, depth: depth + 1),
                const SizedBox(height: 6)
              ],
            ),
          );
        }),
      );
    }

    return SelectableText(value.toString(),
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.foreground));
  }
}
