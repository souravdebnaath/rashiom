import 'package:flutter/material.dart';

import '../theme/panjika_colors.dart';

class PanjikaPageScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBack;
  final VoidCallback? onBack;

  const PanjikaPageScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.showBack = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: Column(
        children: [
          Container(
            color: PanjikaColors.purple,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    if (showBack)
                      IconButton(
                        onPressed: onBack ?? () => Navigator.maybePop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      )
                    else
                      const SizedBox(width: 8),
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    ...?actions,
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: PanjikaColors.white,
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

class PanjikaPurpleScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;

  const PanjikaPurpleScaffold({
    super.key,
    required this.body,
    this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PanjikaColors.purpleDeep,
      appBar: appBar,
      body: body,
    );
  }
}
