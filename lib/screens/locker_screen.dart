import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/inventory_entry.dart';
import '../providers/rock_provider.dart';
import '../widgets/locker_claim_dialogs.dart';
import '../widgets/message_banner.dart';
import '../widgets/storage_grid.dart';

/// 보관함 — 획득 아이템 임시 보관 (24시간)
class LockerScreen extends StatelessWidget {
  const LockerScreen({super.key});

  void _onItemTap(BuildContext context, InventoryEntry entry) {
    final rock = context.read<RockProvider>();
    if (entry.isRewardBag) {
      showRewardBagDialog(context, bag: entry);
      return;
    }
    rock.claimFromLocker(entry);
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '보관함',
                style: AppTextStyles.title.copyWith(color: AppColors.scarlet),
              ),
            ),
            if (rock.locker.isNotEmpty)
              FilledButton.icon(
                onPressed: () => showClaimAllDialog(context),
                icon: const Icon(Icons.download_done_rounded, size: 18),
                label: const Text('전체받기'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.scarlet,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '탐사 보상은 가방 한 칸으로 보관돼요. 가방을 탭하면 내용을 확인하고 수령할 수 있어요. '
          '(${GameBalance.lockerDuration.inHours}시간 보관)',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        if (rock.lastLockerMessage != null)
          MessageBanner(message: rock.lastLockerMessage!),
        StorageGrid(
          columns: GameBalance.storageGridCols,
          rows: rock.lockerGridRows,
          items: rock.locker,
          totalUsedSlots: rock.locker.length,
          maxSlots: rock.maxLockerSlots,
          onItemTap: (entry) => _onItemTap(context, entry),
          expansionDiamondCost: GameBalance.lockerExpansionDiamondCost,
          canBuyExpansion: rock.diamonds >= GameBalance.lockerExpansionDiamondCost,
          onBuyExpansion: () => context.read<RockProvider>().buyLockerExpansion(),
        ),
        if (rock.locker.isEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('보관함이 비어 있어요.', style: AppTextStyles.caption),
        ],
      ],
    );
  }
}
