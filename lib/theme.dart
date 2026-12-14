import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';

class Pal {
  static bool dark = false;
  static void sync(BuildContext c) => dark = Theme.of(c).brightness == Brightness.dark;
}

const Color kNavy = Color(0xFF2D3B4D);
const Color kBlue = Color(0xFF5B8AC7);
Color get kHeadA => Pal.dark ? const Color(0xFF0B1017) : const Color(0xFF1B2431);
Color get kHeadB => Pal.dark ? const Color(0xFF161E2A) : const Color(0xFF2D3B4D);
Color get kHeadC => Pal.dark ? const Color(0xFF2D3B4D) : const Color(0xFF4A5E7A);
Color get kBg => Pal.dark ? const Color(0xFF0F151D) : const Color(0xFFEEF1EA);
Color get kPanel => Pal.dark ? const Color(0xFF1A2230) : Colors.white;
Color get kInk => Pal.dark ? Colors.white : const Color(0xFF14201C);
Color get kText => Pal.dark ? const Color(0xFFC9D3DE) : const Color(0xFF33413B);
Color get kLabel => Pal.dark ? const Color(0xFF9AA7B8) : const Color(0xFF4B5D55);
Color get kEmpty => Pal.dark ? const Color(0xFF1A2230) : Colors.white;
Color get kEmptyBorder => Pal.dark ? const Color(0xFF3A4658) : const Color(0xFFC9D3CD);
Color get kFilled => Pal.dark ? const Color(0xFF2F5B45) : const Color(0xFFD9F2E0);
Color get kFilledBorder => Pal.dark ? const Color(0xFF4F8F6B) : const Color(0xFF8CCFA0);
Color get kOutline => Pal.dark ? const Color(0xFF8FB3E6) : kNavy;
Color get kDivider => Pal.dark ? const Color(0xFF2A3646) : const Color(0xFFCFD9D2);
Color get kDanger => Pal.dark ? const Color(0xFFE08A80) : const Color(0xFF8A3B33);
const String kBody = 'Barlow';
const String kCond = 'BarlowCondensed';

ThemeData buildTheme(bool dark) {
  return ThemeData(
    useMaterial3: true,
    fontFamily: kBody,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: dark ? const Color(0xFF0F151D) : const Color(0xFFEEF1EA),
    colorScheme: ColorScheme.fromSeed(
        seedColor: kNavy, brightness: dark ? Brightness.dark : Brightness.light, secondary: kBlue),
  );
}

class AppHeader extends StatelessWidget {
  final String title;
  final String sub;
  final bool tall;
  final bool compact;
  final VoidCallback? onBack;

  const AppHeader(
      {super.key, required this.title, required this.sub, this.tall = false, this.compact = false, this.onBack});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      alignment: Alignment.bottomLeft,
      constraints: BoxConstraints(minHeight: tall ? 200 : (compact ? 70 : 92)),
      padding: EdgeInsets.fromLTRB(onBack == null ? 22 : 6, top + (compact ? 10 : 14), 22, compact ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [kHeadA, kHeadB, kHeadC]),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (onBack != null) IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back, color: Colors.white)),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sub.toUpperCase(),
                    style: TextStyle(
                        fontFamily: kBody,
                        fontWeight: FontWeight.w600,
                        fontSize: compact ? 11 : 13,
                        letterSpacing: 1.8,
                        color: Colors.white)),
                Text(title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: kCond,
                        fontWeight: FontWeight.w700,
                        fontSize: tall ? 40 : (compact ? 24 : 28),
                        letterSpacing: 1.4,
                        color: Colors.white,
                        height: 1.05)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 34,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset('assets/logo_es.png', height: compact ? 24 : 26, fit: BoxFit.contain),
                if (!compact) ...[
                  const SizedBox(width: 10),
                  Container(width: 1, height: 28, color: Colors.white54),
                  const SizedBox(width: 10),
                  Image.asset('assets/logo.png', height: 34, fit: BoxFit.contain),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PageShell extends StatelessWidget {
  final String title;
  final String sub;
  final bool tall;
  final bool compact;
  final VoidCallback? onBack;
  final List<Widget> children;
  final double gap;
  final Widget? footer;

  final Widget? behind;

  const PageShell({
    super.key,
    required this.title,
    required this.sub,
    required this.children,
    this.tall = false,
    this.compact = false,
    this.onBack,
    this.gap = 14,
    this.footer,
    this.behind,
  });

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final spaced = <Widget>[];
    for (final c in children) {
      spaced.add(c);
      spaced.add(SizedBox(height: gap));
    }
    final content = Column(
        children: [
          AppHeader(title: title, sub: sub, tall: tall, compact: compact, onBack: onBack),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                    padding: compact ? const EdgeInsets.fromLTRB(14, 12, 14, 32) : const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    children: spaced),
              ),
            ),
          ),
          if (footer != null)
            SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: footer),
                ),
              ),
            ),
        ],
      );
    return Scaffold(
      backgroundColor: kBg,
      body: behind == null
          ? content
          : Stack(fit: StackFit.expand, children: [IgnorePointer(child: behind!), content]),
    );
  }
}

enum FieldKind { text, time, date, number }

TextInputType _inputType(FieldKind k, int maxLines) {
  if (maxLines > 1) return TextInputType.multiline;
  if (k == FieldKind.time || k == FieldKind.date) return TextInputType.number;
  if (k == FieldKind.number) return const TextInputType.numberWithOptions(decimal: true);
  return TextInputType.text;
}

List<TextInputFormatter> _formatters(FieldKind k) {
  if (k == FieldKind.time) return [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)];
  if (k == FieldKind.date) return [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)];
  return [];
}

Widget withNew(Widget child, String id) {
  if (Store.instance.seen.contains(id)) return child;
  WidgetsBinding.instance.addPostFrameCallback((_) => Store.instance.markSeen(id));
  return Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        top: -8,
        right: -2,
        child: IgnorePointer(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFFE8A317), borderRadius: BorderRadius.circular(6)),
            child: const Text('NEW',
                style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w700, fontSize: 10, color: Color(0xFF1A1A1A))),
          ),
        ),
      ),
    ],
  );
}

class ColorField extends StatefulWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final FieldKind kind;
  final int maxLines;

  const ColorField(
      {super.key, required this.label, required this.value, required this.onChanged, this.kind = FieldKind.text, this.maxLines = 1});

  @override
  State<ColorField> createState() => _ColorFieldState();
}

class _ColorFieldState extends State<ColorField> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final filled = _c.text.trim().isNotEmpty;
    final border = filled ? kFilledBorder : kEmptyBorder;
    OutlineInputBorder ob(Color c, double w) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: w));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label.toUpperCase(),
            style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 0.9, color: kLabel)),
        const SizedBox(height: 6),
        TextField(
          controller: _c,
          keyboardType: _inputType(widget.kind, widget.maxLines),
          inputFormatters: _formatters(widget.kind),
          maxLines: widget.maxLines,
          minLines: 1,
          style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w500, fontSize: 17, color: kInk),
          onChanged: (v) {
            widget.onChanged(v);
            setState(() {});
          },
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: filled ? kFilled : kEmpty,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            enabledBorder: ob(border, 1.5),
            focusedBorder: ob(kBlue, 2),
            border: ob(border, 1.5),
          ),
        ),
      ],
    );
  }
}

class _FieldBox extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final FieldKind kind;

  const _FieldBox({required this.label, required this.controller, required this.onChanged, required this.kind});

  @override
  Widget build(BuildContext context) {
    final filled = controller.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 2),
      decoration: BoxDecoration(
        color: filled ? kFilled : kEmpty,
        border: Border.all(color: filled ? kFilledBorder : kEmptyBorder, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 0.8, color: kLabel)),
          TextField(
            controller: controller,
            keyboardType: _inputType(kind, 1),
            inputFormatters: _formatters(kind),
            style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w500, fontSize: 16, color: kInk),
            onChanged: onChanged,
            decoration: const InputDecoration(
                isDense: true, border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 4)),
          ),
        ],
      ),
    );
  }
}

class CField extends StatefulWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final FieldKind kind;

  const CField({super.key, required this.label, required this.value, required this.onChanged, this.kind = FieldKind.text});

  @override
  State<CField> createState() => _CFieldState();
}

class _CFieldState extends State<CField> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    return _FieldBox(
        label: widget.label,
        controller: _c,
        kind: widget.kind,
        onChanged: (v) {
          widget.onChanged(v);
          setState(() {});
        });
  }
}

class NamesField extends StatefulWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const NamesField({super.key, required this.label, required this.value, required this.onChanged});

  @override
  State<NamesField> createState() => _NamesFieldState();
}

class _NamesFieldState extends State<NamesField> {
  late final List<String> saved =
      widget.value.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  final TextEditingController _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _emit() {
    final t = _c.text.trim();
    widget.onChanged([...saved, if (t.isNotEmpty) t].join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final hasText = _c.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (saved.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final n in saved)
                  InputChip(
                    label: Text(n, style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 13, color: kInk)),
                    backgroundColor: kFilled,
                    side: BorderSide(color: kFilledBorder),
                    visualDensity: VisualDensity.compact,
                    deleteIconColor: kInk,
                    onDeleted: () {
                      setState(() => saved.remove(n));
                      _emit();
                    },
                  ),
              ],
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _FieldBox(
                  label: widget.label,
                  controller: _c,
                  kind: FieldKind.text,
                  onChanged: (_) {
                    setState(() {});
                    _emit();
                  }),
            ),
            if (hasText) ...[
              const SizedBox(width: 6),
              withNew(
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      saved.add(_c.text.trim());
                      _c.clear();
                    });
                    _emit();
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        border: Border.all(color: kOutline, width: 2), borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.add, color: kOutline),
                  ),
                ),
                'addname',
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class DropField extends StatelessWidget {
  final String label;
  final String? value;
  final String hint;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const DropField(
      {super.key, required this.label, required this.value, required this.hint, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final filled = value != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 6, 2),
      decoration: BoxDecoration(
        color: filled ? kFilled : kEmpty,
        border: Border.all(color: filled ? kFilledBorder : kEmptyBorder, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 0.8, color: kLabel)),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: kPanel,
              hint: Text(hint, style: TextStyle(fontFamily: kBody, fontSize: 16, color: kLabel)),
              style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w500, fontSize: 16, color: kInk),
              iconEnabledColor: kInk,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

Widget pickChips(List<String> opts, String cur, ValueChanged<String> onPick, {bool bold = false}) {
  return Wrap(
    spacing: 6,
    runSpacing: 4,
    children: opts
        .map((x) => ChoiceChip(
              label: Text(x,
                  style: TextStyle(
                      fontFamily: kBody,
                      fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 13,
                      color: cur == x ? Colors.white : kInk)),
              selected: cur == x,
              showCheckmark: false,
              shape: const StadiumBorder(),
              visualDensity: VisualDensity.compact,
              selectedColor: kBlue,
              backgroundColor: kEmpty,
              side: BorderSide(color: cur == x ? kBlue : kEmptyBorder),
              onSelected: (_) => onPick(x),
            ))
        .toList(),
  );
}

class BigButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final int kind;
  final bool compact;

  const BigButton({super.key, required this.text, required this.onTap, this.kind = 0, this.compact = false});

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final bg = kind == 1 ? kBlue : (kind == 2 ? kPanel : kNavy);
    final fg = kind == 2 ? kOutline : Colors.white;
    return SizedBox(
      height: compact ? 44 : 54,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(compact ? 10 : 14),
            side: kind == 2 ? BorderSide(color: kOutline, width: 2) : BorderSide.none,
          ),
        ),
        child: Text(text.toUpperCase(),
            style: TextStyle(fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: compact ? 16 : 19, letterSpacing: 1.1)),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final bool line;
  const SectionLabel(this.text, {super.key, this.line = true});

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Text(text.toUpperCase(),
              style: TextStyle(
                  fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: line ? 2.1 : 1.2, color: line ? kOutline : kInk)),
          if (line) ...[
            const SizedBox(width: 10),
            Expanded(child: Divider(thickness: 2, color: kDivider)),
          ],
        ],
      ),
    );
  }
}

class EntryCard extends StatelessWidget {
  final String chip;
  final String text;
  final Color? chipColor;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const EntryCard({super.key, required this.chip, required this.text, required this.onTap, this.onDelete, this.chipColor});

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    return Material(
      color: kPanel,
      elevation: Pal.dark ? 0 : 2,
      shadowColor: const Color(0x3314201C),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: chipColor ?? kBlue, borderRadius: BorderRadius.circular(999)),
                child: Text(chip.toUpperCase(),
                    style: const TextStyle(
                        fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 1.2, color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 17, color: kInk)),
              ),
              if (onDelete != null) IconButton(onPressed: onDelete, icon: Icon(Icons.delete_outline, color: kDanger)),
            ],
          ),
        ),
      ),
    );
  }
}

class CompactCard extends StatelessWidget {
  final String title;
  final String sub;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const CompactCard({super.key, required this.title, required this.sub, required this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    return Material(
      color: kPanel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kEmptyBorder)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w700, fontSize: 14, color: kInk)),
                    if (sub.isNotEmpty)
                      Text(sub, style: TextStyle(fontFamily: kBody, fontSize: 12, color: kLabel)),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                    visualDensity: VisualDensity.compact, onPressed: onDelete, icon: Icon(Icons.delete_outline, color: kDanger)),
            ],
          ),
        ),
      ),
    );
  }
}

class MiniField extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final FieldKind kind;

  const MiniField({super.key, required this.value, required this.onChanged, this.kind = FieldKind.number});

  @override
  State<MiniField> createState() => _MiniFieldState();
}

class _MiniFieldState extends State<MiniField> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(MiniField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _c.text) {
      _c.value = TextEditingValue(
          text: widget.value, selection: TextSelection.collapsed(offset: widget.value.length));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final filled = _c.text.trim().isNotEmpty;
    final border = filled ? kFilledBorder : kEmptyBorder;
    OutlineInputBorder ob(Color c, double w) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: w));
    return SizedBox(
      height: 38,
      child: TextField(
        controller: _c,
        keyboardType: widget.kind == FieldKind.number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w500, fontSize: 15, color: kInk),
        onChanged: (v) {
          widget.onChanged(v);
          setState(() {});
        },
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: filled ? kFilled : kEmpty,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          enabledBorder: ob(border, 1.5),
          focusedBorder: ob(kBlue, 2),
          border: ob(border, 1.5),
        ),
      ),
    );
  }
}
