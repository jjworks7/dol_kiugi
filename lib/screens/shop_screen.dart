import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/shop_item.dart';
import '../providers/rock_provider.dart';

/// 상점 화면
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          '상점',
          style: AppTextStyles.title.copyWith(color: AppColors.scarlet),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '돌멩이와 다이아로 아이템을 구매하세요.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (rock.lastShopMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.scarletLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
            ),
            child: Text(
              rock.lastShopMessage!,
              style: AppTextStyles.body.copyWith(color: AppColors.scarletDark),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final item in ShopItem.values) ...[
          _ShopItemCard(
            item: item,
            canAfford: item.usesPebbles
                ? rock.pebbles >= item.price
                : rock.diamonds >= item.price,
            onBuy: () => context.read<RockProvider>().purchaseShopItem(item),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({
    required this.item,
    required this.canAfford,
    required this.onBuy,
  });

  final ShopItem item;
  final bool canAfford;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.scarletLight.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
              ),
              child: Icon(item.icon, color: AppColors.scarlet),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppTextStyles.subtitle),
                  const SizedBox(height: AppSpacing.xs),
                  Text(item.description, style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.priceLabel,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.scarlet,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: canAfford ? onBuy : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.scarlet,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.scarletLight,
              ),
              child: const Text('구매'),
            ),
          ],
        ),
      ),
    );
  }
}
