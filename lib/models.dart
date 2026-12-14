import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

List<String> _list(dynamic v, int n) {
  final out = <String>[];
  if (v is List) {
    for (final e in v) {
      out.add(e.toString());
    }
  }
  while (out.length < n) {
    out.add('');
  }
  return out;
}

class Tpl {
  final String id;
  final String title;
  final String short;
  final bool side;
  final bool choice;
  final List<String> segs;
  final List<String> labels;
  final String? fmt;
  final List<String> dflt;
  final List<int> multi;
  final bool wlc;

  Tpl({
    required this.id,
    required this.title,
    required this.short,
    required this.side,
    required this.segs,
    required this.labels,
    this.choice = false,
    this.fmt,
    this.dflt = const [],
    this.multi = const [],
    this.wlc = false,
  });

  factory Tpl.fromJson(Map<String, dynamic> j) => Tpl(
        id: j['id'] as String,
        title: j['title'] as String,
        short: (j['short'] ?? '') as String,
        side: (j['side'] ?? false) as bool,
        choice: (j['choice'] ?? false) as bool,
        segs: List<String>.from((j['segs'] ?? []) as List),
        labels: List<String>.from(j['labels'] as List),
        fmt: j['fmt'] as String?,
        dflt: List<String>.from((j['dflt'] ?? []) as List),
        multi: List<int>.from((j['multi'] ?? []) as List),
        wlc: (j['wlc'] ?? false) as bool,
      );

  String shortFor(String pick) {
    if (choice && pick.isNotEmpty) {
      return short.replaceAll('INSTALLATION/REMOVAL', pick == 'REMOVED' ? 'REMOVAL' : 'INSTALLATION');
    }
    return short;
  }

  String _fmtText(List<String> values) {
    return fmt!.replaceAllMapped(RegExp(r'\{(\d+)\}'), (mm) {
      final i = int.parse(mm.group(1)!);
      final raw = i < values.length ? values[i] : '';
      final v = raw.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).join(', ');
      if (v.isEmpty) {
        return i < dflt.length ? dflt[i] : '';
      }
      return v;
    });
  }

  String render(List<String> values, {String sideChoice = '', String choice = ''}) {
    final b = StringBuffer();
    for (var i = 0; i < segs.length; i++) {
      b.write(segs[i]);
      if (i < labels.length) {
        final v = i < values.length ? values[i].trim() : '';
        if (v.isNotEmpty) {
          b.write(' $v');
        }
      }
    }
    var t = fmt != null ? _fmtText(values).trimLeft() : b.toString().trimLeft();
    if (sideChoice.isNotEmpty) {
      t = t.replaceAll('LH/RH', sideChoice);
    }
    if (choice.isNotEmpty) {
      final noun = choice == 'REMOVED' ? 'REMOVAL' : 'INSTALLATION';
      t = t
          .replaceAll(
              RegExp(r'INSTALLED\s*(/|AND|&)\s*REMOVED|REMOVED\s*(/|AND|&)\s*INSTALLED|INSTALL\s*(/|AND|&)\s*REMOVED?|REMOVE\s*(/|AND|&)\s*INSTALLED?',
                  caseSensitive: false),
              choice)
          .replaceAll(
              RegExp(r'INSTALLATION\s*(/|AND|&)\s*REMOVAL|REMOVAL\s*(/|AND|&)\s*INSTALLATION', caseSensitive: false),
              noun)
          .replaceAll(RegExp(r'^(INSTALLATION|REMOVAL)[ \t]*$', multiLine: true), noun);
    }
    return t;
  }
}

class Templates {
  static List<String> servicingTypes = [];
  static List<Tpl> ops = [];
  static List<Tpl> jobs = [];
  static List<Tpl> misc = [];
  static List<Tpl> wlcOps = [];
  static List<Tpl> wlcJobs = [];

  static List<Tpl> opsFor(bool w) => w ? [...wlcOps, otherOp] : ops;
  static List<Tpl> jobsFor(bool w) => w ? wlcJobs : jobs;
  static List<String> typesFor(bool w) =>
      w ? servicingTypes.where((t) => !t.toUpperCase().startsWith('REFUEL')).toList() : servicingTypes;

  static final Tpl otherOp = Tpl(
    id: 'opOther',
    title: 'OTHER (TYPE YOUR OWN WORDING)',
    short: '',
    side: false,
    segs: ['', ''],
    labels: ['Description'],
  );

  static Future<void> load() async {
    final raw = await rootBundle.loadString('assets/templates.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    servicingTypes = List<String>.from(j['servicingTypes'] as List);
    ops = (j['ops'] as List)
        .map((e) => Tpl.fromJson(e as Map<String, dynamic>))
        .toList();
    ops.add(otherOp);
    jobs = (j['jobs'] as List)
        .map((e) => Tpl.fromJson(e as Map<String, dynamic>))
        .toList();
    misc = (j['misc'] as List)
        .map((e) => Tpl.fromJson(e as Map<String, dynamic>))
        .toList();
    wlcOps = ((j['wlcOps'] ?? []) as List).map((e) => Tpl.fromJson(e as Map<String, dynamic>)).toList();
    wlcJobs = ((j['wlcJobs'] ?? []) as List).map((e) => Tpl.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Tpl? find(String id) {
    for (final t in [...ops, ...jobs, ...misc, ...wlcOps, ...wlcJobs]) {
      if (t.id == id) {
        return t;
      }
    }
    return null;
  }
}

class OpEntry {
  String tplId;
  List<String> values;
  String open;
  String close;
  String choice;

  OpEntry({this.tplId = '', List<String>? values, this.open = '', this.close = '', this.choice = ''})
      : values = values ?? [];

  Map<String, dynamic> toJson() => {'t': tplId, 'v': values, 'o': open, 'c': close, 'x': choice};

  factory OpEntry.fromJson(Map<String, dynamic> j) => OpEntry(
        tplId: (j['t'] ?? '') as String,
        values: _list(j['v'], 0),
        open: (j['o'] ?? '') as String,
        close: (j['c'] ?? '') as String,
        choice: (j['x'] ?? '') as String,
      );
}

class JobEntry {
  String tplId;
  List<String> values;
  String open;
  String close;
  String side;
  String choice;

  JobEntry(
      {this.tplId = '',
      List<String>? values,
      this.open = '',
      this.close = '',
      this.side = '',
      this.choice = ''})
      : values = values ?? [];

  bool get isMisc => tplId.startsWith('misc');

  Map<String, dynamic> toJson() =>
      {'t': tplId, 'v': values, 'o': open, 'c': close, 's': side, 'x': choice};

  factory JobEntry.fromJson(Map<String, dynamic> j) => JobEntry(
        tplId: (j['t'] ?? '') as String,
        values: _list(j['v'], 0),
        open: (j['o'] ?? '') as String,
        close: (j['c'] ?? '') as String,
        side: (j['s'] ?? '') as String,
        choice: (j['x'] ?? '') as String,
      );
}

class Servicing {
  String type;
  String specify;
  String start;
  String doneBy;
  String fff;
  String fffEnd;
  List<String> fuelSvc;
  List<String> fuelTot;
  List<String> oilSvc;
  List<String> oilTot;
  List<String> hrsTot;
  List<String> hrsDiff;
  List<OpEntry> ops;
  bool wlc;
  List<int> pairState;

  Servicing({
    this.type = '',
    this.specify = '',
    this.start = '',
    this.doneBy = '',
    this.fff = '',
    this.fffEnd = '',
    this.wlc = false,
  })  : fuelSvc = List.filled(5, ''),
        fuelTot = List.filled(5, ''),
        oilSvc = List.filled(6, ''),
        oilTot = List.filled(6, ''),
        hrsTot = List.filled(5, ''),
        hrsDiff = List.filled(5, ''),
        pairState = [-1, -1],
        ops = [] {
    if (!wlc) {
      oilTot[4] = '100';
    }
  }

  bool get isOthers => type.toUpperCase().startsWith('OTHERS');

  bool get isRefuel => type.trim().toUpperCase().startsWith('REFUEL');

  bool get showTires {
    final t = type.trim().toUpperCase();
    return t == 'BF' || t == 'WAI';
  }

  String get refuelWord {
    var refuel = false;
    var defuel = false;
    for (var i = 0; i < 5; i++) {
      final svc = double.tryParse(fuelSvc[i].trim());
      final tot = double.tryParse(fuelTot[i].trim());
      if (svc == null || tot == null) {
        continue;
      }
      if (tot >= svc) {
        refuel = true;
      } else {
        defuel = true;
      }
    }
    if (refuel) return 'REFUELING';
    if (defuel) return 'DEFUELING';
    return 'REFUELING / DEFUELING';
  }

  String get typeLabel => isRefuel ? refuelWord : type.trim();

  String get shortName {
    if (isOthers) {
      return specify.trim().isNotEmpty ? specify.trim() : 'OTHERS';
    }
    return typeLabel;
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'specify': specify,
        'start': start,
        'doneBy': doneBy,
        'fff': fff,
        'fffEnd': fffEnd,
        'wlc': wlc,
        'ps': pairState,
        'fuelSvc': fuelSvc,
        'fuelTot': fuelTot,
        'oilSvc': oilSvc,
        'oilTot': oilTot,
        'hrsTot': hrsTot,
        'hrsDiff': hrsDiff,
        'ops': ops.map((e) => e.toJson()).toList(),
      };

  factory Servicing.fromJson(Map<String, dynamic> j) {
    final s = Servicing(
      type: (j['type'] ?? '') as String,
      specify: (j['specify'] ?? '') as String,
      start: (j['start'] ?? '') as String,
      doneBy: (j['doneBy'] ?? '') as String,
      fff: (j['fff'] ?? '') as String,
      fffEnd: (j['fffEnd'] ?? '') as String,
      wlc: (j['wlc'] ?? false) as bool,
    );
    s.fuelSvc = _list(j['fuelSvc'], 5);
    s.fuelTot = _list(j['fuelTot'], 5);
    s.oilSvc = _list(j['oilSvc'], 6);
    s.oilTot = _list(j['oilTot'], 6);
    s.hrsTot = _list(j['hrsTot'], 5);
    s.hrsDiff = _list(j['hrsDiff'], 5);
    final ps = j['ps'];
    if (ps is List && ps.length == 2) {
      s.pairState = [(ps[0] as num).toInt(), (ps[1] as num).toInt()];
    }
    s.ops = ((j['ops'] ?? []) as List)
        .map((e) => OpEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return s;
  }
}

class Jet {
  String id;
  String tail;
  String date;
  List<Servicing> servicings;
  List<JobEntry> jobs;
  String role;

  Jet({required this.id, this.tail = '', this.date = '', this.role = 'FLC'})
      : servicings = [],
        jobs = [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'tail': tail,
        'date': date,
        'role': role,
        'servicings': servicings.map((e) => e.toJson()).toList(),
        'jobs': jobs.map((e) => e.toJson()).toList(),
      };

  factory Jet.fromJson(Map<String, dynamic> j) {
    final jet = Jet(
      id: j['id'] as String,
      tail: (j['tail'] ?? '') as String,
      date: (j['date'] ?? '') as String,
      role: (j['role'] ?? 'FLC') as String,
    );
    jet.servicings = ((j['servicings'] ?? []) as List)
        .map((e) => Servicing.fromJson(e as Map<String, dynamic>))
        .toList();
    jet.jobs = ((j['jobs'] ?? []) as List)
        .map((e) => JobEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return jet;
  }

  List<String> get jobNames {
    final out = <String>[];
    for (final e in jobs) {
      final t = Templates.find(e.tplId);
      if (t == null || t.short.isEmpty) {
        continue;
      }
      var n = t.shortFor(e.choice);
      if (t.side) {
        n = e.side.isEmpty ? 'MAIN TIRE CHANGE' : '${e.side} TIRE CHANGE';
      }
      out.add(n);
    }
    return out;
  }

  String get fileName {
    final parts = <String>[];
    for (final s in servicings) {
      final n = s.shortName;
      if (n.isNotEmpty && !parts.contains(n)) {
        parts.add(n);
      }
    }
    for (final n in jobNames) {
      if (!parts.contains(n)) {
        parts.add(n);
      }
    }
    var head = [date.trim(), tail.trim()].where((e) => e.isNotEmpty).join(' - ');
    if (role == 'WLC') {
      head = head.isEmpty ? 'WPN' : '$head WPN';
    }
    var name = head;
    if (parts.isNotEmpty) {
      name = name.isEmpty ? parts.join(', ') : '$name ${parts.join(', ')}';
    }
    if (name.isEmpty) {
      name = 'ES';
    }
    name = name.replaceAll('/', '-').replaceAll(RegExp(r'[\\:*?"<>|]'), '');
    return '$name.xlsx';
  }
}
