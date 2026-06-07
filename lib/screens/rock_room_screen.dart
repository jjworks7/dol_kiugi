import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../game/rock_room_game.dart';
import '../models/rock_shape.dart';
import '../providers/rock_provider.dart';
import '../services/firebase_service.dart';
import '../widgets/character_switch_sheet.dart';
import '../widgets/offline_banner.dart';
import '../widgets/status_hud.dart';

/// 메인 화면 — 돌이 있는 방
class RockRoomScreen extends StatefulWidget {
  const RockRoomScreen({super.key});

  @override
  State<RockRoomScreen> createState() => _RockRoomScreenState();
}

class _RockRoomScreenState extends State<RockRoomScreen> {
  late final RockRoomGame _game;

  @override
  void initState() {
    super.initState();
    _game = RockRoomGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rock = context.read<RockProvider>();
      rock.startGameLoopIfNeeded();
      _syncGame(rock);
    });
  }

  void _syncGame(RockProvider rock) {
    _game.syncRockState(
      rock.state,
      appliedGem: rock.appliedGem,
      shape: rock.rockShape ?? RockShape.squished1,
    );
  }

  void _showNotImplemented(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — 아직 기능이 구현되지 않았어요.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String? _combinedFeedback(RockProvider rock) {
    return rock.lastNutrientMessage ?? rock.lastActivityMessage;
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final firebase = FirebaseService.instance;
    final isOffline = !firebase.isOnline;

    _syncGame(rock);

    return Column(
      children: [
        if (isOffline) OfflineBanner(reason: firebase.offlineReason),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            0,
          ),
          child: Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => CharacterSwitchSheet.show(context),
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: const Text('캐릭터 변경'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.scarlet,
                side: const BorderSide(color: AppColors.scarletLight),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
              ),
            ),
          ),
        ),
        StatusHud(
          state: rock.state,
          nutrientCount: rock.nutrientCount,
          activityEnabled: rock.state.canPerformActivity,
          feedbackMessage: _combinedFeedback(rock),
          onUseNutrient: () => context.read<RockProvider>().useNutrient(),
          onActivity: (activity) {
            context.read<RockProvider>().performActivity(activity);
          },
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.scarletLight, width: 2),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GameWidget(game: _game),
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: _OverlayChipButton(
                        label: '돌꾸',
                        icon: Icons.palette_outlined,
                        onTap: () => _showNotImplemented('돌꾸'),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                      right: AppSpacing.md,
                      child: _RockBottomHud(
                        name: rock.rockName,
                        level: GameBalance.placeholderRockLevel,
                        exp: GameBalance.placeholderRockExp,
                        expMax: GameBalance.placeholderRockExpMax,
                        speechText:
                            rock.showSpeechBubble ? rock.bubbleText : null,
                      ),
                    ),
                    if (!rock.isAlive)
                      Container(
                        color: Colors.black.withValues(alpha: 0.35),
                        alignment: Alignment.center,
                        child: Text(
                          '돌이 휴면 상태\n상점에서 부활의 돌을 구매하세요',
                          style: AppTextStyles.subtitle.copyWith(
                            color: AppColors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 하단 고정 — 말풍선 + 닉네임/레벨/경험치
class _RockBottomHud extends StatelessWidget {
  const _RockBottomHud({
    required this.name,
    required this.level,
    required this.exp,
    required this.expMax,
    this.speechText,
  });

  final String name;
  final int level;
  final int exp;
  final int expMax;
  final String? speechText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _FixedSpeechSlot(text: speechText),
        const SizedBox(height: AppSpacing.xs),
        _RockInfoPanel(
          name: name,
          level: level,
          exp: exp,
          expMax: expMax,
        ),
      ],
    );
  }
}

/// 닉네임 패널 위 고정 말풍선 영역
class _FixedSpeechSlot extends StatelessWidget {
  const _FixedSpeechSlot({this.text});

  final String? text;

  static const _slotHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final hasText = text != null && text!.isNotEmpty;

    return Container(
      height: _slotHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        border: Border.all(
          color: hasText ? AppColors.scarlet : AppColors.scarletLight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.scarlet.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.chat_bubble_rounded,
            size: 14,
            color: hasText ? AppColors.scarlet : AppColors.scarletLight,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              hasText ? text! : '…',
              style: AppTextStyles.caption.copyWith(
                color: hasText ? AppColors.scarletDark : AppColors.textSecondary,
                fontWeight: hasText ? FontWeight.w600 : FontWeight.normal,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayChipButton extends StatelessWidget {
  const _OverlayChipButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.scarlet),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.scarletDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RockInfoPanel extends StatelessWidget {
  const _RockInfoPanel({
    required this.name,
    required this.level,
    required this.exp,
    required this.expMax,
  });

  final String name;
  final int level;
  final int exp;
  final int expMax;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        border: Border.all(color: AppColors.scarletLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 10, color: AppColors.rockBody),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  name,
                  style: AppTextStyles.subtitle.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                'Lv.$level',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.scarlet,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (exp / expMax).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: AppColors.scarletLight,
                    color: AppColors.scarlet,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '$exp/$expMax',
                style: AppTextStyles.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
