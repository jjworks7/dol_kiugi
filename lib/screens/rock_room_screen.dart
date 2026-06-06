import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../game/rock_room_game.dart';
import '../providers/rock_provider.dart';
import '../services/firebase_service.dart';
import '../widgets/activity_panel.dart';
import '../widgets/offline_banner.dart';
import '../widgets/speech_bubble.dart';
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
      _game.syncRockState(rock.state, appliedGem: rock.appliedGem);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final firebase = FirebaseService.instance;
    final isOffline = !firebase.isOnline;

    _game.syncRockState(rock.state, appliedGem: rock.appliedGem);

    return Column(
      children: [
        if (isOffline) OfflineBanner(reason: firebase.offlineReason),
        StatusHud(state: rock.state),
        if (rock.showSpeechBubble) ...[
          SpeechBubble(text: rock.bubbleText!),
          const SizedBox(height: AppSpacing.sm),
        ],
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
                  children: [
                    GameWidget(game: _game),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.circle, size: 10, color: AppColors.rockBody),
              const SizedBox(width: AppSpacing.sm),
              Text('${rock.rockName}의 방', style: AppTextStyles.subtitle),
              const Spacer(),
              if (rock.state.isPeakCondition)
                Text(
                  '✨ 최상 컨디션',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.moodHigh,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: ActivityPanel(
            enabled: rock.state.canPerformActivity,
            feedbackMessage: rock.lastActivityMessage,
            onActivity: (activity) {
              context.read<RockProvider>().performActivity(activity);
            },
          ),
        ),
      ],
    );
  }
}
