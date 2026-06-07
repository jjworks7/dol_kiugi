import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/rock_profile.dart';
import '../providers/rock_provider.dart';

/// 키우는 돌 캐릭터 전환 바텀시트
class CharacterSwitchSheet extends StatelessWidget {
  const CharacterSwitchSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.borderRadiusLg),
        ),
      ),
      builder: (_) => const CharacterSwitchSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '캐릭터 변경',
              style: AppTextStyles.subtitle.copyWith(color: AppColors.scarlet),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '키우는 돌을 선택하세요. (최대 ${GameBalance.maxRockSlots}마리)',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < GameBalance.maxRockSlots; i++)
                  _RockChip(
                    index: i,
                    profile: i < rock.rocks.length ? rock.rocks[i] : null,
                    selected: rock.activeRockIndex == i,
                    onTap: i < rock.rocks.length
                        ? () async {
                            await context.read<RockProvider>().switchActiveRock(i);
                            if (context.mounted) Navigator.of(context).pop();
                          }
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _RockChip extends StatelessWidget {
  const _RockChip({
    required this.index,
    required this.profile,
    required this.selected,
    this.onTap,
  });

  final int index;
  final RockProfile? profile;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final filled = profile != null;

    return Material(
      color: selected
          ? AppColors.scarletLight
          : AppColors.scarletWhite,
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        child: Container(
          width: 96,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
            border: Border.all(
              color: selected ? AppColors.scarlet : AppColors.scarletLight,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                filled ? Icons.circle : Icons.add,
                color: filled ? AppColors.rockBody : AppColors.scarletLight,
                size: 28,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                filled ? profile!.rockName : '비어 있음',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
