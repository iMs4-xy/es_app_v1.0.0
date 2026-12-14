import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  late SharedPreferences _p;
  String rank = '';
  String name = '';
  bool setupDone = false;
  String role = 'FLC';
  Set<String> seen = {};
  final ValueNotifier<String> themeMode = ValueNotifier<String>('system');
  final ValueNotifier<int> flyFreq = ValueNotifier<int>(1);

  bool get isWlc => role == 'WLC';
  List<Jet> get myJets => jets.where((j) => j.role == role).toList();
  List<Jet> jets = [];

  String get who => '$rank $name'.trim();

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    await Templates.load();
    rank = _p.getString('rank') ?? '';
    name = _p.getString('name') ?? '';
    setupDone = _p.getBool('setupDone') ?? false;
    role = _p.getString('role') ?? 'FLC';
    seen = (_p.getStringList('seen') ?? <String>[]).toSet();
    themeMode.value = _p.getString('themeMode') ?? 'system';
    flyFreq.value = (_p.getInt('flyFreq') ?? 1).clamp(0, 4).toInt();
    final raw = _p.getString('jets');
    if (raw != null) {
      try {
        jets = (jsonDecode(raw) as List)
            .map((e) => Jet.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        jets = [];
      }
    }
  }

  Future<void> saveProfile(String r, String n, {String? roleName}) async {
    rank = r.trim();
    name = n.trim();
    if (roleName != null) {
      role = roleName;
      await _p.setString('role', role);
    }
    setupDone = true;
    await _p.setString('rank', rank);
    await _p.setString('name', name);
    await _p.setBool('setupDone', true);
    notifyListeners();
  }

  void markSeen(String id) {
    if (seen.add(id)) {
      _p.setStringList('seen', seen.toList());
    }
  }

  Future<void> setTheme(String mode) async {
    themeMode.value = mode;
    await _p.setString('themeMode', mode);
  }

  Future<void> setFlyFreq(int v) async {
    flyFreq.value = v;
    await _p.setInt('flyFreq', v);
  }

  Future<void> persist() async {
    await _p.setString('jets', jsonEncode(jets.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  String todayCode() {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}${two(d.month)}${two(d.year % 100)}';
  }

  Jet newJet() {
    final j = Jet(id: DateTime.now().microsecondsSinceEpoch.toString(), date: todayCode(), role: role);
    jets.add(j);
    persist();
    return j;
  }

  Future<void> deleteJet(Jet j) async {
    jets.remove(j);
    await persist();
  }
}
