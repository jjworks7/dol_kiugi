import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../providers/rock_provider.dart';
import '../widgets/message_banner.dart';

/// 보관함 — 획득 아이템 임시 보관 (24시간)
class LockerScreen extends StatelessWidget {
  const LockerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('보관함', style: AppTextStyles.title.copyWith(color: AppColors.scarlet)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '탐사·재련 보상이 여기에 쌓입니다. 탭해서 가방 인벤토리로 옮기세요. '
          '(${GameBalance.lockerDuration.inHours}시간 보관)',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        if (rock.lastLockerMessage != null) MessageBanner(message: rock.lastLockerMessage!),
        if (rock.locker.isEmpty)
          Text('보관함이 비어 있어요.', style: AppTextStyles.caption)
        else
          for (final entry in rock.locker)
            Card(
              child: ListTile(
                title: Text('${entry.displayName} x${entry.quantity}'),
                trailing: const Icon(Icons.arrow_forward_rounded, size: 20),
                onTap: () => context.read<RockProvider>().claimFromLocker(entry),
              ),
            ),
      ],
    );
  }
}
