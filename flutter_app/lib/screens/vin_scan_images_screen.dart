import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_card.dart';

class VinScanImagesScreen extends StatelessWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const VinScanImagesScreen({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final controller = PageController(
        initialPage: initialIndex.clamp(0, imageUrls.length - 1));

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Images',
                      style: AppTextStyles.h4.copyWith(color: Colors.white),
                    ),
                  ),
                  Text(
                    '${imageUrls.length}',
                    style: AppTextStyles.caption
                        .copyWith(color: Colors.white.withOpacity(0.75)),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: imageUrls.length,
                itemBuilder: (context, index) {
                  final url = imageUrls[index];
                  return InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Center(
                      child: CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.contain,
                        placeholder: (context, _) => const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                        errorWidget: (context, _, __) => Padding(
                          padding: const EdgeInsets.all(16),
                          child: AppCard(
                            backgroundColor: AppColors.card,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Failed to load image',
                                  style: AppTextStyles.labelLarge
                                      .copyWith(color: AppColors.destructive),
                                ),
                                const SizedBox(height: 8),
                                SelectableText(
                                  url,
                                  style: AppTextStyles.caption.copyWith(
                                      color: AppColors.mutedForeground),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              color: Colors.black,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: _ThumbStrip(
                urls: imageUrls,
                onTap: (i) => controller.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThumbStrip extends StatelessWidget {
  final List<String> urls;
  final ValueChanged<int> onTap;

  const _ThumbStrip({required this.urls, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final url = urls[index];
          return InkWell(
            onTap: () => onTap(index),
            borderRadius: BorderRadius.circular(10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: url,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                placeholder: (context, _) => Container(
                  width: 68,
                  height: 68,
                  color: Colors.white.withOpacity(0.08),
                ),
                errorWidget: (context, _, __) => Container(
                  width: 68,
                  height: 68,
                  color: Colors.white.withOpacity(0.08),
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image,
                      color: Colors.white70, size: 22),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
