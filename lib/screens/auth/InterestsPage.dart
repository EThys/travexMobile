import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/travex_intents.dart';

/// Grille visuelle « ce que vous voulez acheter », style Pinterest / TikTok.
class InterestsPage extends StatefulWidget {
  final bool asStandalone;
  final VoidCallback? onCompleted;

  const InterestsPage({
    super.key,
    this.asStandalone = true,
    this.onCompleted,
  });

  @override
  State<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends State<InterestsPage> {
  final Set<String> _selected = {};

  static const _minPicks = 3;

  bool get _canContinue => _selected.length >= _minPicks;

  @override
  void initState() {
    super.initState();
    final raw = GetStorage().read(StockageKeys.userInterestsKey);
    if (raw is List) {
      _selected.addAll(raw.map((e) => e.toString()));
    }
  }

  Future<void> _saveAndContinue() async {
    if (!_canContinue) return;
    final storage = GetStorage();
    final existingIntent = storage.read(StockageKeys.userIntentKey);
    if (existingIntent == null || existingIntent.toString().trim().isEmpty) {
      await storage.write(StockageKeys.userIntentKey, 'buy');
    }
    await storage.write(StockageKeys.userInterestsKey, _selected.toList());

    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
  }

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(widget.asStandalone ? 8 : 20, 0, 12, 0),
          child: Row(
            children: [
              if (widget.asStandalone)
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 26),
                )
              else
                const SizedBox(width: 8),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _canContinue
                      ? TravexColors.primaryDark
                      : TravexColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_selected.length}/$_minPicks',
                  style: TravexTypography.style(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _canContinue
                        ? TravexColors.white
                        : TravexColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
          child: Text(
            'Qu’est-ce que vous\nvoulez acheter ?',
            style: TravexTypography.style(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.8,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Touchez les univers qui vous plaisent. Au moins 3, votre fil s’adapte ensuite.',
            style: TravexTypography.style(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: TravexColors.textMuted,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.05,
            ),
            itemCount: travexInterests.length,
            itemBuilder: (context, index) {
              final interest = travexInterests[index];
              return _PinCard(
                interest: interest,
                selected: _selected.contains(interest.id),
                onTap: () => _toggle(interest.id),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _canContinue ? _saveAndContinue : null,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: const Color(0xFFE7E9EE),
                disabledForegroundColor: TravexColors.textMuted,
              ),
              child: const Text('C’est parti'),
            ),
          ),
        ),
      ],
    );

    if (!widget.asStandalone) {
      return ColoredBox(color: TravexColors.white, child: body);
    }

    return Scaffold(
      backgroundColor: TravexColors.white,
      body: SafeArea(child: body),
    );
  }
}

class _PinCard extends StatelessWidget {
  final TravexInterest interest;
  final bool selected;
  final VoidCallback onTap;

  const _PinCard({
    required this.interest,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _pinColors[interest.id] ??
        const [Color(0xFF1E1B4B), Color(0xFF0F766E)];

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 0.96 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            border: Border.all(
              color: selected ? TravexColors.white : Colors.transparent,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.last.withValues(alpha: selected ? 0.45 : 0.22),
                blurRadius: selected ? 18 : 10,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -6,
                top: -8,
                child: Text(
                  interest.emoji,
                  style: TextStyle(
                    fontSize: 36,
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: AnimatedOpacity(
                        opacity: selected ? 1 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: TravexColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: TravexColors.primaryDark,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(interest.emoji, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(
                      interest.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TravexTypography.style(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: TravexColors.white,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _pinColors = <String, List<Color>>{
  'fashion': [Color(0xFFFF5D8F), Color(0xFF7C3AED)],
  'beauty': [Color(0xFFF472B6), Color(0xFFDB2777)],
  'electronics': [Color(0xFF38BDF8), Color(0xFF1D4ED8)],
  'home': [Color(0xFFFBBF24), Color(0xFFEA580C)],
  'auto': [Color(0xFF64748B), Color(0xFF0F172A)],
  'food': [Color(0xFF4ADE80), Color(0xFF15803D)],
  'kids': [Color(0xFFFDE047), Color(0xFFF97316)],
  'sport': [Color(0xFF2DD4BF), Color(0xFF0F766E)],
  'craft': [Color(0xFFFB7185), Color(0xFF9F1239)],
  'services': [Color(0xFF22D3EE), Color(0xFF0369A1)],
  'travel': [Color(0xFF818CF8), Color(0xFF312E81)],
  'appliances': [Color(0xFF94A3B8), Color(0xFF334155)],
  'jewelry': [Color(0xFFF5D061), Color(0xFFB45309)],
  'books': [Color(0xFFA78BFA), Color(0xFF4C1D95)],
  'health': [Color(0xFFFB7185), Color(0xFFBE123C)],
  'agro': [Color(0xFF86EFAC), Color(0xFF166534)],
};
