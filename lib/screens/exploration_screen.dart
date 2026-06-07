import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../providers/rock_provider.dart';
import '../widgets/message_banner.dart';

/// 탐사 — 일꾼 고용·탐사 보내기·보상
class ExplorationScreen extends StatelessWidget {
  const ExplorationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('탐사', style: AppTextStyles.title.copyWith(color: AppColors.scarlet)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '보상: 원석 ${GameBalance.expeditionOreShardCount}개(랜덤) · '
          '돌멩이 ${GameBalance.expeditionPebblesMin}~${GameBalance.expeditionPebblesMax}개(랜덤) · '
          '알파벳 ${GameBalance.expeditionMbtiLetterChancePercent}%',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '탐사 완료 시 일꾼의 가방이 보관함으로 들어갑니다.',
          style: AppTextStyles.caption.copyWith(color: AppColors.scarletDark),
        ),
        const SizedBox(height: AppSpacing.md),
        if (rock.lastExplorationMessage != null)
          MessageBanner(message: rock.lastExplorationMessage!),
        FilledButton.icon(
          onPressed: rock.workers.length < GameBalance.maxWorkers
              ? () => context.read<RockProvider>().hireWorker()
              : null,
          icon: const Icon(Icons.person_add_rounded),
          label: Text('일꾼 고용 (${GameBalance.hireWorkerPebblesCost} 돌멩이)'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.scarlet,
            foregroundColor: AppColors.white,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (rock.workers.isEmpty)
          Text('아직 일꾼이 없어요. 위 버튼으로 고용하세요.', style: AppTextStyles.caption)
        else
          for (final worker in rock.workers)
            _WorkerCard(workerId: worker.id),
      ],
    );
  }
}

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({required this.workerId});

  final int workerId;

  String _formatRemaining(Duration left) {
    final total = left.inSeconds.clamp(0, 999999);
    final min = total ~/ 60;
    final sec = total % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final worker = rock.workers.firstWhere((w) => w.id == workerId);

    String status;
    if (worker.isExploring) {
      final left = worker.expeditionEndAt!.difference(DateTime.now());
      status = '탐사 중... ${_formatRemaining(left)} 남음';
    } else if (worker.hasFinishedExpedition) {
      status = '탐사 완료! 보상을 받으세요';
    } else {
      status = '대기 중';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('일꾼 #$workerId  Lv.${worker.level}', style: AppTextStyles.subtitle),
            const SizedBox(height: AppSpacing.xs),
            Text(status, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (worker.isIdle)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          context.read<RockProvider>().startExpedition(workerId),
                      child: const Text('탐사 보내기'),
                    ),
                  ),
                if (worker.hasFinishedExpedition)
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          context.read<RockProvider>().collectExpedition(workerId),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.scarlet),
                      child: const Text('보상 받기'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
