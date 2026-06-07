import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/rock_profile.dart';
import '../providers/rock_provider.dart';
import 'home_shell.dart';
import 'rock_create_screen.dart';

/// 캐릭터(돌) 선택 — 로그인 후 첫 화면
class CharacterSelectScreen extends StatelessWidget {
  const CharacterSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final hasRocks = rock.rocks.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.scarletWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '캐릭터 선택',
                style: AppTextStyles.title.copyWith(color: AppColors.scarlet),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                hasRocks
                    ? '키우고 싶은 돌을 선택하세요.\n(최대 ${GameBalance.maxRockSlots}마리)'
                    : '최대 ${GameBalance.maxRockSlots}개의 돌을 키울 수 있어요.\n'
                        '첫 번째 칸의 + 버튼을 눌러 돌을 만들어 보세요.',
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: GameBalance.maxRockSlots,
                  itemBuilder: (context, index) {
                    final profile =
                        index < rock.rocks.length ? rock.rocks[index] : null;
                    final canAdd = profile == null &&
                        rock.rocks.length == index &&
                        rock.rocks.length < GameBalance.maxRockSlots;

                    return _RockSlotCard(
                      index: index,
                      profile: profile,
                      selected: profile != null && rock.activeRockIndex == index,
                      canAdd: canAdd,
                      onAdd: canAdd
                          ? () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const RockCreateScreen(),
                                ),
                              )
                          : null,
                      onSelect: profile != null
                          ? () => _selectRock(context, index)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectRock(BuildContext context, int index) async {
    await context.read<RockProvider>().switchActiveRock(index);
    if (!context.mounted) return;

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
    );
  }
}

class _RockSlotCard extends StatelessWidget {
  const _RockSlotCard({
    required this.index,
    required this.profile,
    required this.selected,
    required this.canAdd,
    this.onAdd,
    this.onSelect,
  });

  final int index;
  final RockProfile? profile;
  final bool selected;
  final bool canAdd;
  final VoidCallback? onAdd;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final isEmpty = profile == null;
    final borderColor = selected
        ? AppColors.scarlet
        : (canAdd ? AppColors.scarlet : AppColors.scarletLight);

    return Card(
      color: selected
          ? AppColors.scarletLight.withValues(alpha: 0.55)
          : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        side: BorderSide(
          color: borderColor,
          width: selected || canAdd ? 2.5 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onSelect ?? onAdd,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isEmpty) ...[
                Icon(
                  canAdd ? Icons.add_circle_outline : Icons.lock_outline,
                  size: 40,
                  color: canAdd ? AppColors.scarlet : AppColors.scarletLight,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  canAdd ? '돌 만들기' : '비어 있음',
                  style: AppTextStyles.caption.copyWith(
                    color: canAdd ? AppColors.scarlet : AppColors.textSecondary,
                    fontWeight: canAdd ? FontWeight.w700 : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                Icon(Icons.circle, size: 36, color: AppColors.rockBody),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  profile!.rockName,
                  style: AppTextStyles.subtitle.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  profile!.shape.label,
                  style: AppTextStyles.caption,
                ),
                if (selected) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '선택됨',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.scarlet,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
              const Spacer(),
              Text(
                '${index + 1}번',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
