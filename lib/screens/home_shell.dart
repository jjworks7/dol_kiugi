import 'package:flutter/material.dart';

import 'placeholder_screen.dart';
import 'rock_room_screen.dart';

/// 하단 메뉴로 화면을 전환하는 메인 껍데기
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const _tabs = [
    _TabInfo(label: '방', icon: Icons.home_rounded, screen: RockRoomScreen()),
    _TabInfo(
      label: '가방',
      icon: Icons.backpack_rounded,
      screen: PlaceholderScreen(
        title: '가방',
        description: '탐사에서 모은 아이템을\n여기서 관리하게 됩니다.',
        icon: Icons.backpack_rounded,
      ),
    ),
    _TabInfo(
      label: '상점',
      icon: Icons.store_rounded,
      screen: PlaceholderScreen(
        title: '상점',
        description: '영양제·부활 아이템 등을\n구매하는 곳이 됩니다.',
        icon: Icons.store_rounded,
      ),
    ),
    _TabInfo(
      label: '더보기',
      icon: Icons.more_horiz_rounded,
      screen: PlaceholderScreen(
        title: '더보기',
        description: '설정·출석·퀘스트 메뉴가\n이곳에 모입니다.',
        icon: Icons.more_horiz_rounded,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_currentIndex].label == '방' ? '돌 키우기' : _tabs[_currentIndex].label),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          for (final tab in _tabs)
            BottomNavigationBarItem(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}

class _TabInfo {
  const _TabInfo({
    required this.label,
    required this.icon,
    required this.screen,
  });

  final String label;
  final IconData icon;
  final Widget screen;
}
