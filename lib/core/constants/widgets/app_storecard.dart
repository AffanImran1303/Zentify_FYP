import 'package:flutter/material.dart';
import 'package:zentify/core/constants/app_colors.dart';
import 'package:zentify/core/constants/app_sizes.dart';
import 'package:zentify/data/models/verified_stores.dart';

class StoreCard extends StatelessWidget {
  final VerifiedStore store;
  final bool isLarge;

  const StoreCard({
    super.key,
    required this.store,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    // Access the text theme once for cleaner code
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/store-details',
          arguments: store,
        );
      },
      child: Container(
        width: isLarge ? double.infinity : 160,
        height: isLarge ? 215 : 180,
        margin: isLarge
            ? const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0)
            : const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.r12),
          image: DecorationImage(
            image: NetworkImage(store.imageUrl),
            fit: BoxFit.cover,
          ),
          boxShadow: isLarge
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(isLarge ? 0.8 : 0.7),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isLarge) ...[
                    Align(
                      alignment: Alignment.topRight,
                      child: _buildBadge(context),
                    ),
                    const Spacer(),
                  ],
                  // TITLE: Using titleLarge with White color override
                  Text(
                    store.name,
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: isLarge ? 22 : 16, // Relative scaling
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // BODY: Using bodyMedium with White70 color override
                  Text(
                    store.location,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                      fontSize: isLarge ? 14 : 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          // RATING: Using bodySmall for minor details
                          Text(
                            store.rating.toString(),
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (isLarge)
                        const Icon(Icons.chevron_right,
                            color: Colors.white, size: 24),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Verified',
        // Using labelLarge for small UI tags/badges
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontSize: 10,
            ),
      ),
    );
  }
}