import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../providers/rock_provider.dart';
import '../services/firebase_service.dart';
import 'character_select_screen.dart';

/// 시작 화면 — 구글 로그인 후 게임 진입 (웹·Chrome 우선)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _firebase = FirebaseService.instance;

  bool _isCheckingSession = true;
  bool _isSigningIn = false;
  bool _isEnteringGame = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkExistingSession());
  }

  Future<void> _checkExistingSession() async {
    await _firebase.waitForAuthReady();

    if (_firebase.isSignedIn) {
      await _enterGame();
      return;
    }

    if (mounted) {
      setState(() => _isCheckingSession = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isSigningIn) return;

    setState(() {
      _isSigningIn = true;
      _errorMessage = null;
    });

    final result = await _firebase.signInWithGoogle();

    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _isSigningIn = false;
        _errorMessage = result.error;
      });
      return;
    }

    await _enterGame();
  }

  Future<void> _enterGame() async {
    if (_isEnteringGame) return;

    setState(() {
      _isEnteringGame = true;
      _isSigningIn = false;
      _errorMessage = null;
    });

    await context.read<RockProvider>().load();

    if (!mounted) return;

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const CharacterSelectScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isCheckingSession || _isEnteringGame;

    return Scaffold(
      backgroundColor: AppColors.scarletWhite,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.scarlet, width: 3),
                  ),
                  child: const Icon(
                    Icons.circle,
                    size: 48,
                    color: AppColors.rockBody,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '돌 키우기',
                  style: AppTextStyles.title.copyWith(color: AppColors.scarlet),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '구글 계정으로 로그인하면\n어디서든 같은 돌을 키울 수 있어요.',
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (isLoading) ...[
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppColors.scarlet,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _isEnteringGame ? '게임 불러오는 중...' : '로그인 확인 중...',
                    style: AppTextStyles.caption,
                  ),
                ] else ...[
                  if (!kIsWeb) ...[
                    Text(
                      '지금은 웹(Chrome)에서만\n구글 로그인을 지원해요.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.scarlet,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else if (!_firebase.isOnline) ...[
                    Text(
                      _firebase.offlineReason,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.scarlet,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    _GoogleSignInButton(
                      loading: _isSigningIn,
                      onPressed: _signInWithGoogle,
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _errorMessage!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.scarlet,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({
    required this.loading,
    required this.onPressed,
  });

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textPrimary,
                ),
              )
            : const Icon(Icons.login_rounded, color: AppColors.textPrimary),
        label: Text(
          loading ? '로그인 중...' : 'Google 계정으로 시작하기',
          style: AppTextStyles.subtitle.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
            side: const BorderSide(color: AppColors.menuBorder),
          ),
        ),
      ),
    );
  }
}
