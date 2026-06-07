import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../providers/rock_provider.dart';
import '../services/firebase_service.dart';
import 'splash_screen.dart';
import '../widgets/currency_bar.dart';
import '../widgets/home_menu_grid.dart';
import 'bag_screen.dart';
import 'exploration_screen.dart';
import 'locker_screen.dart';
import 'placeholder_screen.dart';
import 'rock_room_screen.dart';
import 'shop_screen.dart';
import 'synthesis_screen.dart';

/// 메인 셸 — 본문 + 하단 5×2 메뉴
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _menuIndex = 0;

  void _openSettings() {
    final firebase = FirebaseService.instance;
    final email = firebase.signedInEmail;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('설정'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (email != null) ...[
              Text('로그인 계정', style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.xs),
              Text(email, style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.md),
            ],
            const Text('그 외 설정은 아직 준비 중이에요.'),
          ],
        ),
        actions: [
          if (firebase.isSignedIn)
            TextButton(
              onPressed: () async {
                final rootNavigator = Navigator.of(context);
                Navigator.of(dialogContext).pop();
                await firebase.signOut();
                if (!mounted) return;
                await rootNavigator.pushAndRemoveUntil(
                  MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
                  (_) => false,
                );
              },
              child: const Text('로그아웃'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  void _showPlaceholderSnack(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label — 아직 기능이 구현되지 않았어요.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onMenuSelect(int index) {
    const placeholders = {7, 8, 9};
    if (placeholders.contains(index)) {
      const labels = ['랭킹', '출석', '퀘스트'];
      _showPlaceholderSnack(labels[index - 7]);
      return;
    }
    setState(() => _menuIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();

    return Scaffold(
      backgroundColor: AppColors.scarletWhite,
      appBar: AppBar(
        backgroundColor: AppColors.scarletWhite,
        elevation: 0,
        leading: IconButton(
          tooltip: '설정',
          icon: const Icon(Icons.settings_outlined, color: AppColors.scarlet),
          onPressed: _openSettings,
        ),
        title: const SizedBox.shrink(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: CurrencyBar(
                pebbles: rock.pebbles,
                diamonds: rock.diamonds,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _menuIndex,
              sizing: StackFit.expand,
              children: const [
                SizedBox.expand(child: RockRoomScreen()),
                SizedBox.expand(child: ExplorationScreen()),
                SizedBox.expand(child: BagScreen()),
                SizedBox.expand(child: SynthesisScreen()),
                SizedBox.expand(
                  child: PlaceholderScreen(
                    title: '베틀',
                    description: '돌 배틀이\n이곳에 모입니다.',
                    icon: Icons.sports_martial_arts_rounded,
                  ),
                ),
                SizedBox.expand(child: ShopScreen()),
                SizedBox.expand(child: LockerScreen()),
                SizedBox.expand(
                  child: PlaceholderScreen(
                    title: '랭킹',
                    description: '돌 키우기 랭킹이\n이곳에 모입니다.',
                    icon: Icons.leaderboard_outlined,
                  ),
                ),
                SizedBox.expand(
                  child: PlaceholderScreen(
                    title: '출석',
                    description: '매일 출석 보상이\n이곳에 모입니다.',
                    icon: Icons.calendar_today_outlined,
                  ),
                ),
                SizedBox.expand(
                  child: PlaceholderScreen(
                    title: '퀘스트',
                    description: '일일·주간 퀘스트가\n이곳에 모입니다.',
                    icon: Icons.assignment_outlined,
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: HomeMenuGrid(
              selectedIndex: _menuIndex,
              onSelect: _onMenuSelect,
            ),
          ),
        ],
      ),
    );
  }
}
