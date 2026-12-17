import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  int _index = 0;

  static const _slides = <_OnboardSlide>[
    _OnboardSlide(
      title: 'Achetez\nplus malin',
      body: 'Le marché tient dans votre téléphone.',
      icon: Icons.shopping_bag_outlined,
      color: TravexColors.primary,
      image: 'lib/assets/achat.jfif',
    ),
    _OnboardSlide(
      title: 'Tout ce que\nvous aimez',
      body: 'Mode, beauté et trouvailles, dans le même sac.',
      icon: Icons.favorite_border_rounded,
      color: Color(0xFF0F766E),
      image: 'lib/assets/ach.jfif',
    ),
    _OnboardSlide(
      title: 'Partez\nplus vite',
      body: 'Vos envies avancent aussi vite que vous.',
      icon: Icons.local_shipping_outlined,
      color: TravexColors.primaryDark,
      image: 'lib/assets/Consumer.jfif',
    ),
  ];

  Future<void> _finish({required bool createAccount}) async {
    await GetStorage().write(StockageKeys.firstLaunchKey, false);
    await GetStorage().write(StockageKeys.onboardingDoneKey, true);
    if (!mounted) return;
    if (createAccount) {
      Navigator.of(context).pushReplacementNamed(Routes.registerRoute);
    } else {
      Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
    }
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    _finish(createAccount: false);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFE7E9EE),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A0F172A),
                          blurRadius: 28,
                          offset: Offset(0, 14),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _slides.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (context, i) => _SlideView(
                          slide: _slides[i],
                          isLast: i == _slides.length - 1,
                          onSkip: () => _finish(createAccount: false),
                          onNext: _next,
                          onCreateAccount: () => _finish(createAccount: true),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: active
                            ? TravexColors.primaryDark
                            : TravexColors.primaryDark.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardSlide {
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final String image;

  const _OnboardSlide({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.image,
  });
}

class _SlideView extends StatelessWidget {
  final _OnboardSlide slide;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onCreateAccount;

  const _SlideView({
    required this.slide,
    required this.isLast,
    required this.onSkip,
    required this.onNext,
    required this.onCreateAccount,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: TravexColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ColoredBox(
            color: slide.color,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 22, 18, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: TravexColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(slide.icon, color: slide.color, size: 26),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: onSkip,
                        child: Text(
                          'Passer',
                          style: TravexTypography.style(
                            color: TravexColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    slide.title,
                    style: TravexTypography.style(
                      fontSize: 36,
                      height: 1.02,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.1,
                      color: TravexColors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    slide.body,
                    style: TravexTypography.style(
                      fontSize: 16,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                      color: TravexColors.white.withValues(alpha: 0.86),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Image.asset(
                slide.image,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: slide.color,
                      foregroundColor: TravexColors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: const StadiumBorder(),
                      textStyle: TravexTypography.style(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: TravexColors.white,
                      ),
                    ),
                    child: Text(isLast ? 'Commencer' : 'Continuer'),
                  ),
                ),
                if (isLast)
                  TextButton(
                    onPressed: onCreateAccount,
                    child: Text(
                      'Créer un compte',
                      style: TravexTypography.style(
                        color: slide.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
