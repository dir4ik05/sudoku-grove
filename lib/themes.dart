part of 'screens.dart';

extension _Themes on Pages {
  String paletteName(int i) => g.prefs['en']
      ? ['Iris', 'Mint', 'Amber', 'Graphite'][i]
      : ['Ирис', 'Мята', 'Янтарь', 'Графит'][i];

  Future<void> showPalettes(BuildContext context) async {
    final wasPlaying = g.playing;
    if (wasPlaying) g.pause(true);
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: c.bg,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(19, 0, 19, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                heading(tr('Тема поля', 'Board theme'), size: 23),
                gap(18),
                for (int i = 0; i < 4; i++) ...[_option(ctx, i), gap(10)],
              ],
            ),
          ),
        ),
      ),
    );
    if (!context.mounted) return;
    if (selected != null) g.choosePalette(selected);
    if (wasPlaying &&
        g.page == Screen.play &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      g.pause(false);
    }
  }

  Widget _option(BuildContext ctx, int i) {
    final theme = PrismInk(c.night, i);
    final selected = g.palette == i;
    return Glass(
      theme,
      radius: 21,
      child: Press(
        key: ValueKey('palette$i'),
        selected: selected,
        label: paletteName(i),
        onTap: () => Navigator.pop(ctx, i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Row(
                  children: [
                    for (final n in [3, 5, 7])
                      Container(
                        alignment: Alignment.center,
                        width: 30,
                        height: 38,
                        color: n == 3
                            ? theme.sheet
                            : n == 5
                            ? theme.primary
                            : theme.wash,
                        child: Text(
                          '$n',
                          textScaler: TextScaler.noScaling,
                          style: type(
                            20,
                            n == 3
                                ? theme.ink
                                : n == 5
                                ? theme.onPrimary
                                : theme.pen,
                            weight: 730,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  paletteName(i),
                  style: type(16, theme.ink, weight: 720),
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? theme.primary : theme.soft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
