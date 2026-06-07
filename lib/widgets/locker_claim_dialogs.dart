import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/inventory_entry.dart';
import '../providers/rock_provider.dart';
import '../services/inventory_logic.dart';

/// 보상 가방 내용 팝업 → 수령
Future<void> showRewardBagDialog(
  BuildContext context, {
  required InventoryEntry bag,
}) {
  final rock = context.read<RockProvider>();
  final canClaim = rock.canClaimLockerEntry(bag);

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.backpack_rounded, color: AppColors.scarlet, size: 22),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              bag.displayName,
              style: AppTextStyles.subtitle.copyWith(color: AppColors.scarletDark),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('가방 안 내용', style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.sm),
            ...bag.detailLines.map(_itemLineTile),
            if (!canClaim) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '인벤토리 칸이 부족해요. 비운 뒤 다시 시도하세요.',
                style: AppTextStyles.caption.copyWith(color: AppColors.scarlet),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('닫기'),
        ),
        FilledButton(
          onPressed: canClaim
              ? () async {
                  Navigator.pop(ctx);
                  await context.read<RockProvider>().claimRewardBag(bag);
                }
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.scarlet,
            foregroundColor: AppColors.white,
          ),
          child: const Text('수령하기'),
        ),
      ],
    ),
  );
}

/// 전체받기 — 보관함 전체 목록 확인 후 수령
Future<void> showClaimAllDialog(BuildContext context) {
  final rock = context.read<RockProvider>();
  final locker = rock.locker;
  final lines = InventoryLogic.flattenLockerForPreview(locker);
  final canClaimAll = locker.every(rock.canClaimLockerEntry);

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        '전체 수령',
        style: AppTextStyles.subtitle.copyWith(color: AppColors.scarletDark),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '보관함 ${locker.length}칸의 내용을 인벤토리로 옮깁니다.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...lines.map(_itemLineTile),
            if (!canClaimAll) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '인벤토리 칸이 부족할 수 있어요. 들어가는 만큼만 수령됩니다.',
                style: AppTextStyles.caption.copyWith(color: AppColors.scarlet),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: locker.isEmpty
              ? null
              : () async {
                  Navigator.pop(ctx);
                  await context.read<RockProvider>().claimAllFromLocker();
                },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.scarlet,
            foregroundColor: AppColors.white,
          ),
          child: const Text('전체 수령'),
        ),
      ],
    ),
  );
}

Widget _itemLineTile(LockerItemLine line) {
  return Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      children: [
        Icon(
          line.isCurrency ? Icons.monetization_on_outlined : Icons.inventory_2_outlined,
          size: 16,
          color: AppColors.scarletLight,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(line.label, style: AppTextStyles.body.copyWith(fontSize: 13)),
        ),
        Text(
          'x${line.quantity}',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.scarletDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
