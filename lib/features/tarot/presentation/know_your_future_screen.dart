import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';

class KnowYourFutureScreen extends ConsumerStatefulWidget {
  const KnowYourFutureScreen({super.key});

  @override
  ConsumerState<KnowYourFutureScreen> createState() =>
      _KnowYourFutureScreenState();
}

class _KnowYourFutureScreenState extends ConsumerState<KnowYourFutureScreen> {
  final _questionController = TextEditingController();
  final _random = Random();
  int _cardCount = 3;
  List<_DrawnTarotCard> _drawnCards = const [];
  Set<int> _revealedCards = const {};

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _drawCards() {
    final deck = List<_TarotCard>.from(_tarotDeck)..shuffle(_random);
    setState(() {
      _drawnCards = deck
          .take(_cardCount)
          .map((card) => _DrawnTarotCard(card, _random.nextBool()))
          .toList();
      _revealedCards = const {};
    });
  }

  void _revealCard(int index) {
    if (index < 0 || index >= _drawnCards.length) return;
    setState(() => _revealedCards = {..._revealedCards, index});
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final question = _questionController.text.trim();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF1F1F4),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: const Color(0xFF06020B),
        body: Column(
          children: [
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF16051F), Color(0xFF06020B)],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FutureHero(language: language, onBack: _goBack),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _HowToPlayGuide(language: language),
                            const SizedBox(height: 10),
                            _QuestionPanel(
                              language: language,
                              controller: _questionController,
                              cardCount: _cardCount,
                              onCountChanged: (value) =>
                                  setState(() => _cardCount = value),
                              onDraw: _drawCards,
                            ),
                            const SizedBox(height: 12),
                            if (_drawnCards.isEmpty)
                              _CardBackStage(language: language)
                            else
                              _ReadingResult(
                                language: language,
                                question: question,
                                cards: _drawnCards,
                                revealedCards: _revealedCards,
                                onReveal: _revealCard,
                                onDrawAgain: _drawCards,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const ColoredBox(
              color: Color(0xFFF1F1F4),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                child: RashiOmAdaptiveBannerAd(
                  placement: 'know_your_future_sticky_bottom',
                  backgroundColor: Color(0xFFF1F1F4),
                  useStandardBanner: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FutureHero extends StatelessWidget {
  final String language;
  final VoidCallback onBack;

  const _FutureHero({required this.language, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 238,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/kyf.jpg', fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF150722).withValues(alpha: .18),
                  const Color(0xFF150722).withValues(alpha: .42),
                  const Color(0xFF150722).withValues(alpha: .96),
                ],
                stops: const [0, .44, 1],
              ),
            ),
          ),
          Positioned(
            top: topInset + 6,
            left: 4,
            child: IconButton(
              onPressed: onBack,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: .22),
              ),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          Positioned(
            top: topInset + 10,
            right: 14,
            child: const _FutureBetaBadge(),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Know your future', language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.heading2(
                    color: Colors.white,
                  ).copyWith(fontSize: 29, height: 1.05),
                ),
                const SizedBox(height: 6),
                Text(
                  _t('Ask clearly. Draw cards. Read the guidance.', language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFE8B4),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FutureBetaBadge extends StatelessWidget {
  const _FutureBetaBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFD76A),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          'BETA',
          style: TextStyle(
            color: Color(0xFF22002E),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            height: 1,
            letterSpacing: 0.7,
          ),
        ),
      ),
    );
  }
}

class _TarotPanel extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _TarotPanel({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFF0B0615).withValues(alpha: .96),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFB77935).withValues(alpha: .75),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7D20C9).withValues(alpha: .18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _HowToPlayGuide extends StatelessWidget {
  final String language;

  const _HowToPlayGuide({required this.language});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (Icons.edit_note_rounded, 'Ask', 'Think of one clear question.'),
      (Icons.style_rounded, 'Shuffle', 'Choose one or three cards.'),
      (
        Icons.touch_app_rounded,
        'Reveal',
        'Tap each card and read the message.',
      ),
    ];
    return _TarotPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('How it works', language),
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = ((constraints.maxWidth - 16) / 3).clamp(
                86.0,
                130.0,
              );
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < steps.length; i++) ...[
                      SizedBox(
                        width: itemWidth,
                        child: _GuideStep(
                          icon: steps[i].$1,
                          title: _t(steps[i].$2, language),
                          body: _t(steps[i].$3, language),
                          index: i + 1,
                        ),
                      ),
                      if (i != steps.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final int index;

  const _GuideStep({
    required this.icon,
    required this.title,
    required this.body,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFF12071F),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEED99B)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFD8A447).withValues(alpha: .16),
                child: Icon(icon, color: const Color(0xFFD8A447), size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: rashiOmGold,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: Color(0xFF180713),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            body,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFC6A66F),
              fontSize: 10.2,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionPanel extends StatelessWidget {
  final String language;
  final TextEditingController controller;
  final int cardCount;
  final ValueChanged<int> onCountChanged;
  final VoidCallback onDraw;

  const _QuestionPanel({
    required this.language,
    required this.controller,
    required this.cardCount,
    required this.onCountChanged,
    required this.onDraw,
  });

  @override
  Widget build(BuildContext context) {
    return _TarotPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Your question', language),
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: controller,
            maxLines: 2,
            minLines: 1,
            style: const TextStyle(
              color: rashiOmInk,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: _t('Type what you want guidance about...', language),
              hintStyle: const TextStyle(color: Color(0xFF7A6A81)),
              filled: true,
              fillColor: const Color(0xFFFFF7E8),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE6C36A)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE6C36A)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _t('Choose spread', language),
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 340;
              final choices = [
                _SpreadChoice(
                  selected: cardCount == 1,
                  title: _t('Single Card', language),
                  subtitle: _t('Quick insight', language),
                  icon: Icons.crop_portrait_rounded,
                  onTap: () => onCountChanged(1),
                ),
                _SpreadChoice(
                  selected: cardCount == 3,
                  title: _t('Three Card', language),
                  subtitle: _t('Past, Present, Future', language),
                  icon: Icons.view_column_rounded,
                  onTap: () => onCountChanged(3),
                ),
              ];
              if (compact) {
                return Column(
                  children: [choices[0], const SizedBox(height: 8), choices[1]],
                );
              }
              return Row(
                children: [
                  Expanded(child: choices[0]),
                  const SizedBox(width: 10),
                  Expanded(child: choices[1]),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onDraw,
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(_t('Shuffle', language)),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD8A447),
              foregroundColor: const Color(0xFF180713),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpreadChoice extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _SpreadChoice({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF32104D)
              : const Color(0xFF090514).withValues(alpha: .88),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFFD8A447) : const Color(0xFF5A3478),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFD8A447), size: 24),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFFE8B4),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFC6A66F),
                      fontSize: 10.5,
                      height: 1.08,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBackStage extends StatelessWidget {
  final String language;

  const _CardBackStage({required this.language});

  @override
  Widget build(BuildContext context) {
    return _TarotPanel(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 18),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = min(96.0, (constraints.maxWidth - 32) / 3);
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (index) => Padding(
                    padding: EdgeInsets.only(right: index == 2 ? 0 : 8),
                    child: Transform.rotate(
                      angle: (index - 1) * .06,
                      child: SizedBox(
                        width: cardWidth,
                        child: AspectRatio(
                          aspectRatio: .66,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: const _TarotNetworkImage(
                              url:
                                  'https://pub-b9069ddfe0214344819fb7d557d7eeae.r2.dev/BACK.png',
                              localFallback: 'assets/cards/tensorithm/back.png',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            _t('Focus on one question before drawing.', language),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingResult extends StatelessWidget {
  final String language;
  final String question;
  final List<_DrawnTarotCard> cards;
  final Set<int> revealedCards;
  final ValueChanged<int> onReveal;
  final VoidCallback onDrawAgain;

  const _ReadingResult({
    required this.language,
    required this.question,
    required this.cards,
    required this.revealedCards,
    required this.onReveal,
    required this.onDrawAgain,
  });

  @override
  Widget build(BuildContext context) {
    final positions = cards.length == 1
        ? [_t('Guidance', language)]
        : [
            _t('Past energy', language),
            _t('Present energy', language),
            _t('Future direction', language),
          ];
    final allRevealed = revealedCards.length == cards.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SpreadBoard(
          language: language,
          cards: cards,
          positions: positions,
          revealedCards: revealedCards,
          onReveal: onReveal,
        ),
        const SizedBox(height: 12),
        if (allRevealed) ...[
          _ReadingSummary(language: language, question: question, cards: cards),
          const SizedBox(height: 10),
        ] else ...[
          _TarotPanel(
            padding: const EdgeInsets.all(14),
            child: Text(
              _t('Tap each card to reveal your message.', language),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFE8B4),
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (var i = 0; i < cards.length; i++)
          if (revealedCards.contains(i)) ...[
            _TarotCardResult(
              language: language,
              position: positions[i],
              drawn: cards[i],
            ),
            const SizedBox(height: 10),
          ],
        FilledButton.icon(
          onPressed: onDrawAgain,
          icon: const Icon(Icons.shuffle_rounded),
          label: Text(_t('Shuffle again', language)),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD8A447),
            foregroundColor: const Color(0xFF180713),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpreadBoard extends StatelessWidget {
  final String language;
  final List<_DrawnTarotCard> cards;
  final List<String> positions;
  final Set<int> revealedCards;
  final ValueChanged<int> onReveal;

  const _SpreadBoard({
    required this.language,
    required this.cards,
    required this.positions,
    required this.revealedCards,
    required this.onReveal,
  });

  @override
  Widget build(BuildContext context) {
    return _TarotPanel(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      child: Column(
        children: [
          Text(
            cards.length == 1
                ? _t('One-card guidance', language)
                : _t('Past - Present - Future', language),
            style: AppTextStyles.heading3(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            _t('Hold your question, then tap the card.', language),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = cards.length == 1
                  ? min(244.0, constraints.maxWidth * .68)
                  : min(156.0, constraints.maxWidth * .42);
              final row = Row(
                mainAxisAlignment: cards.length == 1
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    _SelectableTarotCard(
                      width: cardWidth,
                      position: positions[i],
                      language: language,
                      drawn: cards[i],
                      revealed: revealedCards.contains(i),
                      onTap: () => onReveal(i),
                    ),
                    if (i != cards.length - 1) const SizedBox(width: 12),
                  ],
                ],
              );
              if (cards.length == 1) return row;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: row,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SelectableTarotCard extends StatelessWidget {
  final double width;
  final String position;
  final String language;
  final _DrawnTarotCard drawn;
  final bool revealed;
  final VoidCallback onTap;

  const _SelectableTarotCard({
    required this.width,
    required this.position,
    required this.language,
    required this.drawn,
    required this.revealed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = drawn.card;
    return InkWell(
      onTap: revealed ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            width: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: revealed ? rashiOmGold : Colors.white70,
                width: revealed ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .25),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: AspectRatio(
              aspectRatio: .66,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: revealed
                    ? _TarotNetworkImage(
                        url: _cloudflareCardUrl(card),
                        localFallback: card.asset,
                      )
                    : const _TarotNetworkImage(
                        url:
                            'https://pub-b9069ddfe0214344819fb7d557d7eeae.r2.dev/BACK.png',
                        localFallback: 'assets/cards/tensorithm/back.png',
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            position,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingSummary extends StatelessWidget {
  final String language;
  final String question;
  final List<_DrawnTarotCard> cards;

  const _ReadingSummary({
    required this.language,
    required this.question,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    final focus = question.isEmpty
        ? _t('your current path', language)
        : question;
    final first = cards.first.card;
    final last = cards.last.card;
    return _TarotPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Reading', language),
            style: AppTextStyles.heading3(color: const Color(0xFFFFE8B4)),
          ),
          const SizedBox(height: 8),
          Text(
            _readingText(language, focus, first, last, cards.length),
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 14.5,
              height: 1.35,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            _t('Use this as reflection, not a final decision.', language),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFC6A66F),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarotCardResult extends StatelessWidget {
  final String language;
  final String position;
  final _DrawnTarotCard drawn;

  const _TarotCardResult({
    required this.language,
    required this.position,
    required this.drawn,
  });

  @override
  Widget build(BuildContext context) {
    final card = drawn.card;
    return _TarotPanel(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        children: [
          Text(
            position,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = min(230.0, constraints.maxWidth * .62);
              return SizedBox(
                width: width,
                child: AspectRatio(
                  aspectRatio: .66,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _TarotNetworkImage(
                      url: _cloudflareCardUrl(card),
                      localFallback: card.asset,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            _cardName(card, language),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 20,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF2B113F),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: const Color(0xFFD8A447)),
            ),
            child: Text(
              drawn.reversed
                  ? _t('Reversed', language)
                  : _t('Upright', language),
              style: const TextStyle(
                color: Color(0xFFD8A447),
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final word in card.keywords.take(3))
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17081F),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFF6B3B87)),
                  ),
                  child: Text(
                    _t(word, language),
                    style: const TextStyle(
                      color: Color(0xFFFFE8B4),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _cardGuidance(drawn, language),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFE8B4),
              fontSize: 14,
              height: 1.36,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarotNetworkImage extends StatelessWidget {
  final String url;
  final String localFallback;

  const _TarotNetworkImage({required this.url, required this.localFallback});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF13051F),
      child: Image.network(
        url,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loading) {
          if (loading == null) return child;
          return const _FallbackCardBack();
        },
        errorBuilder: (_, _, _) => Image.asset(
          localFallback,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const _FallbackCardBack(),
        ),
      ),
    );
  }
}

class _FallbackCardBack extends StatelessWidget {
  const _FallbackCardBack();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0730), Color(0xFF6A1048)],
        ),
      ),
      child: Center(
        child: Text(
          'ॐ',
          style: TextStyle(
            color: rashiOmGold.withValues(alpha: .85),
            fontSize: 42,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _TarotCard {
  final String name;
  final String asset;
  final List<String> keywords;
  final String upright;
  final String reversed;

  const _TarotCard({
    required this.name,
    required this.asset,
    required this.keywords,
    required this.upright,
    required this.reversed,
  });
}

class _DrawnTarotCard {
  final _TarotCard card;
  final bool reversed;

  const _DrawnTarotCard(this.card, this.reversed);
}

const _tarotDeck = [
  _TarotCard(
    name: 'The Alchemist',
    asset: 'assets/cards/tensorithm/01_the_alchemist.png',
    keywords: ['action', 'skill', 'manifestation'],
    upright: 'Use your talent with focus. A practical step opens the door.',
    reversed: 'Energy is scattered. Pause and choose one clear action.',
  ),
  _TarotCard(
    name: 'The Oracle',
    asset: 'assets/cards/tensorithm/02_the_oracle.png',
    keywords: ['intuition', 'silence', 'truth'],
    upright: 'Your inner answer is already forming. Listen before reacting.',
    reversed: 'Noise is covering the signal. Avoid forcing an answer today.',
  ),
  _TarotCard(
    name: 'The Wanderer',
    asset: 'assets/cards/tensorithm/03_the_wanderer.png',
    keywords: ['choice', 'journey', 'risk'],
    upright: 'A new path is opening. Move with curiosity, not fear.',
    reversed: 'Do not run from discomfort. Check the map before leaving.',
  ),
  _TarotCard(
    name: 'The Weaver',
    asset: 'assets/cards/tensorithm/04_the_weaver.png',
    keywords: ['growth', 'creation', 'care'],
    upright: 'Nurture what is already alive. Small care brings visible growth.',
    reversed: 'You may be over-giving. Protect your energy and boundaries.',
  ),
  _TarotCard(
    name: 'The Guardian',
    asset: 'assets/cards/tensorithm/05_the_guardian.png',
    keywords: ['structure', 'stability', 'duty'],
    upright: 'Stability comes through discipline. Choose the responsible path.',
    reversed: 'Too much control can block movement. Stay firm but flexible.',
  ),
  _TarotCard(
    name: 'The Magistrate',
    asset: 'assets/cards/tensorithm/06_the_magistrate.png',
    keywords: ['values', 'learning', 'blessing'],
    upright: 'Follow tested wisdom. A teacher, elder, or tradition may help.',
    reversed: 'Do not accept advice blindly. Keep faith and judgment together.',
  ),
  _TarotCard(
    name: 'The Harvester',
    asset: 'assets/cards/tensorithm/07_the_harvester.png',
    keywords: ['love', 'choice', 'bond'],
    upright: 'A heartfelt choice needs honesty. Speak from warmth and clarity.',
    reversed: 'Mixed signals can confuse the heart. Name what you truly want.',
  ),
  _TarotCard(
    name: 'The Liberator',
    asset: 'assets/cards/tensorithm/08_the_liberator.png',
    keywords: ['willpower', 'movement', 'victory'],
    upright: 'Your direction is strengthening. Take control and keep moving.',
    reversed: 'Force will not solve this. Slow down and regain balance.',
  ),
  _TarotCard(
    name: 'The Seeker',
    asset: 'assets/cards/tensorithm/09_the_seeker.png',
    keywords: ['patience', 'courage', 'self-control'],
    upright: 'Gentle strength works better than pressure. Hold your center.',
    reversed: 'Self-doubt may be louder than truth. Be kinder to yourself.',
  ),
  _TarotCard(
    name: 'The Visionary',
    asset: 'assets/cards/tensorithm/10_the_visionary.png',
    keywords: ['reflection', 'wisdom', 'solitude'],
    upright: 'Step back and observe. The right answer needs quiet space.',
    reversed:
        'Isolation can become avoidance. Ask one trusted person for light.',
  ),
  _TarotCard(
    name: 'The Ascendant',
    asset: 'assets/cards/tensorithm/11_the_ascendant.png',
    keywords: ['change', 'karma', 'turning point'],
    upright: 'A cycle is turning. Accept change and act when the moment opens.',
    reversed: 'Resistance may delay progress. Release what has completed.',
  ),
  _TarotCard(
    name: 'The Changeling',
    asset: 'assets/cards/tensorithm/12_the_changeling.png',
    keywords: ['balance', 'fairness', 'decision'],
    upright: 'Choose fairly. The truth becomes easier when emotions settle.',
    reversed: 'Avoid blame games. Look at facts before making judgment.',
  ),
  _TarotCard(
    name: 'The Phoenix',
    asset: 'assets/cards/tensorithm/13_the_phoenix.png',
    keywords: ['surrender', 'new view', 'waiting'],
    upright: 'A pause has meaning. Seeing differently will change the outcome.',
    reversed: 'Waiting without learning creates delay. Shift your perspective.',
  ),
  _TarotCard(
    name: 'The Archivist',
    asset: 'assets/cards/tensorithm/14_the_archivist.png',
    keywords: ['ending', 'rebirth', 'release'],
    upright: 'Something old is ready to close. Make room for renewal.',
    reversed: 'Holding on may hurt more than letting go. Release gently.',
  ),
  _TarotCard(
    name: 'The Catalyst',
    asset: 'assets/cards/tensorithm/15_the_catalyst.png',
    keywords: ['healing', 'moderation', 'patience'],
    upright: 'Blend patience with action. Healing comes through balance.',
    reversed: 'Extremes are draining you. Return to a simpler rhythm.',
  ),
  _TarotCard(
    name: 'The Sentinel',
    asset: 'assets/cards/tensorithm/16_the_sentinel.png',
    keywords: ['attachment', 'temptation', 'shadow'],
    upright:
        'Notice what is controlling your choices. Freedom starts with truth.',
    reversed: 'You can break an old pattern now. Choose the cleaner path.',
  ),
  _TarotCard(
    name: 'The Nexus',
    asset: 'assets/cards/tensorithm/17_the_nexus.png',
    keywords: ['awakening', 'truth', 'breakthrough'],
    upright: 'A sudden truth clears the fog. Rebuild on what is real.',
    reversed: 'Delay the reaction. Let the shock settle before deciding.',
  ),
  _TarotCard(
    name: 'The Architect',
    asset: 'assets/cards/tensorithm/18_the_architect.png',
    keywords: ['hope', 'guidance', 'renewal'],
    upright: 'Hope is returning. Follow the quiet sign that feels clean.',
    reversed:
        'Do not lose faith because progress is slow. Restore yourself first.',
  ),
  _TarotCard(
    name: 'The Voyager',
    asset: 'assets/cards/tensorithm/19_the_voyager.png',
    keywords: ['dreams', 'confusion', 'subconscious'],
    upright:
        'Not everything is visible yet. Trust intuition but verify details.',
    reversed: 'Confusion is lifting. A hidden truth may become clearer soon.',
  ),
  _TarotCard(
    name: 'Flux',
    asset: 'assets/cards/tensorithm/20_flux.png',
    keywords: ['joy', 'success', 'clarity'],
    upright: 'A bright outcome is possible. Share your confidence openly.',
    reversed: 'Joy is present, but blocked. Remove one unnecessary worry.',
  ),
  _TarotCard(
    name: 'Luminescence',
    asset: 'assets/cards/tensorithm/21_luminescence.png',
    keywords: ['calling', 'awakening', 'decision'],
    upright:
        'A larger calling is asking for your attention. Answer with honesty.',
    reversed:
        'You may be postponing a needed decision. Listen to the wake-up call.',
  ),
  _TarotCard(
    name: 'Echo',
    asset: 'assets/cards/tensorithm/22_echo.png',
    keywords: ['completion', 'wholeness', 'success'],
    upright: 'A cycle can complete well. Gather the lesson and move forward.',
    reversed: 'One unfinished piece needs care before the door fully opens.',
  ),
];

String _readingText(
  String language,
  String focus,
  _TarotCard first,
  _TarotCard last,
  int count,
) {
  if (language == 'bn') {
    return '"$focus" বিষয়ে ${_cardName(first, language)} বলছে শুরুটা শান্তভাবে ধরুন। ${_cardName(last, language)} দেখাচ্ছে সামনে পথ আছে, কিন্তু সিদ্ধান্তের আগে অনুভূতি ও বাস্তবতা দুটোই মিলিয়ে দেখুন।';
  }
  if (language == 'hi') {
    return '"$focus" के लिए ${_cardName(first, language)} संकेत देता है कि शुरुआत शांत मन से करें। ${_cardName(last, language)} बताता है कि रास्ता खुल रहा है, पर निर्णय से पहले भावना और वास्तविकता दोनों देखें।';
  }
  return 'For "$focus", ${first.name} asks you to begin calmly. ${last.name} shows that the path is opening, but the best decision comes when feeling and reality are both checked.';
}

String _cardName(_TarotCard card, String language) {
  final names = _cardNames[language];
  return names?[card.name] ?? card.name;
}

String _cardGuidance(_DrawnTarotCard drawn, String language) {
  final card = drawn.card;
  if (language == 'bn') {
    final name = _cardName(card, language);
    final key = _t(card.keywords.first, language);
    return drawn.reversed
        ? '$name উল্টো এসেছে, তাই "$key" বিষয়ে একটু থেমে দেখুন। এখন জোর করে সিদ্ধান্ত না নিয়ে ভুল বোঝাবুঝি, ভয় বা তাড়াহুড়ো পরিষ্কার করুন।'
        : '$name সোজা এসেছে, তাই "$key" শক্তি আপনার পক্ষে কাজ করছে। শান্তভাবে একটি বাস্তব পদক্ষেপ নিলে পথ পরিষ্কার হবে।';
  }
  if (language == 'hi') {
    final name = _cardName(card, language);
    final key = _t(card.keywords.first, language);
    return drawn.reversed
        ? '$name उल्टा आया है, इसलिए "$key" के विषय में थोड़ा रुककर देखें। अभी जल्दबाजी न करें; भ्रम, डर या दबाव को पहले साफ करें।'
        : '$name सीधा आया है, इसलिए "$key" की ऊर्जा आपके साथ है। शांत मन से एक व्यावहारिक कदम लें, रास्ता साफ होगा।';
  }
  return drawn.reversed ? card.reversed : card.upright;
}

String _cloudflareCardUrl(_TarotCard card) {
  final fileName = card.asset.split('/').last.replaceFirst('.png', '');
  final parts = fileName.split('_');
  if (parts.length < 2) {
    return 'https://pub-b9069ddfe0214344819fb7d557d7eeae.r2.dev/BACK.png';
  }
  final number = parts.first;
  final title = parts
      .skip(1)
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
  return 'https://pub-b9069ddfe0214344819fb7d557d7eeae.r2.dev/${Uri.encodeComponent('$number $title.png')}';
}

String _t(String text, String language) {
  final local = _tarotText[language]?[text];
  if (local != null) return local;
  return AppLocalizations.tr(text, language);
}

const _cardNames = {
  'hi': {
    'The Alchemist': 'अल्केमिस्ट',
    'The Oracle': 'ओरेकल',
    'The Wanderer': 'यात्री',
    'The Weaver': 'बुनकर',
    'The Guardian': 'रक्षक',
    'The Magistrate': 'न्यायकर्ता',
    'The Harvester': 'फसलकर्ता',
    'The Liberator': 'मुक्तिदाता',
    'The Seeker': 'खोजी',
    'The Visionary': 'द्रष्टा',
    'The Ascendant': 'उदय',
    'The Changeling': 'परिवर्तन',
    'The Phoenix': 'फीनिक्स',
    'The Archivist': 'अभिलेखपाल',
    'The Catalyst': 'उत्प्रेरक',
    'The Sentinel': 'पहरेदार',
    'The Nexus': 'संगम',
    'The Architect': 'निर्माता',
    'The Voyager': 'यात्री आत्मा',
    'Flux': 'प्रवाह',
    'Luminescence': 'प्रकाश',
    'Echo': 'प्रतिध्वनि',
  },
  'bn': {
    'The Alchemist': 'অ্যালকেমিস্ট',
    'The Oracle': 'ওরাকল',
    'The Wanderer': 'পথিক',
    'The Weaver': 'বুননকারী',
    'The Guardian': 'রক্ষক',
    'The Magistrate': 'বিচারক',
    'The Harvester': 'ফসল সংগ্রাহক',
    'The Liberator': 'মুক্তিদাতা',
    'The Seeker': 'অন্বেষী',
    'The Visionary': 'দ্রষ্টা',
    'The Ascendant': 'উদয়',
    'The Changeling': 'পরিবর্তন',
    'The Phoenix': 'ফিনিক্স',
    'The Archivist': 'সংরক্ষক',
    'The Catalyst': 'অনুঘটক',
    'The Sentinel': 'প্রহরী',
    'The Nexus': 'সংযোগ',
    'The Architect': 'নির্মাতা',
    'The Voyager': 'যাত্রী',
    'Flux': 'প্রবাহ',
    'Luminescence': 'আলোকচ্ছটা',
    'Echo': 'প্রতিধ্বনি',
  },
};

const _tarotText = {
  'hi': {
    'Know your future': 'अपना भविष्य जानें',
    'How it works': 'कैसे खेलें',
    'Choose spread': 'स्प्रेड चुनें',
    'Single Card': 'एक कार्ड',
    'Quick insight': 'त्वरित संकेत',
    'Three Card': 'तीन कार्ड',
    'Past, Present, Future': 'अतीत, वर्तमान, भविष्य',
    'Ask': 'पूछें',
    'Think of one clear question.': 'एक साफ सवाल सोचें।',
    'Choose one or three cards.': 'एक या तीन कार्ड चुनें।',
    'Reveal': 'खोलें',
    'Tap each card and read the message.': 'हर कार्ड पर टैप करके संदेश पढ़ें।',
    'Ask clearly. Draw cards. Read the guidance.':
        'साफ सवाल पूछें, कार्ड चुनें और मार्गदर्शन पढ़ें।',
    'Your question': 'आपका सवाल',
    'Type what you want guidance about...':
        'जिस विषय में मार्गदर्शन चाहिए लिखें...',
    '1 card': '१ कार्ड',
    '3 cards': '३ कार्ड',
    'Draw': 'कार्ड निकालें',
    'Shuffle': 'शफल करें',
    'Shuffle again': 'फिर से शफल करें',
    'Tap each card to reveal your message.':
        'अपना संदेश देखने के लिए हर कार्ड पर टैप करें।',
    'One-card guidance': 'एक कार्ड मार्गदर्शन',
    'Past - Present - Future': 'अतीत - वर्तमान - भविष्य',
    'Hold your question, then tap the card.':
        'सवाल मन में रखें, फिर कार्ड पर टैप करें।',
    'Focus on one question before drawing.':
        'कार्ड निकालने से पहले एक सवाल पर ध्यान दें।',
    'Reading': 'रीडिंग',
    'Use this as reflection, not a final decision.':
        'इसे आत्मचिंतन की तरह लें, अंतिम निर्णय की तरह नहीं।',
    'Guidance': 'मार्गदर्शन',
    'Past energy': 'पुरानी ऊर्जा',
    'Present energy': 'वर्तमान ऊर्जा',
    'Future direction': 'आगे की दिशा',
    'Draw again': 'फिर से निकालें',
    'Upright': 'सीधा',
    'Reversed': 'उल्टा',
    'your current path': 'आपका वर्तमान रास्ता',
    'action': 'कर्म',
    'skill': 'कौशल',
    'manifestation': 'प्रकट होना',
    'intuition': 'अंतर्ज्ञान',
    'silence': 'शांति',
    'truth': 'सत्य',
    'choice': 'चयन',
    'journey': 'यात्रा',
    'risk': 'जोखिम',
    'growth': 'विकास',
    'creation': 'सृजन',
    'care': 'देखभाल',
    'structure': 'संरचना',
    'stability': 'स्थिरता',
    'duty': 'कर्तव्य',
    'values': 'मूल्य',
    'learning': 'सीख',
    'blessing': 'आशीर्वाद',
    'love': 'प्रेम',
    'bond': 'बंधन',
    'willpower': 'इच्छाशक्ति',
    'movement': 'गति',
    'victory': 'विजय',
    'patience': 'धैर्य',
    'courage': 'साहस',
    'self-control': 'संयम',
    'reflection': 'चिंतन',
    'wisdom': 'बुद्धि',
    'solitude': 'एकांत',
    'change': 'बदलाव',
    'karma': 'कर्म',
    'turning point': 'मोड़',
    'balance': 'संतुलन',
    'fairness': 'न्याय',
    'decision': 'निर्णय',
    'surrender': 'समर्पण',
    'new view': 'नया दृष्टिकोण',
    'waiting': 'प्रतीक्षा',
    'ending': 'समाप्ति',
    'rebirth': 'नया जन्म',
    'release': 'छोड़ना',
    'healing': 'उपचार',
    'moderation': 'संयम',
    'attachment': 'आसक्ति',
    'temptation': 'लोभ',
    'shadow': 'छाया',
    'awakening': 'जागरण',
    'breakthrough': 'सफल मोड़',
    'hope': 'आशा',
    'guidance': 'मार्गदर्शन',
    'renewal': 'नवीकरण',
    'dreams': 'सपने',
    'confusion': 'भ्रम',
    'subconscious': 'अवचेतन',
    'joy': 'आनंद',
    'success': 'सफलता',
    'clarity': 'स्पष्टता',
    'calling': 'पुकार',
    'completion': 'पूर्णता',
    'wholeness': 'समग्रता',
  },
  'bn': {
    'Know your future': 'ভবিষ্যৎ জানুন',
    'How it works': 'কীভাবে খেলবেন',
    'Choose spread': 'স্প্রেড বাছুন',
    'Single Card': 'এক কার্ড',
    'Quick insight': 'দ্রুত নির্দেশনা',
    'Three Card': 'তিন কার্ড',
    'Past, Present, Future': 'অতীত, বর্তমান, ভবিষ্যৎ',
    'Ask': 'প্রশ্ন',
    'Think of one clear question.': 'একটি স্পষ্ট প্রশ্ন ভাবুন।',
    'Choose one or three cards.': 'এক বা তিনটি কার্ড বাছুন।',
    'Reveal': 'খুলুন',
    'Tap each card and read the message.':
        'প্রতিটি কার্ডে ট্যাপ করে বার্তা পড়ুন।',
    'Ask clearly. Draw cards. Read the guidance.':
        'স্পষ্ট প্রশ্ন করুন, কার্ড তুলুন, নির্দেশনা পড়ুন।',
    'Your question': 'আপনার প্রশ্ন',
    'Type what you want guidance about...': 'যে বিষয়ে নির্দেশনা চান লিখুন...',
    '1 card': '১ কার্ড',
    '3 cards': '৩ কার্ড',
    'Draw': 'কার্ড তুলুন',
    'Shuffle': 'শাফল করুন',
    'Shuffle again': 'আবার শাফল করুন',
    'Tap each card to reveal your message.':
        'আপনার বার্তা দেখতে প্রতিটি কার্ডে ট্যাপ করুন।',
    'One-card guidance': 'এক কার্ড নির্দেশনা',
    'Past - Present - Future': 'অতীত - বর্তমান - ভবিষ্যৎ',
    'Hold your question, then tap the card.':
        'প্রশ্নটি মনে ধরে কার্ডে ট্যাপ করুন।',
    'Focus on one question before drawing.':
        'কার্ড তোলার আগে একটি প্রশ্নে মন দিন।',
    'Reading': 'রিডিং',
    'Use this as reflection, not a final decision.':
        'এটি ভাবনার সহায়তা, চূড়ান্ত সিদ্ধান্ত নয়।',
    'Guidance': 'নির্দেশনা',
    'Past energy': 'অতীত শক্তি',
    'Present energy': 'বর্তমান শক্তি',
    'Future direction': 'ভবিষ্যৎ দিক',
    'Draw again': 'আবার তুলুন',
    'Upright': 'সোজা',
    'Reversed': 'উল্টো',
    'your current path': 'আপনার বর্তমান পথ',
    'action': 'কর্ম',
    'skill': 'দক্ষতা',
    'manifestation': 'প্রকাশ',
    'intuition': 'অন্তর্জ্ঞান',
    'silence': 'নীরবতা',
    'truth': 'সত্য',
    'choice': 'পছন্দ',
    'journey': 'যাত্রা',
    'risk': 'ঝুঁকি',
    'growth': 'বৃদ্ধি',
    'creation': 'সৃষ্টি',
    'care': 'যত্ন',
    'structure': 'গঠন',
    'stability': 'স্থিতি',
    'duty': 'দায়িত্ব',
    'values': 'মূল্যবোধ',
    'learning': 'শেখা',
    'blessing': 'আশীর্বাদ',
    'love': 'ভালবাসা',
    'bond': 'বন্ধন',
    'willpower': 'ইচ্ছাশক্তি',
    'movement': 'গতি',
    'victory': 'জয়',
    'patience': 'ধৈর্য',
    'courage': 'সাহস',
    'self-control': 'সংযম',
    'reflection': 'চিন্তা',
    'wisdom': 'প্রজ্ঞা',
    'solitude': 'একান্ত',
    'change': 'পরিবর্তন',
    'karma': 'কর্মফল',
    'turning point': 'মোড়',
    'balance': 'ভারসাম্য',
    'fairness': 'ন্যায়',
    'decision': 'সিদ্ধান্ত',
    'surrender': 'সমর্পণ',
    'new view': 'নতুন দৃষ্টি',
    'waiting': 'অপেক্ষা',
    'ending': 'সমাপ্তি',
    'rebirth': 'নতুন জন্ম',
    'release': 'ছেড়ে দেওয়া',
    'healing': 'সুস্থতা',
    'moderation': 'সংযম',
    'attachment': 'আসক্তি',
    'temptation': 'প্রলোভন',
    'shadow': 'ছায়া',
    'awakening': 'জাগরণ',
    'breakthrough': 'অগ্রগতি',
    'hope': 'আশা',
    'guidance': 'নির্দেশনা',
    'renewal': 'নবায়ন',
    'dreams': 'স্বপ্ন',
    'confusion': 'দ্বিধা',
    'subconscious': 'অবচেতন',
    'joy': 'আনন্দ',
    'success': 'সাফল্য',
    'clarity': 'স্বচ্ছতা',
    'calling': 'ডাক',
    'completion': 'পূর্ণতা',
    'wholeness': 'সম্পূর্ণতা',
  },
};
