import 'package:flutter/material.dart';



import '../core/constants/game_balance.dart';

import '../core/theme/app_colors.dart';

import '../core/theme/app_spacing.dart';

import '../core/theme/app_text_styles.dart';

import '../models/gem_type.dart';

import '../models/inventory_entry.dart';



/// 5열 저장소 그리드 + 하단 다이아 확장 행

class StorageGrid extends StatelessWidget {

  const StorageGrid({

    super.key,

    required this.columns,

    required this.rows,

    required this.items,

    required this.totalUsedSlots,

    required this.maxSlots,

    this.onItemTap,

    this.expansionDiamondCost,

    this.onBuyExpansion,

    this.canBuyExpansion = true,

  });



  final int columns;

  final int rows;

  final List<InventoryEntry> items;

  final int totalUsedSlots;

  final int maxSlots;

  final void Function(InventoryEntry item)? onItemTap;

  final int? expansionDiamondCost;

  final VoidCallback? onBuyExpansion;

  final bool canBuyExpansion;



  int get _slotCount => columns * rows;



  @override

  Widget build(BuildContext context) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [

        Text(

          '전체 $totalUsedSlots/$maxSlots칸 · 1칸당 최대 ${GameBalance.itemStackUnit}개(소비·재료)',

          style: AppTextStyles.caption,

        ),

        const SizedBox(height: AppSpacing.sm),

        GridView.builder(

          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(

            crossAxisCount: columns,

            crossAxisSpacing: AppSpacing.xs,

            mainAxisSpacing: AppSpacing.xs,

            childAspectRatio: 1,

          ),

          itemCount: _slotCount,

          itemBuilder: (context, index) {

            if (index < items.length) {

              return _ItemSlot(

                entry: items[index],

                onTap: onItemTap == null ? null : () => onItemTap!(items[index]),

              );

            }

            return const _EmptySlot();

          },

        ),

        if (expansionDiamondCost != null && onBuyExpansion != null) ...[

          const SizedBox(height: AppSpacing.md),

          Text('칸 확장 (5칸)', style: AppTextStyles.subtitle),

          const SizedBox(height: AppSpacing.xs),

          GridView.builder(

            shrinkWrap: true,

            physics: const NeverScrollableScrollPhysics(),

            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(

              crossAxisCount: columns,

              crossAxisSpacing: AppSpacing.xs,

              mainAxisSpacing: AppSpacing.xs,

              childAspectRatio: 1,

            ),

            itemCount: columns,

            itemBuilder: (context, index) => _ExpansionSlot(

              diamondCost: expansionDiamondCost!,

              enabled: canBuyExpansion,

              onTap: onBuyExpansion,

            ),

          ),

        ],

      ],

    );

  }

}



class _ItemSlot extends StatelessWidget {

  const _ItemSlot({required this.entry, this.onTap});



  final InventoryEntry entry;

  final VoidCallback? onTap;



  @override

  Widget build(BuildContext context) {

    final gemColor = switch (entry.kind) {
      ItemKind.oreShard || ItemKind.gem =>
        GemType.fromId(entry.key)?.rockColor,
      ItemKind.rewardBag => AppColors.scarletLight,
      _ => null,
    };



    return Material(

      color: AppColors.white,

      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),

      child: InkWell(

        onTap: onTap,

        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),

        child: Container(

          decoration: BoxDecoration(

            borderRadius: BorderRadius.circular(AppSpacing.borderRadius),

            border: Border.all(color: AppColors.scarletLight),

            color: gemColor?.withValues(alpha: 0.25),

          ),

          padding: const EdgeInsets.all(4),

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Text(

                _shortLabel(entry),

                style: AppTextStyles.caption.copyWith(

                  fontWeight: FontWeight.w700,

                  fontSize: 10,

                ),

                textAlign: TextAlign.center,

                maxLines: 2,

                overflow: TextOverflow.ellipsis,

              ),

              const SizedBox(height: 2),

              Text(

                'x${entry.quantity}',

                style: AppTextStyles.caption.copyWith(

                  color: AppColors.scarletDark,

                  fontSize: 10,

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }



  String _shortLabel(InventoryEntry entry) => switch (entry.kind) {
        ItemKind.rewardBag => entry.displayName.length > 6
            ? '가방'
            : entry.displayName,
        ItemKind.oreShard => '${GemType.fromId(entry.key)?.label ?? "?"}원석',
        ItemKind.gem => '${GemType.fromId(entry.key)?.label ?? "?"}보석',
        ItemKind.mbtiLetter => entry.key ?? '?',
        ItemKind.decor => '돌꾸',
        ItemKind.consumable => '소비',
        ItemKind.hat => '모자',
        ItemKind.weapon => '무기',
      };

}



class _EmptySlot extends StatelessWidget {

  const _EmptySlot();



  @override

  Widget build(BuildContext context) {

    return Container(

      decoration: BoxDecoration(

        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),

        border: Border.all(color: AppColors.scarletLight.withValues(alpha: 0.4)),

        color: AppColors.white.withValues(alpha: 0.5),

      ),

    );

  }

}



class _ExpansionSlot extends StatelessWidget {

  const _ExpansionSlot({

    required this.diamondCost,

    required this.enabled,

    this.onTap,

  });



  final int diamondCost;

  final bool enabled;

  final VoidCallback? onTap;



  @override

  Widget build(BuildContext context) {

    return Material(

      color: Colors.transparent,

      child: InkWell(

        onTap: enabled ? onTap : null,

        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),

        child: Container(

          decoration: BoxDecoration(

            borderRadius: BorderRadius.circular(AppSpacing.borderRadius),

            border: Border.all(

              color: enabled ? AppColors.scarlet : AppColors.scarletLight,

              style: BorderStyle.solid,

            ),

            color: AppColors.scarletLight.withValues(alpha: 0.2),

          ),

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Icon(

                Icons.add_rounded,

                color: enabled ? AppColors.scarlet : AppColors.scarletLight,

                size: 20,

              ),

              Text(

                '💎$diamondCost',

                style: AppTextStyles.caption.copyWith(

                  fontSize: 10,

                  color: enabled ? AppColors.scarletDark : AppColors.scarletLight,

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }

}

