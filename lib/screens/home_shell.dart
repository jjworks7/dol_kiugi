import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/rock_provider.dart';
import '../widgets/currency_bar.dart';
import 'bag_screen.dart';
import 'exploration_screen.dart';
import 'locker_screen.dart';
import 'placeholder_screen.dart';
import 'rock_room_screen.dart';
import 'shop_screen.dart';
import 'synthesis_screen.dart';

/// 하단 메뉴: 방 / 탐사 / 가방 / 합성 / 베틀
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const _tabMeta = [
    (label: '방', icon: Icons.home_rounded),
    (label: '탐사', icon: Icons.explore_rounded),
    (label: '가방', icon: Icons.backpack_rounded),
    (label: '합성', icon: Icons.auto_fix_high_rounded),
    (label: '베틀', icon: Icons.sports_martial_arts_rounded),
  ];

  void _openLocker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('보관함')),
          body: const LockerScreen(),
        ),
      ),
    );
  }

  void _openShop() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('상점')),
          body: const ShopScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rock = context.watch<RockProvider>();
    final currentLabel = _tabMeta[_currentIndex].label;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentLabel == '방' ? '돌 키우기' : currentLabel),
        actions: [
          IconButton(
            tooltip: '보관함',
            onPressed: _openLocker,
            icon: Badge(
              isLabelVisible: rock.locker.isNotEmpty,
              label: Text('${rock.locker.length}'),
              child: const Icon(Icons.inventory_2_outlined),
            ),
          ),
          IconButton(
            tooltip: '상점',
            onPressed: _openShop,
            icon: const Icon(Icons.store_outlined),
          ),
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
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          RockRoomScreen(),
          ExplorationScreen(),
          BagScreen(),
          SynthesisScreen(),
          PlaceholderScreen(
            title: '베틀',
            description: '돌 배틀이\n이곳에 모입니다.',
            icon: Icons.sports_martial_arts_rounded,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          for (final tab in _tabMeta)
            BottomNavigationBarItem(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}
