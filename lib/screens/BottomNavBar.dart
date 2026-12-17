import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/screens/HomePage.dart';
import 'package:travex/screens/discover/DiscoverFeedPage.dart';
import 'package:travex/screens/profile/ProfilePage.dart';
import 'package:travex/theme/travex_colors.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _index = 0;

  final _pages = const [
    DiscoverFeedPage(),
    HomePage(),
    _PlaceholderTab(title: 'Vendre', icon: Icons.add_circle_outline),
    _PlaceholderTab(title: 'Favoris', icon: Icons.favorite_border),
    ProfilePage(),
  ];

  bool get _feedMode => _index == 0;

  void _select(int index) {
    if (_index == index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _feedMode ? TravexColors.primaryDark : TravexColors.white,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: _MarketDock(
        index: _index,
        onSelected: _select,
      ),
    );
  }
}

class _DockTab {
  final IconData icon;
  final IconData active;
  final String label;

  const _DockTab(this.icon, this.active, this.label);
}

class _MarketDock extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelected;

  const _MarketDock({required this.index, required this.onSelected});

  static const _tabs = <_DockTab>[
    _DockTab(Icons.bolt_outlined, Icons.bolt_rounded, 'Pour vous'),
    _DockTab(Icons.storefront_outlined, Icons.storefront_rounded, 'Market'),
    _DockTab(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Favoris'),
    _DockTab(Icons.person_outline_rounded, Icons.person_rounded, 'Compte'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: colors.line),
            boxShadow: [
              BoxShadow(
                color: TravexColors.primaryDark.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              _item(context, 0, _tabs[0]),
              _item(context, 1, _tabs[1]),
              _sellButton(),
              _item(context, 3, _tabs[2]),
              _item(context, 4, _tabs[3]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int tabIndex, _DockTab tab) {
    final selected = index == tabIndex;
    final colors = TravexScheme.of(context);
    final ink = selected ? colors.text : colors.muted;
    return Expanded(
      child: InkWell(
        onTap: () => onSelected(tabIndex),
        borderRadius: BorderRadius.circular(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: selected
                    ? TravexColors.primary.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                selected ? tab.active : tab.icon,
                size: 22,
                color: ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tab.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sellButton() {
    final selected = index == 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: () => onSelected(2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: TravexColors.gradientBrand,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? TravexColors.primaryDark : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: TravexColors.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: TravexColors.white, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PlaceholderTab({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Colors.grey.shade500),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
