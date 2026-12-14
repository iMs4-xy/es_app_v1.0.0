import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'store.dart';

const List<String> kFlyFreqNames = ['Fast', 'Medium', 'Slow', 'Random', 'Disable'];

const List<List<int>> kTributeDays = [
  [11, 11],
];

class JetFlyover extends StatefulWidget {
  const JetFlyover({super.key});

  static bool supported(BuildContext context) {
    final p = defaultTargetPlatform;
    final phone = !kIsWeb && (p == TargetPlatform.android || p == TargetPlatform.iOS);
    return phone && MediaQuery.of(context).size.shortestSide < 600;
  }

  @override
  State<JetFlyover> createState() => _JetFlyoverState();
}

class _JetFlyoverState extends State<JetFlyover> with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final AnimationController _ctl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));
  Timer? _timer;
  ui.Image? _jet;
  _Display? _display;
  bool _flying = false;

  @override
  void initState() {
    super.initState();
    _loadJet();
    Store.instance.flyFreq.addListener(_onFreq);
    _schedule(first: true);
  }

  @override
  void dispose() {
    Store.instance.flyFreq.removeListener(_onFreq);
    _timer?.cancel();
    _ctl.dispose();
    _jet?.dispose();
    super.dispose();
  }

  void _onFreq() {
    if (!_flying) _schedule(first: true);
  }

  Future<void> _loadJet() async {
    final data = await rootBundle.load('assets/jet.png');
    final img = await decodeImageFromList(data.buffer.asUint8List());
    if (!mounted) {
      img.dispose();
      return;
    }
    _jet = img;
  }

  int _wait(int f, bool first) {
    if (f == 3) return first ? 2 + _rng.nextInt(20) : 1 + _rng.nextInt(14);
    const firstBase = [5, 5, 5];
    const firstSpan = [1, 1, 2];
    const base = [3, 6, 9];
    const span = [2, 4, 8];
    return first ? firstBase[f] + _rng.nextInt(firstSpan[f]) : base[f] + _rng.nextInt(span[f]);
  }

  void _schedule({bool first = false}) {
    _timer?.cancel();
    final f = Store.instance.flyFreq.value;
    if (f >= 4) return;
    _timer = Timer(Duration(seconds: _wait(f, first)), _launch);
  }

  void _launch() {
    if (!mounted) return;
    if (Store.instance.flyFreq.value >= 4) return;
    final route = ModalRoute.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (_jet == null || reduceMotion || (route != null && !route.isCurrent)) {
      _schedule(first: true);
      return;
    }
    final now = DateTime.now();
    final tribute = kTributeDays.any((d) => d[0] == now.month && d[1] == now.day);
    final d = _buildDisplay(MediaQuery.of(context).size, _rng, tribute);
    _display = d;
    _ctl.duration = Duration(milliseconds: d.ms);
    setState(() => _flying = true);
    _ctl.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _flying = false);
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = _display;
    if (!_flying || _jet == null || d == null) return const SizedBox.shrink();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _ctl,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: _FlyPainter(_ctl.value, _jet!, d, dark),
      ),
    );
  }
}

typedef _At = Offset Function(double t);

double _none(double t) => 0.0;

class _Track {
  final _At at;
  final double Function(double) glow;
  _Track(this.at, [this.glow = _none]);
}

class _Flare {
  final int track;
  final double t0;
  final Offset drift;
  _Flare(this.track, this.t0, this.drift);
}

class _Display {
  final List<_Track> tracks;
  final List<_Flare> flares;
  final int ms;
  _Display(this.tracks, this.flares, this.ms);
}

Offset _rot(Offset v, double a) =>
    Offset(v.dx * math.cos(a) - v.dy * math.sin(a), v.dx * math.sin(a) + v.dy * math.cos(a));

double _ease(double x) {
  final c = x.clamp(0.0, 1.0).toDouble();
  return c * c * (3 - 2 * c);
}

double _bump(double t, double c, double w) => math.max(0.0, 1 - (t - c).abs() / w);

_Track _integrate(Offset start, Offset Function(double) vel, [double Function(double) glow = _none]) {
  const n = 200;
  final pts = <Offset>[start];
  for (var i = 0; i < n; i++) {
    pts.add(pts.last + vel(i / n) / n.toDouble());
  }
  return _Track((t) {
    final x = t.clamp(0.0, 1.0).toDouble() * n;
    final i = math.min(n - 1, x.floor());
    return Offset.lerp(pts[i], pts[i + 1], x - i)!;
  }, glow);
}

const List<List<double>> _solo = [
  [0, 0],
];
const List<List<double>> _pair = [
  [0, 0],
  [1, 1],
];
const List<List<double>> _vic = [
  [0, 0],
  [1, -1],
  [1, 1],
];
const List<List<double>> _vee = [
  [0, 0],
  [1, -1],
  [1, 1],
  [2, -2],
  [2, 2],
];
const List<List<double>> _diamond = [
  [0, 0],
  [1, -1],
  [1, 1],
  [2, 0],
];
const List<List<double>> _missing = [
  [0, 0],
  [1, -1],
  [1, 1],
  [2, -2],
];

_Display _buildDisplay(Size size, math.Random r, bool tribute) {
  const m = 190.0;
  final u = 0.1 + r.nextDouble() * 0.8;
  final Offset from;
  switch (r.nextInt(4)) {
    case 0:
      from = Offset(-m, size.height * u);
      break;
    case 1:
      from = Offset(size.width + m, size.height * u);
      break;
    case 2:
      from = Offset(size.width * u, -m);
      break;
    default:
      from = Offset(size.width * u, size.height + m);
  }
  final to = Offset(size.width - from.dx, size.height - from.dy);
  final v = to - from;
  final dir = v / v.distance;
  final side = Offset(-dir.dy, dir.dx);
  const gap = 34.0;
  Offset off(List<double> s, [double g = gap]) => dir * (-s[0] * g) + side * (s[1] * g * 0.9);
  List<_Track> straight(List<List<double>> slots, [double g = gap]) {
    return [
      for (final s in slots)
        () {
          final start = from + off(s, g);
          return _Track((t) => start + v * t);
        }()
    ];
  }

  const kinds = ['solo', 'pair', 'vic', 'vee', 'diamond', 'echelon', 'astern', 'burst', 'cross', 'break'];
  final kind = tribute ? 'missing' : kinds[r.nextInt(kinds.length)];
  var ms = 2800;
  var tracks = <_Track>[];

  switch (kind) {
    case 'solo':
      tracks = straight(_solo);
      break;
    case 'pair':
      tracks = straight(_pair);
      break;
    case 'vic':
      tracks = straight(_vic);
      break;
    case 'vee':
      tracks = straight(_vee);
      break;
    case 'diamond':
      tracks = straight(_diamond);
      break;
    case 'missing':
      tracks = straight(_missing);
      ms = 3400;
      break;
    case 'echelon':
      final ne = 3 + r.nextInt(2);
      tracks = straight([
        for (var i = 0; i < ne; i++) [i.toDouble(), i.toDouble()]
      ]);
      break;
    case 'astern':
      final na = 3 + r.nextInt(3);
      tracks = straight([
        for (var i = 0; i < na; i++) [i.toDouble(), 0.0]
      ], 60.0);
      ms = 3600;
      break;
    case 'burst':
      final four = r.nextBool();
      final bslots = four ? _diamond : _vee;
      final spreads = four ? <double>[-18, -58, 58, 18] : <double>[0, -32, 32, -64, 64];
      const tb = 0.42;
      for (var i = 0; i < bslots.length; i++) {
        final sp = spreads[i] * math.pi / 180;
        tracks.add(_integrate(
          from + off(bslots[i]),
          (t) => _rot(v * (t < tb ? 1.0 : 1.15), sp * _ease((t - tb) / 0.12)),
          (t) => _bump(t, tb + 0.05, 0.14),
        ));
      }
      ms = 3200;
      break;
    case 'break':
      final nb = 3 + r.nextInt(3);
      final kslots = nb == 3 ? _vic : (nb == 4 ? _diamond : _vee);
      for (var i = 0; i < nb; i++) {
        final tb = 0.30 + 0.09 * i;
        final sgn = i.isEven ? -1.0 : 1.0;
        final ang = (62 + r.nextInt(20)) * math.pi / 180 * sgn;
        tracks.add(_integrate(
          from + off(kslots[i]),
          (t) {
            final e = _ease((t - tb) / 0.15);
            return _rot(v * (1.0 + 0.8 * e), ang * e);
          },
          (t) => _bump(t, tb + 0.06, 0.14),
        ));
      }
      ms = 4200;
      break;
    default:
      final c = Offset(size.width * (0.4 + 0.2 * r.nextDouble()), size.height * (0.4 + 0.2 * r.nextDouble()));
      final big = math.sqrt(size.width * size.width + size.height * size.height) / 2 + 110;
      final a = r.nextDouble() * math.pi * 2;
      final turn = (70 + r.nextInt(40)) * math.pi / 180 * (r.nextBool() ? 1 : -1);
      final dA = Offset(math.cos(a), math.sin(a));
      for (final d in [dA, _rot(dA, turn)]) {
        final sd = Offset(-d.dy, d.dx);
        for (final s in _pair) {
          final o = d * (-s[0] * gap) + sd * (s[1] * gap * 0.9);
          tracks.add(_Track((t) => c + d * (big * (2 * t - 1)) + o));
        }
      }
      ms = 3000;
  }

  final flares = <_Flare>[];
  if (!tribute && kind != 'cross' && r.nextDouble() < 0.3) {
    for (var k = 0; k < 3; k++) {
      flares.add(_Flare(0, 0.36 + 0.05 * k, side * ((k.isEven ? 1.0 : -1.0) * (24.0 + 10 * k))));
    }
  }
  return _Display(tracks, flares, ms);
}

class _FlyPainter extends CustomPainter {
  final double t;
  final ui.Image jet;
  final _Display d;
  final bool dark;

  _FlyPainter(this.t, this.jet, this.d, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final grey = dark ? const Color(0xFF8D97A2) : const Color(0xFF6E7781);
    final secs = t * d.ms / 1000;
    const h = 36.0;
    final w = h * jet.width / jet.height;

    for (var i = 0; i < d.tracks.length; i++) {
      final tr = d.tracks[i];
      final pos = tr.at(t);
      final dir = tr.at(math.min(1.0, t + 0.01)) - tr.at(math.max(0.0, t - 0.01));
      final angle = dir.distance < 0.001 ? 0.0 : math.atan2(dir.dx, -dir.dy);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle);

      final g = tr.glow(t);
      if (g > 0.01) {
        canvas.drawCircle(
          Offset(0, h * 0.55),
          4 + 5 * g,
          Paint()
            ..color = const Color(0xFFFF8A1F).withOpacity(0.85 * g)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(Offset(0, h * 0.52), 2 + 2 * g, Paint()..color = const Color(0xFFFFE08A).withOpacity(g));
      }

      canvas.drawImageRect(
        jet,
        Rect.fromLTWH(0, 0, jet.width.toDouble(), jet.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(grey, BlendMode.srcIn),
      );
      if (dark) _lights(canvas, w, h, secs + i * 0.17);
      canvas.restore();
    }

    for (final f in d.flares) {
      final dt = t - f.t0;
      if (dt < 0 || dt > 0.2) continue;
      final k = dt / 0.2;
      final p = d.tracks[f.track].at(f.t0) + f.drift * k;
      final a = math.pow(1 - k, 1.4).toDouble();
      canvas.drawCircle(
        p,
        8,
        Paint()
          ..color = const Color(0xFFFF8A1F).withOpacity(0.45 * a)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(p, 2.4, Paint()..color = const Color(0xFFFFF3C4).withOpacity(a));
    }
  }

  void _lights(Canvas c, double w, double h, double s) {
    if (s % 0.9 < 0.6) {
      c.drawCircle(Offset(-w * 0.5 + 1, h * 0.15), 2.6,
          Paint()..color = const Color(0xFFFF3B30)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
      c.drawCircle(Offset(w * 0.5 - 1, h * 0.15), 2.6,
          Paint()..color = const Color(0xFF34C759)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    }
    if (s % 1.1 < 0.12) {
      c.drawCircle(Offset(0, h * 0.46), 3,
          Paint()..color = Colors.white..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    }
  }

  @override
  bool shouldRepaint(covariant _FlyPainter old) => old.t != t || old.d != d;
}
