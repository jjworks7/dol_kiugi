import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/inventory_entry.dart';
import '../providers/rock_provider.dart';
import '../widgets/message_banner.dart';
import '../widgets/storage_grid.dart';

/// 가방 — 돌꾸 / 소비 / 모자 / 무기 / 재료
class BagScreen extends StatelessWidget {
  const BagScreen({super.key});

  static const _tabs = [
    (tab: BagTab.decor, label: '돌꾸'),
    (tab: BagTab.consumable, label: '소비'),
    (tab: BagTab.hat, label: '모자'),
    (tab: BagTab.weapon, label: '무기'),
    (tab: BagTab.material, label: '재료'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [for (final t in _tabs) Tab(text: t.label)],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final t in _tabs) _BagTabView(tab: t.tab, label: t.label),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BagTabView extends StatelessWidget {
  const _BagTabView({required this.tab, required this.label});

  final BagTab tab;
  final String label;

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final items = rock.inventoryFor(tab);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(label, style: AppTextStyles.title.copyWith(color: AppColors.scarlet)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${GameBalance.storageGridCols}열 × ${rock.inventoryGridRows}행 · '
          '${tab == BagTab.material || tab == BagTab.consumable ? "1칸당 최대 ${GameBalance.itemStackUnit}개" : "1칸당 1개"}',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        if (rock.lastBagMessage != null) MessageBanner(message: rock.lastBagMessage!),
        StorageGrid(
          columns: GameBalance.storageGridCols,
          rows: rock.inventoryGridRows,
          items: items,
          totalUsedSlots: rock.inventory.length,
          maxSlots: rock.maxInventorySlots,
          expansionDiamondCost: GameBalance.inventoryExpansionDiamondCost,
          canBuyExpansion:
              rock.diamonds >= GameBalance.inventoryExpansionDiamondCost,
          onBuyExpansion: () =>
              context.read<RockProvider>().buyInventoryExpansion(),
        ),
        if (items.isEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('$label 아이템이 없어요. 보관함에서 옮겨오세요.', style: AppTextStyles.caption),
        ],
      ],
    );
  }
}
