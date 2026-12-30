import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

Duration motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

class InkSet {
  const InkSet(this.night, {this.accent = 0xff176453, this.paper = 0xfff9f8f2});
  final bool night;
  final int accent, paper;
  Color get bg => night ? const Color(0xff0d2329) : Color(paper);
  Color get ink => night ? const Color(0xffe6f4eb) : const Color(0xff203d39);
  Color get soft => night ? const Color(0xffaac6be) : const Color(0xff546d68);
  Color get primary => night ? const Color(0xffa4dacb) : Color(accent);
  Color get onPrimary => night ? const Color(0xff0f382e) : Colors.white;
  Color get sheet => night ? const Color(0xff172f34) : const Color(0xfffffefa);
  Color get line => night ? const Color(0xff34534e) : const Color(0xffd9e3dc);
  Color get wash => night ? const Color(0xff213f44) : const Color(0xffe8efe9);
  Color get warm => night ? const Color(0xffffbe80) : const Color(0xffa15123);
  Color get error => night ? const Color(0xffff9a99) : const Color(0xffb52b3a);
  ThemeData theme(String family) {
    final brightness = night ? Brightness.dark : Brightness.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          surface: bg,
          onSurface: ink,
          error: error,
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: family,
      appBarTheme: AppBarTheme(
        systemOverlayStyle: night
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        backgroundColor: bg,
        scrolledUnderElevation: 0,
      ),
      dividerColor: line,
      splashFactory: InkRipple.splashFactory,
    );
  }
}

TextStyle type(
  double size,
  Color color, {
  int weight = 600,
  bool serif = false,
  double spacing = 0,
  double height = 1.25,
}) => TextStyle(
  color: color,
  fontSize: size,
  fontFamily: serif ? 'Lora' : 'Manrope',
  fontVariations: [FontVariation('wght', weight.toDouble())],
  letterSpacing: spacing,
  height: height,
  fontFeatures: const [FontFeature.tabularFigures()],
);

class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.fill,
    this.radius = 18,
    this.edge,
    this.selected = false,
  });
  final VoidCallback? onTap;
  final Widget child;
  final String? label;
  final Color? fill, edge;
  final double radius;
  final bool selected;
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    return Semantics(
      label: widget.label,
      button: true,
      enabled: widget.onTap != null,
      selected: widget.selected ? true : null,
      excludeSemantics: widget.label != null,
      onTap: widget.label == null ? null : widget.onTap,
      child: AnimatedScale(
        scale: down ? 0.966 : 1,
        curve: Curves.easeOutCubic,
        duration: motion(context, down ? 115 : 240),
        child: Material(
          color: widget.fill ?? Colors.transparent,
          animationDuration: motion(context, 220),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: widget.edge == null
                ? BorderSide.none
                : BorderSide(color: widget.edge!),
          ),
          child: InkWell(
            borderRadius: radius,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Theme.of(context).colorScheme.primary
                .withValues(alpha: .09),
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (mounted) setState(() => down = v);
            },
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.colors,
    this.title,
    this.onTap, {
    super.key,
    this.secondary = false,
    this.icon,
  });
  final InkSet colors;
  final String title;
  final VoidCallback onTap;
  final bool secondary;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final fg = secondary ? colors.primary : colors.onPrimary;
    return Press(
      onTap: onTap,
      fill: secondary ? colors.wash : colors.primary,
      radius: 20,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: fg, size: 22),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  title,
                  style: type(17, fg, weight: 750),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BoundedPage extends StatelessWidget {
  const BoundedPage(
    this.child, {
    super.key,
    this.maxWidth = 550,
    this.padding = 22,
  });
  final Widget child;
  final double maxWidth, padding;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (_, c) => SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              minHeight: c.maxHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

class GameShell extends StatelessWidget {
  const GameShell({
    super.key,
    required this.title,
    required this.colors,
    required this.font,
    required this.language,
    required this.languages,
    required this.home,
  });
  final String title, font, language;
  final List<String> languages;
  final InkSet colors;
  final Widget home;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: title,
    theme: colors.theme(font),
    locale: Locale(language),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: languages.map(Locale.new),
    home: AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (colors.night
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: colors.bg,
                systemNavigationBarIconBrightness: colors.night
                    ? Brightness.light
                    : Brightness.dark,
              ),
      child: home,
    ),
  );
}
