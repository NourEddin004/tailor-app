import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';
import '../features/orders/data/order.dart';

/// Flat white panel with a hairline border. The base of every screen.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = Brand.surface,
    this.borderColor = Brand.line,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Brand.radius),
      side: BorderSide(color: borderColor),
    );
    return Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Status as a coloured dot and a word. Colour never carries meaning alone.
class StatusTag extends StatelessWidget {
  const StatusTag(this.status, {super.key, this.large = false});

  final OrderStatus status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: large ? 10 : 8,
          height: large ? 10 : 8,
          decoration: BoxDecoration(color: status.color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          status.label,
          style: TextStyle(
            fontSize: large ? 18 : 15,
            fontWeight: FontWeight.w600,
            color: status.color == Brand.muted ? Brand.inkSoft : status.color,
          ),
        ),
      ],
    );
  }
}

/// Small rounded label, e.g. "متأخر" or "تسليم اليوم".
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = Brand.ink, this.background = Brand.subtle, this.icon});

  final String text;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 16, color: color), const SizedBox(width: 4)],
          Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

/// Square-ish back button that reads as a button, not a stray arrow.
class BackSquare extends StatelessWidget {
  const BackSquare({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      child: IconButton(
        tooltip: 'رجوع',
        style: IconButton.styleFrom(
          backgroundColor: Brand.surface,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Brand.line),
          ),
        ),
        icon: const Icon(Icons.arrow_back_rounded, size: 24),
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// Section header + grouped rows, like iOS Settings.
class Section extends StatelessWidget {
  const Section({super.key, this.title, this.hint, required this.children});

  final String? title;
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Brand.muted)),
          ),
        Container(
          decoration: BoxDecoration(
            color: Brand.surface,
            borderRadius: BorderRadius.circular(Brand.radius),
            border: Border.all(color: Brand.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: 64),
                children[i],
              ],
            ],
          ),
        ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(hint!, style: const TextStyle(fontSize: 15, color: Brand.muted)),
          ),
      ],
    );
  }
}

/// One row in a [Section]: icon, label, value, chevron.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.trailing,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: Brand.subtle, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 21, color: Brand.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Brand.ink)),
                    if (value != null && value!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          value!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, color: valueColor ?? Brand.muted),
                        ),
                      ),
                  ],
                ),
              ),
              trailing ??
                  (onTap == null
                      ? const SizedBox.shrink()
                      : const Icon(Icons.chevron_right_rounded, color: Brand.faint, size: 28)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom area that holds the screen's main action, above the home bar.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: Brand.surface,
        border: Border(top: BorderSide(color: Brand.line)),
      ),
      child: child,
    );
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? body,
  required String yes,
  String no = 'لا',
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(no),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    backgroundColor: danger ? Brand.danger : Brand.ink,
                  ),
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(yes),
                ),
              ),
            ],
          ),
        ],
      ),
    ) ??
    false;

void toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
