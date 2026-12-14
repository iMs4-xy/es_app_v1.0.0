import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'export.dart';
import 'flyover.dart';
import 'models.dart';
import 'store.dart';
import 'theme.dart';

Future<bool> confirmDelete(BuildContext context, String what) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('Delete $what?'),
      content: const Text('This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
      ],
    ),
  );
  return r ?? false;
}

TextStyle get _bodyStyle => TextStyle(fontFamily: kBody, fontSize: 17, color: kText, height: 1.35);
TextStyle get _rowName =>
    TextStyle(fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.4, color: kInk);
TextStyle get _colLabel =>
    TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 0.8, color: kLabel);

Widget choiceChips(String current, ValueChanged<String> onPick) =>
    pickChips(['INSTALLED', 'REMOVED'], current, onPick, bold: true);

Widget bigCards(List<List<String>> items, String cur, ValueChanged<String> pick, {double bigSize = 24}) {
  Widget card(String r, String big, String sub) {
    final sel = cur == r;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => pick(r),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: sel ? kBlue : kEmpty,
            border: Border.all(color: sel ? kBlue : kEmptyBorder, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(big,
                  style: TextStyle(
                      fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: bigSize, letterSpacing: 1, color: sel ? Colors.white : kInk)),
              Text(sub, style: TextStyle(fontFamily: kBody, fontSize: 11, color: sel ? Colors.white : kLabel)),
            ],
          ),
        ),
      ),
    );
  }

  final cards = <Widget>[];
  for (var i = 0; i < items.length; i++) {
    if (i > 0) cards.add(const SizedBox(width: 10));
    cards.add(card(items[i][0], items[i][1], items[i][2]));
  }
  return Row(children: cards);
}

Widget roleCards(String cur, ValueChanged<String> pick) => withNew(
      bigCards([
        ['FLC', 'FLC', 'FLIGHT LINE CREW'],
        ['WLC', 'WLC', 'WEAPON LOAD CREW'],
      ], cur, pick),
      'role',
    );

Widget flyoverSlider(BuildContext context, VoidCallback refresh) {
  final f = Store.instance.flyFreq.value;
  return withNew(
    Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: kBlue,
            inactiveTrackColor: kEmptyBorder,
            thumbColor: kBlue,
            activeTickMarkColor: Colors.white,
            inactiveTickMarkColor: kLabel,
            valueIndicatorColor: kBlue,
          ),
          child: Slider(
            value: f.toDouble(),
            min: 0,
            max: 4,
            divisions: 4,
            label: kFlyFreqNames[f],
            onChanged: (x) {
              final n = x.round();
              if (n != Store.instance.flyFreq.value) {
                Store.instance.setFlyFreq(n);
                refresh();
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < kFlyFreqNames.length; i++)
                Text(kFlyFreqNames[i],
                    style: TextStyle(
                        fontFamily: kBody,
                        fontSize: 12,
                        fontWeight: i == f ? FontWeight.w700 : FontWeight.w500,
                        color: i == f ? kBlue : kLabel)),
            ],
          ),
        ),
      ],
    ),
    'flyfreq',
  );
}

Widget themeCards(String cur, ValueChanged<String> pick) => withNew(
      bigCards([
        ['light', 'LIGHT', 'ALWAYS LIGHT'],
        ['dark', 'DARK', 'ALWAYS DARK'],
        ['system', 'AUTO', 'FOLLOW DEVICE'],
      ], cur, pick),
      'appearance',
    );

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  String rank = '';
  String name = '';
  String role = 'FLC';

  Future<void> _go() async {
    await Store.instance.saveProfile(rank, name, roleName: role);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    return PageShell(
      title: 'Welcome',
      sub: 'Step 1 of 1',
      children: [
        Text('Tell the app who you are once. It fills this into every form for you, and you can change it later in Settings.',
            style: _bodyStyle),
        roleCards(role, (r) => setState(() => role = r)),
        ColorField(label: 'Rank', value: rank, onChanged: (v) => rank = v),
        ColorField(label: 'Name', value: name, onChanged: (v) => name = v),
        BigButton(text: 'Save and continue', kind: 1, onTap: _go),
      ],
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String rank = Store.instance.rank;
  late String name = Store.instance.name;
  late String role = Store.instance.role;

  Future<void> _save() async {
    if (role != Store.instance.role) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Switch to $role?'),
          content: const Text('The forms and wording lists will change. Unfinished files stay saved under each role.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Switch')),
          ],
        ),
      );
      if (ok != true) return;
    }
    await Store.instance.saveProfile(rank, name, roleName: role);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final mode = Store.instance.themeMode.value;
    return PageShell(
      title: 'Settings',
      sub: 'Confidential',
      onBack: () => Navigator.of(context).pop(),
      children: [
        ColorField(label: 'Rank', value: rank, onChanged: (v) => rank = v),
        ColorField(label: 'Name', value: name, onChanged: (v) => name = v),
        const SectionLabel('Pick your Poison'),
        roleCards(role, (r) => setState(() => role = r)),
        const SectionLabel('Appearance'),
        themeCards(mode, (v) async {
          await Store.instance.setTheme(v);
          if (mounted) setState(() {});
        }),
        const SectionLabel('Jet flyover'),
        flyoverSlider(context, () {
          if (mounted) setState(() {});
        }),
        Text('How often the jets fly across the home screen. Phones only.',
            style: TextStyle(fontFamily: kBody, fontSize: 13, color: kLabel)),
        BigButton(text: 'Save', kind: 1, onTap: _save),
      ],
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _open(Jet j) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => JetScreen(jet: j)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final s = Store.instance;
    final jets = s.myJets;
    final page = PageShell(
      title: s.isWlc ? 'WLC ES' : 'FLC ES',
      sub: s.isWlc ? 'Weapon load crew' : 'Flight line crew',
      tall: true,
      behind: JetFlyover.supported(context) ? const JetFlyover() : null,
      footer: BigButton(
        text: 'Settings',
        kind: 2,
        onTap: () async {
          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
          if (mounted) setState(() {});
        },
      ),
      children: [
        Text(s.who.isEmpty ? 'Welcome.' : 'Welcome back, ${s.who}.', style: _bodyStyle),
        SizedBox(
          height: 100,
          child: ElevatedButton(
            onPressed: () => _open(s.newJet()),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBlue,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('+  CREATE ES',
                style: TextStyle(fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: 32, letterSpacing: 2.5)),
          ),
        ),
        if (jets.isNotEmpty) const SectionLabel('In progress'),
        for (final j in jets)
          EntryCard(
            key: ObjectKey(j),
            chip: 'Jet',
            chipColor: kNavy,
            text:
                '${j.tail.trim().isEmpty ? 'No tail yet' : j.tail.trim()}  ·  ${j.date}  ·  ${j.servicings.length + j.jobs.length} entries',
            onTap: () => _open(j),
            onDelete: () async {
              if (!await confirmDelete(context, 'this jet file')) return;
              await Store.instance.deleteJet(j);
              if (mounted) setState(() {});
            },
          ),
      ],
    );
    return page;
  }
}

class JetScreen extends StatefulWidget {
  final Jet jet;
  const JetScreen({super.key, required this.jet});
  @override
  State<JetScreen> createState() => _JetScreenState();
}

class _JetScreenState extends State<JetScreen> {
  Jet get jet => widget.jet;
  bool get wlc => jet.role == 'WLC';

  void _changed() {
    setState(() {});
    Store.instance.persist();
  }

  Future<void> _addServicing() async {
    if (jet.servicings.length >= kMaxServicings) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('The template holds up to 8 servicings per jet.')));
      return;
    }
    final s = Servicing(doneBy: Store.instance.who, wlc: wlc);
    jet.servicings.add(s);
    Store.instance.persist();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ServicingScreen(servicing: s)));
    if (mounted) setState(() {});
  }

  Future<void> _addJob() async {
    final j = JobEntry();
    jet.jobs.add(j);
    Store.instance.persist();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => JobScreen(job: j, wlc: wlc)));
    if (mounted) setState(() {});
  }

  Future<void> _finish() async {
    try {
      final bytes = await buildWorkbook(jet);
      final name = jet.fileName;
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Save ES file',
        fileName: name,
        bytes: bytes,
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (uri == null) return;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved $name')));
    } catch (e, st) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Could not save the file'),
          content: SingleChildScrollView(child: Text('$e\n\n$st')),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
    }
  }

  String _jobTitle(JobEntry e) {
    final t = Templates.find(e.tplId);
    if (t == null) return 'New job';
    if (t.side) return e.side.isEmpty ? 'MAIN TIRE CHANGE' : '${e.side} TIRE CHANGE';
    if (t.choice && e.choice.isNotEmpty) return t.shortFor(e.choice);
    return t.title;
  }

  String _jobSub(JobEntry e) {
    final a = e.open.trim();
    final b = e.close.trim();
    if (a.isEmpty && b.isEmpty) return '';
    return '$a \u2013 $b';
  }

  String _opSummary(Servicing s) {
    final out = <String>[];
    for (final o in s.ops) {
      final t = Templates.find(o.tplId);
      if (t == null) continue;
      out.add(o.choice.isEmpty ? t.title : '${t.title} ${o.choice}');
    }
    return out.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final empty = jet.servicings.isEmpty && jet.jobs.isEmpty;
    return PageShell(
      title: jet.tail.trim().isEmpty ? 'New jet' : 'Tail ${jet.tail.trim()}',
      sub: 'Jet file',
      compact: true,
      gap: 8,
      onBack: () => Navigator.of(context).pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: BigButton(text: 'Add servicing', kind: 1, compact: true, onTap: _addServicing)),
              const SizedBox(width: 8),
              Expanded(child: BigButton(text: 'Add job', kind: 1, compact: true, onTap: _addJob)),
            ],
          ),
          const SizedBox(height: 8),
          BigButton(text: 'Finish and save', kind: 2, compact: true, onTap: _finish),
        ],
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: CField(
                    label: 'Tail',
                    value: jet.tail,
                    onChanged: (v) {
                      jet.tail = v;
                      _changed();
                    })),
            const SizedBox(width: 8),
            Expanded(
                child: CField(
                    label: 'Date (DDMMYY)',
                    value: jet.date,
                    kind: FieldKind.date,
                    onChanged: (v) {
                      jet.date = v;
                      _changed();
                    })),
          ],
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(color: kNavy, borderRadius: BorderRadius.circular(8)),
          child: Text(jet.fileName, style: const TextStyle(fontFamily: kBody, fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white)),
        ),
        const SectionLabel('Entries', line: false),
        if (empty) Text('Nothing added yet. Add a servicing or a job below.', style: _bodyStyle),
        for (final s in jet.servicings)
          CompactCard(
            key: ObjectKey(s),
            title: 'Servicing \u00b7 ${s.type.isEmpty ? 'New' : s.shortName}',
            sub: _opSummary(s),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ServicingScreen(servicing: s)));
              if (mounted) setState(() {});
            },
            onDelete: () async {
              if (!await confirmDelete(context, 'this servicing')) return;
              jet.servicings.remove(s);
              _changed();
            },
          ),
        for (final e in jet.jobs)
          CompactCard(
            key: ObjectKey(e),
            title: '${e.isMisc ? 'Misc' : 'Job'} \u00b7 ${_jobTitle(e)}',
            sub: _jobSub(e),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => JobScreen(job: e, wlc: wlc)));
              if (mounted) setState(() {});
            },
            onDelete: () async {
              if (!await confirmDelete(context, 'this job')) return;
              jet.jobs.remove(e);
              _changed();
            },
          ),
      ],
    );
  }
}

class ServicingScreen extends StatefulWidget {
  final Servicing servicing;
  const ServicingScreen({super.key, required this.servicing});
  @override
  State<ServicingScreen> createState() => _ServicingScreenState();
}

class _ServicingScreenState extends State<ServicingScreen> {
  Servicing get s => widget.servicing;

  late bool openFuel = !s.wlc;
  late bool openOil = !s.wlc;
  late bool openHours = !s.wlc;

  void _p() => Store.instance.persist();

  void _edited() {
    setState(() {});
    _p();
  }

  int _filled(List<String> a, List<String> b, List<int> idx) {
    var n = 0;
    for (final i in idx) {
      if (a[i].trim().isNotEmpty) n++;
      if (b[i].trim().isNotEmpty) n++;
    }
    return n;
  }

  Widget _bar(String title, int filled, int total, bool open, VoidCallback onTap) {
    final on = filled > 0;
    final fg = on ? Colors.white : kOutline;
    return Material(
      color: on ? kBlue : kPanel,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: SizedBox(
          height: 38,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                    child: Text(title.toUpperCase(),
                        style: TextStyle(fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 1, color: fg))),
                Text('$filled / $total filled',
                    style: TextStyle(fontFamily: kBody, fontWeight: FontWeight.w600, fontSize: 12, color: fg)),
                Icon(open ? Icons.expand_less : Icons.expand_more, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _diffTyped(int i, String v) {
    if (i > 3) return;
    final pair = i < 2 ? 0 : 1;
    final partner = i ^ 1;
    final state = s.pairState[pair];
    if (state == 9) return;
    if (state == -1) {
      if (s.hrsDiff[partner].trim().isNotEmpty) {
        s.pairState[pair] = 9;
        return;
      }
      s.pairState[pair] = i;
    } else if (state != i) {
      s.pairState[pair] = 9;
      return;
    }
    s.hrsDiff[partner] = v;
  }

  Widget _row(String key, String name, List<String> a, List<String> b, int i, {void Function(int, String)? onB}) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          SizedBox(width: 66, child: Text(name, style: _rowName)),
          Expanded(
              child: MiniField(
                  key: ValueKey('$key-a-$i'),
                  value: a[i],
                  onChanged: (v) {
                    a[i] = v;
                    _edited();
                  })),
          const SizedBox(width: 8),
          Expanded(
              child: MiniField(
                  key: ValueKey('$key-b-$i'),
                  value: b[i],
                  onChanged: (v) {
                    b[i] = v;
                    if (onB != null) onB(i, v);
                    _edited();
                  })),
        ],
      ),
    );
  }

  List<Widget> _section({
    required String key,
    required String title,
    required List<String> names,
    required List<int> idx,
    required List<String> a,
    required List<String> b,
    required String l1,
    required String l2,
    required bool open,
    required VoidCallback toggle,
    void Function(int, String)? onB,
  }) {
    return [
      _bar(title, _filled(a, b, idx), idx.length * 2, open, toggle),
      if (open)
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: 66),
                  Expanded(child: Text(l1, style: _colLabel)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l2, style: _colLabel)),
                ],
              ),
              for (final i in idx) _row(key, names[i], a, b, i, onB: onB),
            ],
          ),
        ),
    ];
  }

  Widget _opCard(OpEntry op, int n) {
    final t = Templates.find(op.tplId);
    final fields = <Widget>[];
    if (t != null) {
      for (var i = 0; i < t.labels.length; i++) {
        void set(String v) {
          while (op.values.length <= i) {
            op.values.add('');
          }
          op.values[i] = v;
          _p();
        }

        final key = ValueKey('${op.hashCode}-${t.id}-$i');
        final val = i < op.values.length ? op.values[i] : '';
        fields.add(const SizedBox(height: 8));
        fields.add(t.multi.contains(i)
            ? NamesField(key: key, label: t.labels[i], value: val, onChanged: set)
            : CField(key: key, label: t.labels[i], value: val, onChanged: set));
      }
    }
    return Container(
      key: ObjectKey(op),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kEmptyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text('SERVICING ${n + 1}',
                      style: TextStyle(fontFamily: kCond, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 0.8, color: kInk))),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  setState(() => s.ops.remove(op));
                  _p();
                },
                icon: Icon(Icons.delete_outline, color: kDanger),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropField(
                  key: ValueKey('dd-${op.hashCode}-${op.tplId}'),
                  label: 'Servicing',
                  value: t?.id,
                  hint: 'Choose servicing',
                  items: Templates.opsFor(s.wlc)
                      .map((x) => DropdownMenuItem<String>(value: x.id, child: Text(x.title, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    final nt = Templates.find(id);
                    if (nt == null) return;
                    setState(() {
                      op.tplId = id;
                      op.choice = '';
                      op.values = List<String>.generate(nt.labels.length, (_) => '');
                    });
                    _p();
                  },
                ),
                if (t != null && t.choice)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: choiceChips(op.choice, (v) {
                      setState(() => op.choice = v);
                      _p();
                    }),
                  ),
                ...fields,
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: CField(
                            label: 'Open',
                            kind: FieldKind.time,
                            value: op.open,
                            onChanged: (v) {
                              op.open = v;
                              _p();
                            })),
                    const SizedBox(width: 8),
                    Expanded(
                        child: CField(
                            label: 'Close',
                            kind: FieldKind.time,
                            value: op.close,
                            onChanged: (v) {
                              op.close = v;
                              _p();
                            })),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    const fuelNames = ['INT', 'LH WT', 'RH WT', 'CL', 'CFT'];
    const oilNames = ['ENG OIL', 'NOSE', 'LH', 'RH', 'H70', 'LOX'];
    const hrNames = ['AFH', 'EFT', 'JFS', 'LANDING', 'ARREST'];
    final refuel = s.isRefuel;
    final oilIdx = s.showTires ? [0, 1, 2, 3, 4, 5] : [0, 4, 5];
    return PageShell(
      title: 'New servicing',
      sub: 'Edit servicing',
      compact: true,
      gap: 8,
      onBack: () => Navigator.of(context).pop(),
      children: [
        pickChips(Templates.typesFor(s.wlc), s.type, (t) {
          setState(() => s.type = t);
          _p();
        }),
        if (refuel)
          Text('Worked out from the fuel boxes: ${s.refuelWord}',
              style: TextStyle(fontFamily: kBody, fontSize: 13, color: kLabel)),
        if (s.isOthers)
          CField(
              label: 'Specify',
              value: s.specify,
              onChanged: (v) {
                s.specify = v;
                _p();
              }),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: CField(
                    label: 'Start time',
                    kind: FieldKind.time,
                    value: s.start,
                    onChanged: (v) {
                      s.start = v;
                      _p();
                    })),
            const SizedBox(width: 8),
            Expanded(
                child: CField(
                    label: 'Done by',
                    value: s.doneBy,
                    onChanged: (v) {
                      s.doneBy = v;
                      _p();
                    })),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: CField(
                    label: 'FFF signed by',
                    value: s.fff,
                    onChanged: (v) {
                      s.fff = v;
                      _p();
                    })),
            const SizedBox(width: 8),
            Expanded(
                child: CField(
                    label: 'FFF / end time',
                    kind: FieldKind.time,
                    value: s.fffEnd,
                    onChanged: (v) {
                      s.fffEnd = v;
                      _p();
                    })),
          ],
        ),
        ..._section(
          key: 'fuel',
          title: 'Fuel',
          names: fuelNames,
          idx: const [0, 1, 2, 3, 4],
          a: s.fuelSvc,
          b: s.fuelTot,
          l1: 'SVC',
          l2: 'TOTAL',
          open: openFuel,
          toggle: () => setState(() => openFuel = !openFuel),
        ),
        if (!refuel)
          ..._section(
            key: 'oil',
            title: 'Oil / misc',
            names: oilNames,
            idx: oilIdx,
            a: s.oilSvc,
            b: s.oilTot,
            l1: 'SVC',
            l2: 'TOTAL',
            open: openOil,
            toggle: () => setState(() => openOil = !openOil),
          ),
        if (!refuel)
          ..._section(
            key: 'hrs',
            title: 'Hours and landings',
            names: hrNames,
            idx: const [0, 1, 2, 3, 4],
            a: s.hrsTot,
            b: s.hrsDiff,
            l1: 'TOTAL',
            l2: 'DIFFERENCE',
            open: openHours,
            toggle: () => setState(() => openHours = !openHours),
            onB: _diffTyped,
          ),
        const SectionLabel('Servicings', line: false),
        for (var i = 0; i < s.ops.length; i++) _opCard(s.ops[i], i),
        BigButton(
          text: 'Add servicings',
          kind: 2,
          compact: true,
          onTap: s.ops.length >= 10
              ? null
              : () {
                  setState(() => s.ops.add(OpEntry()));
                  _p();
                },
        ),
        BigButton(text: 'Save servicing', kind: 1, compact: true, onTap: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class JobScreen extends StatefulWidget {
  final JobEntry job;
  final bool wlc;
  const JobScreen({super.key, required this.job, this.wlc = false});
  @override
  State<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<JobScreen> {
  JobEntry get job => widget.job;

  void _p() => Store.instance.persist();

  @override
  Widget build(BuildContext context) {
    Pal.sync(context);
    final t = Templates.find(job.tplId);
    final fields = <Widget>[];
    if (t != null) {
      for (var i = 0; i < t.labels.length; i++) {
        void set(String v) {
          while (job.values.length <= i) {
            job.values.add('');
          }
          job.values[i] = v;
          _p();
        }

        final key = ValueKey('${job.hashCode}-${t.id}-$i');
        final val = i < job.values.length ? job.values[i] : '';
        fields.add(t.multi.contains(i)
            ? NamesField(key: key, label: t.labels[i], value: val, onChanged: set)
            : CField(key: key, label: t.labels[i], value: val, onChanged: set));
      }
    }
    final items = <DropdownMenuItem<String>>[
      ...Templates.jobsFor(widget.wlc)
          .map((x) => DropdownMenuItem<String>(value: x.id, child: Text(x.title, overflow: TextOverflow.ellipsis))),
      ...Templates.misc
          .map((x) => DropdownMenuItem<String>(value: x.id, child: Text('MISC: ${x.title}', overflow: TextOverflow.ellipsis))),
    ];
    return PageShell(
      title: 'New job',
      sub: 'Edit job',
      compact: true,
      gap: 8,
      onBack: () => Navigator.of(context).pop(),
      children: [
        DropField(
          key: ValueKey('jd-${job.hashCode}-${job.tplId}'),
          label: 'Job',
          value: t?.id,
          hint: 'Choose a job',
          items: items,
          onChanged: (id) {
            if (id == null) return;
            final nt = Templates.find(id);
            if (nt == null) return;
            setState(() {
              job.tplId = id;
              job.side = '';
              job.choice = '';
              job.values = List<String>.generate(nt.labels.length, (_) => '');
            });
            _p();
          },
        ),
        if (t != null && t.side)
          pickChips(['LH', 'RH'], job.side, (v) {
            setState(() => job.side = v);
            _p();
          }, bold: true),
        if (t != null && t.choice) choiceChips(job.choice, (v) {
          setState(() => job.choice = v);
          _p();
        }),
        ...fields,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: CField(
                    label: 'Open',
                    kind: FieldKind.time,
                    value: job.open,
                    onChanged: (v) {
                      job.open = v;
                      _p();
                    })),
            const SizedBox(width: 8),
            Expanded(
                child: CField(
                    label: 'Close',
                    kind: FieldKind.time,
                    value: job.close,
                    onChanged: (v) {
                      job.close = v;
                      _p();
                    })),
          ],
        ),
        BigButton(text: 'Save job', kind: 1, compact: true, onTap: () => Navigator.of(context).pop()),
      ],
    );
  }
}
