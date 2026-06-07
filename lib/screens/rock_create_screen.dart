import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/rock_shape.dart';
import '../providers/rock_provider.dart';
import '../services/rock_name_validator.dart';
import 'home_shell.dart';

/// 돌 모양 선택 + 이름 입력
class RockCreateScreen extends StatefulWidget {
  const RockCreateScreen({super.key});

  @override
  State<RockCreateScreen> createState() => _RockCreateScreenState();
}

class _RockCreateScreenState extends State<RockCreateScreen> {
  RockShape _selectedShape = RockShape.squished1;
  final _nameController = TextEditingController();
  String? _errorMessage;
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createRock() async {
    if (_isCreating) return;

    final localError = RockNameValidator.validate(_nameController.text);
    if (localError != null) {
      setState(() => _errorMessage = localError);
      return;
    }

    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });

    final error = await context.read<RockProvider>().createRock(
          shape: _selectedShape,
          name: _nameController.text,
        );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _errorMessage = error;
        _isCreating = false;
      });
      return;
    }

    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scarletWhite,
      appBar: AppBar(
        backgroundColor: AppColors.scarletWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.scarlet),
          onPressed: _isCreating ? null : () => Navigator.of(context).pop(),
        ),
        title: Text(
          '돌 만들기',
          style: AppTextStyles.subtitle.copyWith(color: AppColors.scarlet),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '돌 모양 선택',
                style: AppTextStyles.subtitle.copyWith(color: AppColors.scarletDark),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (final shape in RockShape.values) ...[
                    Expanded(
                      child: _ShapeOption(
                        shape: shape,
                        selected: _selectedShape == shape,
                        onTap: _isCreating
                            ? null
                            : () => setState(() => _selectedShape = shape),
                      ),
                    ),
                    if (shape != RockShape.values.last)
                      const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                '돌 이름 입력',
                style: AppTextStyles.subtitle.copyWith(color: AppColors.scarletDark),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '한글 ${GameBalance.minRockNameKoreanLength}~${GameBalance.maxRockNameKoreanLength}글자, '
                '영문·숫자 ${GameBalance.minRockNameEnglishLength}~${GameBalance.maxRockNameEnglishLength}글자\n'
                '특수문자는 사용할 수 없어요.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _nameController,
                enabled: !_isCreating,
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: '돌 이름을 입력해주세요.',
                  hintStyle: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                    borderSide: const BorderSide(color: AppColors.scarletLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                    borderSide: const BorderSide(color: AppColors.scarletLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                    borderSide: const BorderSide(color: AppColors.scarlet, width: 2),
                  ),
                ),
                inputFormatters: const [RockNameInputFormatter()],
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _errorMessage!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.scarlet),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _isCreating ? null : _createRock,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.scarlet,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                  ),
                ),
                child: _isCreating
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.white,
                        ),
                      )
                    : Text(
                        '돌 생성',
                        style: AppTextStyles.subtitle.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShapeOption extends StatelessWidget {
  const _ShapeOption({
    required this.shape,
    required this.selected,
    this.onTap,
  });

  final RockShape shape;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (scaleX, scaleY) = shape.renderScale;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
          border: Border.all(
            color: selected ? AppColors.scarlet : AppColors.scarletLight,
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Center(
                child: Transform.scale(
                  scaleX: scaleX,
                  scaleY: scaleY,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.rockBody,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              shape.label,
              style: AppTextStyles.caption.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                color: selected ? AppColors.scarlet : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
