import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/gem_type.dart';
import '../models/inventory_entry.dart';
import '../providers/rock_provider.dart';
import '../widgets/message_banner.dart';
import '../widgets/storage_grid.dart';

/// 합성 — 재련 / 합성 (재료 인벤토리 표시)
class SynthesisScreen extends StatelessWidget {
  const SynthesisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: '재련'),
              Tab(text: '합성'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _RefineTab(),
                _SynthesisTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialInventorySection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final materials = rock.inventoryFor(BagTab.material);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('재료 인벤토리', style: AppTextStyles.subtitle),
        const SizedBox(height: AppSpacing.xs),
        StorageGrid(
          columns: GameBalance.storageGridCols,
          rows: rock.inventoryGridRows,
          items: materials,
          totalUsedSlots: rock.inventory.length,
          maxSlots: rock.maxInventorySlots,
        ),
      ],
    );
  }
}

class _RefineTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final refineableGems =
        GemType.values.where((g) => rock.oreShardCountFor(g) > 0).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('재련', style: AppTextStyles.title.copyWith(color: AppColors.scarlet)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '같은 원석 조각 ${GameBalance.oreShardsToRefine}개 + 돌멩이 ${GameBalance.refinePebblesCost}개 → 온전한 보석',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        if (rock.lastSynthesisMessage != null)
          MessageBanner(message: rock.lastSynthesisMessage!),
        _MaterialInventorySection(),
        const SizedBox(height: AppSpacing.lg),
        Text('재련하기', style: AppTextStyles.subtitle),
        const SizedBox(height: AppSpacing.sm),
        if (refineableGems.isEmpty)
          Text('재료 칸에 원석 조각이 없어요.', style: AppTextStyles.caption)
        else
          for (final gem in refineableGems)
            _RefineCard(gem: gem),
      ],
    );
  }
}

class _RefineCard extends StatelessWidget {
  const _RefineCard({required this.gem});

  final GemType gem;

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final count = rock.oreShardCountFor(gem);
    final canRefine = count >= GameBalance.oreShardsToRefine &&
        rock.pebbles >= GameBalance.refinePebblesCost;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: gem.rockColor.withValues(alpha: 0.6),
          child: Text(gem.label, style: AppTextStyles.caption),
        ),
        title: Text('${gem.label} 원석 조각'),
        subtitle: Text('$count / ${GameBalance.oreShardsToRefine}개'),
        trailing: FilledButton(
          onPressed:
              canRefine ? () => context.read<RockProvider>().refineOreShards(gem) : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.scarlet,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          child: const Text('재련'),
        ),
      ),
    );
  }
}

class _SynthesisTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final gems = rock.inventory.where((e) => e.kind == ItemKind.gem).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('합성', style: AppTextStyles.title.copyWith(color: AppColors.scarlet)),
        const SizedBox(height: AppSpacing.xs),
        Text('보석을 사용해 돌의 색을 바꿉니다.', style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.md),
        if (rock.lastSynthesisMessage != null)
          MessageBanner(message: rock.lastSynthesisMessage!),
        _MaterialInventorySection(),
        const SizedBox(height: AppSpacing.lg),
        Text('색상 합성하기', style: AppTextStyles.subtitle),
        const SizedBox(height: AppSpacing.sm),
        if (gems.isEmpty)
          Text('재료 칸에 보석이 없어요. 재련 탭에서 만들어보세요.', style: AppTextStyles.caption)
        else
          for (final entry in gems)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      GemType.fromId(entry.key)?.rockColor ?? AppColors.rockBody,
                ),
                title: Text(entry.displayName),
                subtitle: Text('x${entry.quantity}'),
                trailing: TextButton(
                  onPressed: () {
                    final gem = GemType.fromId(entry.key);
                    if (gem != null) {
                      context.read<RockProvider>().synthesizeGem(gem);
                    }
                  },
                  child: const Text('합성'),
                ),
              ),
            ),
        if (rock.appliedGem != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            '현재 돌 색상: ${rock.appliedGem!.label}',
            style: AppTextStyles.caption.copyWith(color: AppColors.moodHigh),
          ),
        ],
      ],
    );
  }
}
