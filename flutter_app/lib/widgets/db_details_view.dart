import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class DbDetailsView extends StatelessWidget {
  final Map<String, dynamic> data;
  final Set<String> hideKeys;

  const DbDetailsView({
    super.key,
    required this.data,
    this.hideKeys = const {},
  });

  @override
  Widget build(BuildContext context) {
    final rows = _flatten(data, hideKeys: hideKeys);
    if (rows.isEmpty) {
      return Text('—',
          style:
              AppTextStyles.caption.copyWith(color: AppColors.mutedForeground));
    }

    return Column(
      children: rows.map((r) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  r.label,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.mutedForeground),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SelectableText(
                  r.value,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.foreground),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _Row {
  final String label;
  final String value;
  const _Row(this.label, this.value);
}

List<_Row> _flatten(
  Map<String, dynamic> data, {
  required Set<String> hideKeys,
}) {
  final out = <_Row>[];

  bool isEmptyValue(dynamic v) {
    if (v == null) return true;
    if (v is String) return v.trim().isEmpty || v.trim() == '—';
    if (v is num) return false;
    if (v is bool) return false;
    if (v is List) return v.isEmpty;
    if (v is Map) return v.isEmpty;
    return v.toString().trim().isEmpty;
  }

  void walk(dynamic v, String path) {
    if (v == null) return;

    if (v is Map) {
      final entries = v.entries.toList()
        ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));
      for (final e in entries) {
        final k = e.key.toString();
        if (hideKeys.contains(k)) continue;
        final next = path.isEmpty ? k : '$path.$k';
        walk(e.value, next);
      }
      return;
    }

    if (v is List) {
      // For lists of primitives, join. For objects, show count.
      final allLeaf =
          v.every((e) => e == null || e is String || e is num || e is bool);
      if (allLeaf) {
        final joined = v
            .map((e) => e?.toString() ?? '—')
            .where((s) => s.trim().isNotEmpty)
            .join(', ');
        if (joined.trim().isNotEmpty) out.add(_Row(path, joined));
        return;
      }
      out.add(_Row(path, '${v.length} item(s)'));
      return;
    }

    if (isEmptyValue(v)) return;
    out.add(_Row(path, v.toString()));
  }

  walk(data, '');
  // Remove any accidental empty labels
  return out
      .where((r) => r.label.trim().isNotEmpty && r.value.trim().isNotEmpty)
      .toList();
}
