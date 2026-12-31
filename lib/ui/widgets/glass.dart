import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/waqt_theme.dart';

/// Translucent panel with a soft top sheen and a hairline edge.
///
/// [blur] runs a real backdrop filter, so set it only on surfaces that content
/// scrolls beneath. Cards sit on the static backdrop, where it would cost
/// frames without changing a pixel anyone could notice.
class GlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final bool blur;
  final EdgeInsetsGeometry padding;

  /// Optional wash, used for banners and highlighted panels.
  final Color? tint;

  const GlassCard({
    super.key,
    required this.child,
    this.radius = 22,
    this.blur = false,
    this.padding = EdgeInsets.zero,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final glass = WaqtGlass.of(context);
    final shape = BorderRadius.circular(radius);
    final wash = tint;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: blur ? glass.strongFill : null,
        gradient: blur
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [glass.fillTop, glass.fillBottom],
              ),
      ),
      child: Material(
        color: wash?.withValues(alpha: 0.13) ?? Colors.transparent,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (blur && glass.enabled) {
      content = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: glass.blur, sigmaY: glass.blur),
        child: content,
      );
    }

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(color: wash?.withValues(alpha: 0.4) ?? glass.border),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: [
            // Outer style: a normal shadow would show through the glass.
            BoxShadow(
              color: glass.shadow,
              blurRadius: 24,
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: ClipRRect(borderRadius: shape, child: content),
      ),
    );
  }
}

/// Coloured gradient panel behind the headline numbers. Text on it is white.
class HeroPanel extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final EdgeInsetsGeometry padding;

  const HeroPanel({
    super.key,
    required this.child,
    this.colors,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    final palette = colors ?? WaqtGlass.of(context).hero;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: palette.last.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// App bar that frosts once content scrolls under it. Pair it with
/// `extendBodyBehindAppBar: true` and [pagePadding].
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;

  const GlassAppBar({super.key, required this.title, this.actions});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final glass = WaqtGlass.of(context);
    return AppBar(
      title: title,
      actions: actions,
      backgroundColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.scrolledUnder)
            ? glass.strongFill
            : glass.strongFill.withValues(alpha: 0),
      ),
      flexibleSpace: glass.enabled ? const _FrostWhenScrolled() : null,
    );
  }
}

/// Blurs only while something is under the bar. At rest there is nothing to
/// blur, and the filter's edge would show as a faint band on the backdrop.
class _FrostWhenScrolled extends StatefulWidget {
  const _FrostWhenScrolled();

  @override
  State<_FrostWhenScrolled> createState() => _FrostWhenScrolledState();
}

class _FrostWhenScrolledState extends State<_FrostWhenScrolled> {
  ScrollNotificationObserverState? _observer;
  bool _scrolled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification n) {
    if (n is! ScrollUpdateNotification ||
        n.depth != 0 ||
        n.metrics.axis != Axis.vertical) {
      return;
    }
    final scrolled = n.metrics.extentBefore > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  Widget build(BuildContext context) {
    if (!_scrolled) return const SizedBox.shrink();
    final sigma = WaqtGlass.of(context).blur;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Insets for a full-page list that scrolls under a [GlassAppBar].
EdgeInsets pagePadding(
  BuildContext context, {
  double horizontal = 16,
  double top = 8,
  double bottom = 28,
}) {
  final safe = MediaQuery.paddingOf(context);
  return EdgeInsets.fromLTRB(
    horizontal,
    safe.top + kToolbarHeight + top,
    horizontal,
    safe.bottom + bottom,
  );
}

/// Bottom sheet on frosted glass. Handles the system navigation inset, so sheet
/// content only needs its own padding.
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (ctx) {
      final glass = WaqtGlass.of(ctx);
      const shape = BorderRadius.vertical(top: Radius.circular(30));
      Widget body = DecoratedBox(
        decoration: BoxDecoration(
          color: glass.strongFill,
          borderRadius: shape,
          border: Border.all(color: glass.border),
        ),
        child: Material(
          color: Colors.transparent,
          child: SafeArea(top: false, child: builder(ctx)),
        ),
      );
      if (glass.enabled) {
        body = BackdropFilter(
          filter: ImageFilter.blur(sigmaX: glass.blur, sigmaY: glass.blur),
          child: body,
        );
      }
      return ClipRRect(borderRadius: shape, child: body);
    },
  );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .onSurfaceVariant
              .withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Rounded, tinted icon tile used in lists and headers.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.26),
            color.withValues(alpha: 0.10),
          ],
        ),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class GlassSearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  const GlassSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
  });

  @override
  State<GlassSearchField> createState() => _GlassSearchFieldState();
}

class _GlassSearchFieldState extends State<GlassSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update(String value) {
    setState(() {});
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _update,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  _controller.clear();
                  _update('');
                },
              ),
      ),
    );
  }
}
